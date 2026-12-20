from typing import Any

from aiogram import F
from aiogram.filters import Filter

from app.bot.texts import MENU_BUTTONS

# Matnli kiritish: menyu tugmalari emas (ular boshqa handlerlarga o'tadi).
TEXT_INPUT = F.text & ~F.text.in_(MENU_BUTTONS) & ~F.text.startswith("/")


class IsAdmin(Filter):
    async def __call__(self, event: Any, is_admin: bool = False) -> bool:
        return is_admin
