import logging
import time
from collections import OrderedDict
from collections.abc import Awaitable, Callable
from typing import Any

from aiogram import BaseMiddleware
from aiogram.types import TelegramObject, Update, User
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.config.settings import Settings
from app.database.repositories import NurseryRepository
from app.services.admin_service import AdminService

logger = logging.getLogger(__name__)

Handler = Callable[[TelegramObject, dict[str, Any]], Awaitable[Any]]


class DeduplicateUpdatesMiddleware(BaseMiddleware):
    """Bir xil update_id ikkinchi marta qayta ishlanmaydi (Redis yoki xotira)."""

    def __init__(self, redis: Any | None = None, ttl: int = 3600, max_size: int = 50_000) -> None:
        self.redis = redis
        self.ttl = ttl
        self.max_size = max_size
        self._seen: OrderedDict[int, float] = OrderedDict()

    async def _is_new(self, update_id: int) -> bool:
        if self.redis is not None:
            try:
                return bool(await self.redis.set(f"upd:{update_id}", 1, nx=True, ex=self.ttl))
            except Exception:  # noqa: BLE001 - Redis ishlamasa xotiraga o'tamiz
                logger.warning("Redis dedup ishlamadi, xotiradan foydalaniladi")
        now = time.monotonic()
        if update_id in self._seen:
            return False
        self._seen[update_id] = now
        while len(self._seen) > self.max_size:
            self._seen.popitem(last=False)
        return True

    async def __call__(self, handler: Handler, event: TelegramObject, data: dict[str, Any]) -> Any:
        if isinstance(event, Update) and not await self._is_new(event.update_id):
            logger.info("Takroriy update o'tkazib yuborildi: %s", event.update_id)
            return None
        return await handler(event, data)


class DbSessionMiddleware(BaseMiddleware):
    def __init__(self, session_factory: async_sessionmaker[AsyncSession]) -> None:
        self.session_factory = session_factory

    async def __call__(self, handler: Handler, event: TelegramObject, data: dict[str, Any]) -> Any:
        async with self.session_factory() as session:
            data["session"] = session
            return await handler(event, data)


class AuthMiddleware(BaseMiddleware):
    """Har bir update uchun pitomnik profili va administrator huquqini aniqlaydi."""

    def __init__(self, settings: Settings) -> None:
        self.settings = settings

    async def __call__(self, handler: Handler, event: TelegramObject, data: dict[str, Any]) -> Any:
        user: User | None = data.get("event_from_user")
        session: AsyncSession = data["session"]
        data["nursery"] = None
        data["is_admin"] = False
        if user is not None:
            data["nursery"] = await NurseryRepository(session).get_by_telegram_id(user.id)
            data["is_admin"] = await AdminService(session, self.settings).is_admin(user.id)
        return await handler(event, data)
