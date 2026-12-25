from aiogram import Bot, Router
from aiogram.filters import CommandStart
from aiogram.fsm.context import FSMContext
from aiogram.types import Message

from app.bot import texts as t
from app.bot.commands import set_admin_commands
from app.bot.handlers.registration import start_registration
from app.bot.keyboards import main_menu
from app.database.models import Nursery
from app.utils.formatting import escape_html

router = Router(name="start")


@router.message(CommandStart())
async def cmd_start(
    message: Message, state: FSMContext, bot: Bot, nursery: Nursery | None, is_admin: bool = False
) -> None:
    await state.clear()
    if is_admin:
        # Ishga tushishda admin botga hali yozmagan bo'lsa, menyu shu yerda o'rnatiladi.
        await set_admin_commands(bot, message.from_user.id)
    if nursery is None:
        await message.answer(t.WELCOME_NEW)
        await start_registration(message, state)
        return
    text = t.WELCOME_BACK.format(name=escape_html(nursery.name))
    if nursery.is_blocked:
        text += "\n\n" + t.BLOCKED
    await message.answer(text, reply_markup=main_menu(is_admin))
