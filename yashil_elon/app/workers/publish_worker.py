import asyncio
import logging

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.database.repositories import ProductRepository
from app.services.channel_service import ChannelService
from app.services.product_service import utcnow

logger = logging.getLogger(__name__)

BATCH_SIZE = 20


async def process_due(channel_service: ChannelService, session_factory: async_sessionmaker[AsyncSession]) -> int:
    async with session_factory() as session:
        ids = await ProductRepository(session).list_due_for_publish(utcnow(), BATCH_SIZE)
    for product_id in ids:
        await channel_service.publish(product_id, notify_owner=True)
    return len(ids)


async def run_publish_worker(
    channel_service: ChannelService,
    session_factory: async_sessionmaker[AsyncSession],
    interval: int,
    stop_event: asyncio.Event,
) -> None:
    """Navbatdagi va xatodan keyin qayta urinish kerak bo'lgan e'lonlarni kanalga yuboradi."""
    logger.info("Publish worker ishga tushdi (interval=%ss)", interval)
    while not stop_event.is_set():
        try:
            await process_due(channel_service, session_factory)
        except Exception:
            logger.exception("Publish worker xatosi")
        try:
            await asyncio.wait_for(stop_event.wait(), timeout=interval)
        except TimeoutError:
            pass
    logger.info("Publish worker to'xtadi")
