import asyncio
import logging
from collections.abc import Awaitable, Callable
from datetime import timedelta
from enum import StrEnum
from typing import Any, TypeVar

from aiogram import Bot
from aiogram.exceptions import TelegramAPIError, TelegramBadRequest, TelegramRetryAfter
from aiogram.types import InputMediaPhoto
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.config.settings import Settings
from app.database.models import Product, ProductStatus
from app.database.repositories import ChannelRepository, ProductRepository
from app.services.product_service import utcnow
from app.utils.formatting import build_caption, escape_html

logger = logging.getLogger(__name__)
T = TypeVar("T")

INLINE_RETRY_LIMIT = 3


class PublishResult(StrEnum):
    PUBLISHED = "published"
    ALREADY_PUBLISHED = "already_published"
    SKIPPED = "skipped"          # boshqa jarayon band qilgan yoki holat mos emas
    FAILED = "failed"            # saqlandi, keyinroq qayta urinadi


class ChannelService:
    """Kanalga e'lonni chiqarish, tahrirlash va o'chirish.

    Ikki marta chiqib ketmaslik (idempotency) kafolati:
      1. yuborishdan oldin bitta atomar UPDATE ... WHERE status='queued'
         AND channel_message_id IS NULL bilan holat PUBLISHING ga o'tkaziladi;
      2. faqat UPDATE 1 ta qatorga ta'sir qilgan jarayon yuboradi, shuning uchun
         parallel handler/worker yoki takroriy chaqiruv postni ikkinchi marta chiqarmaydi.
    """

    def __init__(
        self, bot: Bot, session_factory: async_sessionmaker[AsyncSession], settings: Settings
    ) -> None:
        self.bot = bot
        self.session_factory = session_factory
        self.settings = settings

    async def _call_with_retry(self, call: Callable[[], Awaitable[T]]) -> T:
        """429 javobida retry_after ga amal qiladi (qisqa kutishlar shu yerda)."""
        attempt = 0
        while True:
            try:
                return await call()
            except TelegramRetryAfter as exc:
                attempt += 1
                if exc.retry_after > self.settings.max_inline_retry_after or attempt > INLINE_RETRY_LIMIT:
                    raise
                logger.warning("Telegram 429: %s soniya kutilmoqda", exc.retry_after)
                await asyncio.sleep(exc.retry_after)

    async def publish(self, product_id: int, notify_owner: bool = False) -> PublishResult:
        # 1-bosqich: e'lonni atomar band qilish (QUEUED -> PUBLISHING).
        async with self.session_factory() as session:
            repo = ProductRepository(session)
            claimed = await repo.claim_for_publish(product_id)
            await session.commit()
            product = await repo.get_with_nursery(product_id)
            if not claimed:
                if product is not None and product.channel_message_id is not None:
                    return PublishResult.ALREADY_PUBLISHED
                return PublishResult.SKIPPED
            chat_id = product.channel.chat_id if product.channel else None
            attempts = product.publish_attempts
            file_id = product.telegram_file_id
            caption = build_caption(product.title, product.description, product.price)
            owner_chat_id = product.nursery.telegram_user_id
            title = product.title

        # 2-bosqich: kanalga yuborish (tranzaksiyadan tashqarida).
        try:
            if chat_id is None:
                raise RuntimeError("E'lon uchun kanal tanlanmagan")
            message = await self._call_with_retry(
                lambda: self.bot.send_photo(
                    chat_id=chat_id, photo=file_id, caption=caption, parse_mode="HTML"
                )
            )
        except Exception as exc:  # noqa: BLE001 - har qanday xatoda e'lon saqlanib qolishi kerak
            await self._mark_failed(product_id, attempts, exc)
            return PublishResult.FAILED

        # 3-bosqich: natijani saqlash.
        async with self.session_factory() as session:
            product = await ProductRepository(session).get(product_id)
            if product is not None:
                product.channel_message_id = message.message_id
                product.status = ProductStatus.PUBLISHED
                product.published_at = utcnow()
                product.next_attempt_at = None
                product.last_error = None
                await session.commit()
        logger.info("E'lon #%s kanalga chiqarildi (message_id=%s)", product_id, message.message_id)

        if notify_owner:
            await self._safe_notify(
                owner_chat_id, f"E'loningiz kanalga chiqarildi: <b>{escape_html(title)}</b>"
            )
        return PublishResult.PUBLISHED

    async def _mark_failed(self, product_id: int, attempts: int, exc: Exception) -> None:
        if isinstance(exc, TelegramRetryAfter):
            delay = exc.retry_after
        else:
            delay = self.settings.publish_retry_base_delay * (2 ** (attempts - 1))
        exhausted = attempts >= self.settings.publish_max_attempts
        logger.error(
            "E'lon #%s kanalga yuborilmadi (urinish %s/%s): %s: %s",
            product_id, attempts, self.settings.publish_max_attempts, type(exc).__name__, exc,
        )
        async with self.session_factory() as session:
            product = await ProductRepository(session).get(product_id)
            if product is None:
                return
            product.status = ProductStatus.QUEUED
            product.last_error = f"{type(exc).__name__}: {exc}"[:1000]
            # Urinishlar tugasa, avtomatik qayta yuborilmaydi - admin "Qayta yuborish" qiladi.
            product.next_attempt_at = None if exhausted else utcnow() + timedelta(seconds=delay)
            await session.commit()

    async def sync_post(self, product: Product, photo_changed: bool) -> bool:
        """Tahrirlangan e'lonni kanaldagi postda ham yangilaydi."""
        if product.channel_message_id is None or product.status != ProductStatus.PUBLISHED:
            return False
        chat_id = await self._chat_id_for(product)
        if chat_id is None:
            return False
        caption = build_caption(product.title, product.description, product.price)
        try:
            if photo_changed:
                await self._call_with_retry(
                    lambda: self.bot.edit_message_media(
                        chat_id=chat_id,
                        message_id=product.channel_message_id,
                        media=InputMediaPhoto(
                            media=product.telegram_file_id, caption=caption, parse_mode="HTML"
                        ),
                    )
                )
            else:
                await self._call_with_retry(
                    lambda: self.bot.edit_message_caption(
                        chat_id=chat_id,
                        message_id=product.channel_message_id,
                        caption=caption,
                        parse_mode="HTML",
                    )
                )
        except TelegramBadRequest as exc:
            if "message is not modified" in str(exc):
                return True
            logger.error("Kanal posti #%s yangilanmadi: %s", product.id, exc)
            return False
        except TelegramAPIError as exc:
            logger.error("Kanal posti #%s yangilanmadi: %s", product.id, exc)
            return False
        return True

    async def delete_post(self, product: Product) -> bool:
        if product.channel_message_id is None:
            return False
        chat_id = await self._chat_id_for(product)
        if chat_id is None:
            return False
        try:
            await self._call_with_retry(
                lambda: self.bot.delete_message(
                    chat_id=chat_id, message_id=product.channel_message_id
                )
            )
        except TelegramAPIError as exc:
            logger.error("Kanal posti #%s o'chirilmadi: %s", product.id, exc)
            return False
        return True

    async def _chat_id_for(self, product: Product) -> int | None:
        if product.channel_id is None:
            return None
        async with self.session_factory() as session:
            channel = await ChannelRepository(session).get(product.channel_id)
            return channel.chat_id if channel else None

    async def check_permissions(self, chat_id: int) -> dict[str, Any]:
        me = await self.bot.get_me()
        member = await self.bot.get_chat_member(chat_id, me.id)
        return {
            "status": member.status,
            "can_post_messages": getattr(member, "can_post_messages", False),
            "can_edit_messages": getattr(member, "can_edit_messages", False),
            "can_delete_messages": getattr(member, "can_delete_messages", False),
        }

    async def _safe_notify(self, chat_id: int, text: str) -> None:
        try:
            await self._call_with_retry(lambda: self.bot.send_message(chat_id, text))
        except TelegramAPIError as exc:
            logger.warning("Foydalanuvchiga xabar yuborilmadi: %s", exc)
