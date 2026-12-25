import logging
from decimal import Decimal
from uuid import uuid4

from aiogram import Bot, F, Router
from aiogram.fsm.context import FSMContext
from aiogram.types import CallbackQuery, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.callbacks import ChannelPickCb, DraftCb
from app.bot.filters import TEXT_INPUT
from app.bot.keyboards import (
    cancel_kb,
    choose_channel_kb,
    draft_confirm_kb,
    main_menu,
    moderation_kb,
)
from app.bot.states import ProductCreate
from app.config.settings import Settings
from app.database.models import Channel, Nursery, ProductStatus
from app.services.admin_service import AdminService
from app.services.channel_registry_service import ChannelRegistryService
from app.services.channel_service import ChannelService, PublishResult
from app.services.exceptions import ServiceError
from app.services.notification_service import notify_admins_pending
from app.services.product_service import ProductDraft, ProductService
from app.utils.formatting import build_caption, escape_html
from app.utils.validators import ValidationError

logger = logging.getLogger(__name__)
router = Router(name="products")


@router.message(F.text == t.BTN_ADD_PRODUCT)
async def start_create(
    message: Message, state: FSMContext, session: AsyncSession, nursery: Nursery | None
) -> None:
    if nursery is None:
        await message.answer(t.NEED_REGISTRATION)
        return
    if nursery.is_blocked:
        await message.answer(t.BLOCKED)
        return
    channels = await ChannelRegistryService(session).list_active()
    if not channels:
        await message.answer(t.P_NO_CHANNELS)
        return
    await state.clear()
    # draft_id - tasdiqlash tugmasi bir necha marta bosilsa ham bitta e'lon yaratilishi uchun.
    await state.update_data(draft_id=uuid4().hex)
    if len(channels) == 1:
        await _select_channel(message, state, channels[0])
        return
    await state.set_state(ProductCreate.channel)
    await message.answer("Yangi e'lon.", reply_markup=cancel_kb())
    await message.answer(t.P_ASK_CHANNEL, reply_markup=choose_channel_kb(channels))


async def _select_channel(message: Message, state: FSMContext, channel: Channel) -> None:
    await state.update_data(channel_id=channel.id, channel_title=channel.display_name)
    await state.set_state(ProductCreate.photo)
    await message.answer(
        t.P_CHANNEL_SELECTED.format(channel=escape_html(channel.display_name)) + "\n\n" + t.P_ASK_PHOTO,
        reply_markup=cancel_kb(),
    )


