import asyncio
import logging

from aiogram import Bot, Dispatcher
from aiogram.client.default import DefaultBotProperties
from aiogram.enums import ParseMode
from aiogram.fsm.storage.base import BaseStorage
from aiogram.fsm.storage.memory import MemoryStorage

from app.bot.commands import setup_commands
from app.bot.handlers import build_root_router
from app.bot.profile import sync_bot_profile
from app.bot.middlewares import AuthMiddleware, DbSessionMiddleware, DeduplicateUpdatesMiddleware
from app.config.logging import setup_logging
from app.config.settings import Settings, get_settings
from app.database.session import create_engine, create_session_factory
from app.services.admin_service import AdminService
from app.services.channel_registry_service import register_env_channel
from app.services.channel_service import ChannelService
from app.workers.publish_worker import run_publish_worker

logger = logging.getLogger(__name__)


def build_storage(settings: Settings) -> tuple[BaseStorage, object | None]:
    if settings.redis_url:
        from aiogram.fsm.storage.redis import RedisStorage
        from redis.asyncio import Redis

        redis = Redis.from_url(settings.redis_url)
        return RedisStorage(redis), redis
    logger.warning("REDIS_URL berilmagan: FSM holatlari xotirada saqlanadi")
    return MemoryStorage(), None


async def main() -> None:
    settings = get_settings()
    setup_logging(settings.log_level)

    engine = create_engine(settings)
    session_factory = create_session_factory(engine)
    bot = Bot(
        token=settings.bot_token.get_secret_value(),
        default=DefaultBotProperties(parse_mode=ParseMode.HTML),
    )
    storage, redis = build_storage(settings)
    dp = Dispatcher(storage=storage)

    channel_service = ChannelService(bot, session_factory, settings)
    dp["settings"] = settings
    dp["channel_service"] = channel_service

    # Tartib: takroriy update -> DB sessiya -> foydalanuvchi/rol.
    dp.update.outer_middleware(DeduplicateUpdatesMiddleware(redis))
    dp.update.outer_middleware(DbSessionMiddleware(session_factory))
    dp.update.outer_middleware(AuthMiddleware(settings))
    dp.include_router(build_root_router())

    async with session_factory() as session:
        await register_env_channel(bot, session, settings)

    await sync_bot_profile(bot)
    async with session_factory() as session:
        admin_ids = await AdminService(session, settings).all_admin_ids()
    await setup_commands(bot, admin_ids)

    stop_event = asyncio.Event()
    worker = asyncio.create_task(
        run_publish_worker(channel_service, session_factory, settings.worker_interval, stop_event)
    )
    logger.info("Bot ishga tushdi")
    try:
        await dp.start_polling(bot, allowed_updates=dp.resolve_used_update_types())
    finally:
        stop_event.set()
        await worker
        await bot.session.close()
        await storage.close()
        await engine.dispose()


if __name__ == "__main__":
    asyncio.run(main())
