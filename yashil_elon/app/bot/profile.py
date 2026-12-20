import logging

from aiogram import Bot
from aiogram.exceptions import TelegramAPIError

from app.bot import texts as t

logger = logging.getLogger(__name__)


async def sync_bot_profile(bot: Bot) -> None:
    """Bot tavsiflarini o'rnatadi; faqat o'zgarganini yangilaydi (rate-limit uchun).

    Bot nomi kod orqali boshqarilmaydi - u @BotFather'da o'zgartiriladi.
    """
    try:
        if (await bot.get_my_description()).description != t.BOT_DESCRIPTION:
            await bot.set_my_description(description=t.BOT_DESCRIPTION)
        if (await bot.get_my_short_description()).short_description != t.BOT_SHORT_DESCRIPTION:
            await bot.set_my_short_description(short_description=t.BOT_SHORT_DESCRIPTION)
    except TelegramAPIError as exc:
        # Profilni yangilab bo'lmasa ham bot ishlashda davom etadi.
        logger.warning("Bot profilini yangilab bo'lmadi: %s", exc)
