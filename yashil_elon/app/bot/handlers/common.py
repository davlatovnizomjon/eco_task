import logging

from aiogram import Bot, F, Router
from aiogram.enums import ChatMemberStatus
from aiogram.filters import Command, StateFilter
from aiogram.fsm.context import FSMContext
from aiogram.types import CallbackQuery, ChatMemberUpdated, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.keyboards import admin_menu, main_menu
from app.database.models import Nursery
from app.services.channel_registry_service import ChannelRegistryService
from app.services.notification_service import notify_user
from app.utils.formatting import escape_html

logger = logging.getLogger(__name__)
router = Router(name="common")


def menu_for(nursery: Nursery | None, is_admin: bool):
    if nursery is None and is_admin:
        return admin_menu()
    return main_menu(is_admin)


@router.message(StateFilter("*"), Command("cancel"))
@router.message(StateFilter("*"), F.text == t.BTN_CANCEL)
async def cancel(message: Message, state: FSMContext, nursery: Nursery | None, is_admin: bool) -> None:
    await state.clear()
    if nursery is None and not is_admin:
        await message.answer(t.CANCELLED + "\n\n" + t.NEED_REGISTRATION, reply_markup=main_menu())
        return
    await message.answer(t.CANCELLED, reply_markup=menu_for(nursery, is_admin))


@router.message(Command("help"))
@router.message(F.text == t.BTN_HELP)
async def help_(message: Message) -> None:
    await message.answer(t.HELP)


@router.callback_query(F.data == "noop")
async def noop(callback: CallbackQuery) -> None:
    await callback.answer()


# Oxirgi router: tushunilmagan xabarlar.
fallback_router = Router(name="fallback")


@fallback_router.message()
async def unknown(message: Message, nursery: Nursery | None, is_admin: bool) -> None:
    if nursery is None and not is_admin:
        await message.answer(t.NEED_REGISTRATION)
        return
    await message.answer(t.UNKNOWN, reply_markup=menu_for(nursery, is_admin))


@fallback_router.callback_query()
async def unknown_callback(callback: CallbackQuery) -> None:
    await callback.answer("Bu tugma eskirgan.", show_alert=False)


# Bot kanalga admin qilib qo'shilganda (bot administratori tomonidan) kanal avtomatik ro'yxatga
# olinadi; bot kanaldan chiqarilsa yoki adminlikdan olinsa - kanal nofaol qilinadi.
@router.my_chat_member(F.chat.type == "channel")
async def bot_membership_changed(
    event: ChatMemberUpdated, session: AsyncSession, is_admin: bool, bot: Bot
) -> None:
    status = event.new_chat_member.status
    logger.info(
        "Bot kanal holati o'zgardi: chat_id=%s, nomi=%s, yangi holat=%s",
        event.chat.id, event.chat.title, status,
    )
    service = ChannelRegistryService(session)
    if status == ChatMemberStatus.ADMINISTRATOR:
        if not is_admin:
            return  # begona foydalanuvchi o'z kanaliga qo'shsa, ro'yxatga olinmaydi
        channel, created = await service.upsert(event.chat.id, event.chat.title or str(event.chat.id), event.chat.username)
        if created:
            await notify_user(
                bot, event.from_user.id,
                f"📢 Kanal ulandi: <b>{escape_html(channel.display_name)}</b>. "
                "Endi pitomniklar e'lon joylashda uni tanlay oladi.",
            )
    else:
        channel = await service.deactivate_by_chat_id(event.chat.id)
        if channel is not None and is_admin:
            await notify_user(
                bot, event.from_user.id,
                f"⚠️ Bot <b>{escape_html(channel.display_name)}</b> kanalida admin emas — kanal o'chirib qo'yildi.",
            )