@router.callback_query(ProductCreate.channel, ChannelPickCb.filter())
async def channel_picked(
    callback: CallbackQuery, callback_data: ChannelPickCb, state: FSMContext, session: AsyncSession
) -> None:
    try:
        channel = await ChannelRegistryService(session).get_active(callback_data.channel_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    if callback.message:
        await callback.message.edit_reply_markup(reply_markup=None)
        await _select_channel(callback.message, state, channel)  # type: ignore[arg-type]


@router.message(ProductCreate.channel)
async def channel_expected(message: Message) -> None:
    await message.answer("Yuqoridagi ro'yxatdan kanalni tanlang.")


@router.message(ProductCreate.photo, F.photo)
async def got_photo(message: Message, state: FSMContext) -> None:
    # Eng katta o'lchamdagi variant; file_id saqlanadi va qayta ishlatiladi.
    await state.update_data(file_id=message.photo[-1].file_id)
    await state.set_state(ProductCreate.title)
    await message.answer(t.P_ASK_TITLE)


@router.message(ProductCreate.photo, F.document)
async def got_document(message: Message) -> None:
    await message.answer(t.P_PHOTO_AS_FILE)


@router.message(ProductCreate.photo)
async def photo_expected(message: Message) -> None:
    await message.answer(t.P_PHOTO_EXPECTED)


@router.message(ProductCreate.title, TEXT_INPUT)
async def got_title(message: Message, state: FSMContext, session: AsyncSession, settings: Settings) -> None:
    try:
        title = ProductService(session, settings).validate_title(message.text)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(title=title)
    await state.set_state(ProductCreate.description)
    await message.answer(t.P_ASK_DESCRIPTION)


@router.message(ProductCreate.description, TEXT_INPUT)
async def got_description(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings
) -> None:
    try:
        description = ProductService(session, settings).validate_description(message.text)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(description=description)
    await state.set_state(ProductCreate.price)
    await message.answer(t.P_ASK_PRICE)


@router.message(ProductCreate.price, TEXT_INPUT)
async def got_price(message: Message, state: FSMContext, session: AsyncSession, settings: Settings) -> None:
    try:
        price = ProductService(session, settings).validate_price(message.text)
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(price=str(price))
    await state.set_state(ProductCreate.quantity)
    await message.answer(t.P_ASK_QUANTITY)


@router.message(ProductCreate.quantity, TEXT_INPUT)
async def got_quantity(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings
) -> None:
    service = ProductService(session, settings)
    data = await state.get_data()
    try:
        quantity = service.validate_quantity(message.text)
        draft = service.validate_draft(ProductDraft(
            file_id=data["file_id"], title=data["title"],
            description=data["description"], price=Decimal(data["price"]),
            quantity=quantity, channel_id=data["channel_id"],
        ))
    except ValidationError as e:
        await message.answer(e.message)
        return
    await state.update_data(quantity=draft.quantity)
    await state.set_state(ProductCreate.confirm)
    # Ko'rib chiqish: kanalda qanday chiqsa, aynan shunday.
    await message.answer_photo(
        draft.file_id, caption=build_caption(draft.title, draft.description, draft.price)
    )
    await message.answer(
        t.P_PREVIEW.format(channel=escape_html(data["channel_title"]), quantity=draft.quantity),
        reply_markup=draft_confirm_kb(),
    )


@router.message(ProductCreate.title)
@router.message(ProductCreate.description)
@router.message(ProductCreate.price)
@router.message(ProductCreate.quantity)
async def text_expected(message: Message) -> None:
    await message.answer(t.SEND_TEXT)


@router.message(ProductCreate.confirm)
async def confirm_expected(message: Message) -> None:
    await message.answer("Yuqoridagi «Tasdiqlash» yoki «Bekor qilish» tugmasini bosing.")


@router.callback_query(ProductCreate.confirm, DraftCb.filter(F.action == "confirm"))
async def confirm(
    callback: CallbackQuery,
    state: FSMContext,
    session: AsyncSession,
    settings: Settings,
    nursery: Nursery | None,
    bot: Bot,
    channel_service: ChannelService,
    is_admin: bool = False,
) -> None:
    if nursery is None:
        await callback.answer(t.NEED_REGISTRATION, show_alert=True)
        return
    data = await state.get_data()
    idempotency_key = f"create:{callback.from_user.id}:{data['draft_id']}"
    draft = ProductDraft(
        file_id=data["file_id"], title=data["title"],
        description=data["description"], price=Decimal(data["price"]),
        quantity=data["quantity"], channel_id=data["channel_id"],
    )
    try:
        product, created = await ProductService(session, settings).create(nursery, draft, idempotency_key)
    except (ValidationError, ServiceError) as e:
        await callback.answer(e.message, show_alert=True)
        return

    await state.clear()
    await callback.answer()
    if callback.message:
        await callback.message.edit_reply_markup(reply_markup=None)
    if not created:
        await bot.send_message(callback.from_user.id, t.P_ALREADY_HANDLED, reply_markup=main_menu(is_admin))
        return

    if product.status == ProductStatus.PENDING:
        admin_ids = await AdminService(session, settings).all_admin_ids()
        await notify_admins_pending(bot, admin_ids, product, nursery, moderation_kb(product.id))
        text = t.P_SAVED_PENDING
    else:
        result = await channel_service.publish(product.id)
        text = t.P_SAVED_PUBLISHED if result in (
            PublishResult.PUBLISHED, PublishResult.ALREADY_PUBLISHED
        ) else t.P_SAVED_QUEUED
    await bot.send_message(callback.from_user.id, text, reply_markup=main_menu(is_admin))


@router.callback_query(DraftCb.filter(F.action == "cancel"))
async def cancel_draft(callback: CallbackQuery, state: FSMContext, is_admin: bool = False) -> None:
    if await state.get_state() == ProductCreate.confirm.state:
        await state.clear()
    await callback.answer()
    if callback.message:
        await callback.message.edit_reply_markup(reply_markup=None)
        await callback.message.answer(t.CANCELLED, reply_markup=main_menu(is_admin))


@router.callback_query(DraftCb.filter())
async def stale_draft(callback: CallbackQuery) -> None:
    await callback.answer(t.P_ALREADY_HANDLED)
