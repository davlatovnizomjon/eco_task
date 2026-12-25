import logging

from aiogram import Bot
from aiogram.exceptions import TelegramAPIError
from sqlalchemy.ext.asyncio import AsyncSession

from app.config.settings import Settings
from app.database.models import Channel
from app.database.repositories import ChannelRepository
from app.services.exceptions import InvalidStateError, NotFoundError

logger = logging.getLogger(__name__)


class ChannelRegistryService:
    """Administrator ulagan kanallar ro'yxatini boshqarish."""

    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.repo = ChannelRepository(session)

    async def list_active(self) -> list[Channel]:
        return list(await self.repo.list_all(active_only=True))

    async def list_all(self) -> list[Channel]:
        return list(await self.repo.list_all())

    async def get(self, channel_id: int) -> Channel:
        channel = await self.repo.get(channel_id)
        if channel is None:
            raise NotFoundError("Kanal topilmadi.")
        return channel

    async def get_active(self, channel_id: int | None) -> Channel:
        channel = await self.repo.get(channel_id) if channel_id else None
        if channel is None or not channel.is_active:
            raise InvalidStateError("Tanlangan kanal hozir mavjud emas. Boshqa kanalni tanlang.")
        return channel

    async def upsert(self, chat_id: int, title: str, username: str | None, activate: bool = True) -> tuple[Channel, bool]:
        """Kanalni qo'shadi yoki nomini yangilaydi. Qaytaradi: (kanal, yangimi).

        Yangi kanal doim faol bo'ladi; mavjud kanal faqat activate=True bo'lsa qayta yoqiladi.
        """
        channel = await self.repo.get_by_chat_id(chat_id)
        created = channel is None
        if channel is None:
            channel = Channel(chat_id=chat_id, title=title, username=username, is_active=True)
            self.repo.add(channel)
        else:
            channel.title = title
            channel.username = username
            if activate:
                channel.is_active = True
        await self.session.commit()
        return channel, created

    async def set_active(self, channel_id: int, active: bool) -> Channel:
        channel = await self.get(channel_id)
        channel.is_active = active
        await self.session.commit()
        return channel

    async def deactivate_by_chat_id(self, chat_id: int) -> Channel | None:
        channel = await self.repo.get_by_chat_id(chat_id)
        if channel is not None and channel.is_active:
            channel.is_active = False
            await self.session.commit()
        return channel

    async def published_counts(self) -> dict[int, int]:
        return await self.repo.published_counts()


async def register_env_channel(bot: Bot, session: AsyncSession, settings: Settings) -> None:
    """.env dagi CHANNEL_ID (agar berilgan bo'lsa) kanallar ro'yxatiga qo'shiladi."""
    chat_ref = settings.channel_chat_id
    if chat_ref is None:
        return
    try:
        chat = await bot.get_chat(chat_ref)
    except TelegramAPIError as exc:
        logger.warning("CHANNEL_ID=%s kanalini topib bo'lmadi: %s", chat_ref, exc)
        return
    if chat.type != "channel":
        logger.warning("CHANNEL_ID=%s kanal emas (%s)", chat_ref, chat.type)
        return
    await ChannelRegistryService(session).upsert(chat.id, chat.title or str(chat.id), chat.username, activate=False)
