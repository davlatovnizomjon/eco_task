"""Telegram ≡ buyruqlar menyusi: oddiy foydalanuvchiga va administratorga alohida."""
import logging

from aiogram import Bot
from aiogram.exceptions import TelegramAPIError
from aiogram.types import BotCommand, BotCommandScopeChat, BotCommandScopeDefault

logger = logging.getLogger(__name__)

USER_COMMANDS = [
    BotCommand(command="start", description="Boshlash / asosiy menyu"),
    BotCommand(command="help", description="Yordam"),
    BotCommand(command="cancel", description="Bekor qilish"),
]
ADMIN_COMMANDS = [
    BotCommand(command="admin", description="🛠 Admin panel"),
    BotCommand(command="excel", description="📥 Pitomniklar ro'yxati (Excel)"),
    BotCommand(command="royxat", description="📄 Pitomniklar va ko'chatlar ro'yxati"),
    *USER_COMMANDS,
]


async def set_admin_commands(bot: Bot, telegram_user_id: int, enabled: bool = True) -> None:
    """Administratorga /admin buyrug'ini ko'rsatadi (yoki olib tashlaydi)."""
    scope = BotCommandScopeChat(chat_id=telegram_user_id)
    try:
        if enabled:
            await bot.set_my_commands(ADMIN_COMMANDS, scope=scope)
        else:
            await bot.delete_my_commands(scope=scope)
    except TelegramAPIError as exc:
        # Foydalanuvchi botga hali /start bosmagan bo'lsa, Telegram "chat not found" qaytaradi.
        logger.warning("Admin %s uchun buyruqlar menyusi o'rnatilmadi: %s", telegram_user_id, exc)


async def setup_commands(bot: Bot, admin_ids: set[int]) -> None:
    await bot.set_my_commands(USER_COMMANDS, scope=BotCommandScopeDefault())
    for uid in admin_ids:
        await set_admin_commands(bot, uid)
