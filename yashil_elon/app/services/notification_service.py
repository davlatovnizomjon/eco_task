import logging

from aiogram import Bot
from aiogram.exceptions import TelegramAPIError
from aiogram.types import InlineKeyboardMarkup

from app.database.models import Nursery, Product
from app.utils.formatting import build_caption, escape_html

logger = logging.getLogger(__name__)


async def notify_admins_pending(
    bot: Bot, admin_ids: set[int], product: Product, nursery: Nursery, keyboard: InlineKeyboardMarkup
) -> None:
    """Moderatsiya rejimida yangi e'lonni administratorlarga yuboradi.

    Pitomnik ma'lumotlari faqat administratorga ko'rsatiladi (kanalga emas).
    """
    caption = (
        build_caption(product.title, product.description, product.price)
        + f"\n\n— — —\nE'lon #{product.id} · Pitomnik: {escape_html(nursery.name)}"
        f" · {escape_html(nursery.phone)}"
    )
    for admin_id in admin_ids:
        try:
            await bot.send_photo(
                admin_id, photo=product.telegram_file_id, caption=caption, reply_markup=keyboard
            )
        except TelegramAPIError as exc:
            logger.warning("Administrator %s ga xabar yuborilmadi: %s", admin_id, exc)


async def notify_user(bot: Bot, chat_id: int, text: str) -> None:
    try:
        await bot.send_message(chat_id, text)
    except TelegramAPIError as exc:
        logger.warning("Foydalanuvchiga xabar yuborilmadi: %s", exc)
