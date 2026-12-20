from aiogram import F, Router
from aiogram.fsm.context import FSMContext
from aiogram.types import CallbackQuery, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.callbacks import EditCb, MyProductCb
from app.bot.filters import TEXT_INPUT
from app.bot.keyboards import (
    PER_PAGE,
    cancel_kb,
    delete_confirm_kb,
    edit_fields_kb,
    main_menu,
    my_product_kb,
    my_products_kb,
)
from app.bot.states import ProductEdit
from app.config.settings import Settings
from app.database.models import Nursery, Product, ProductStatus
from app.services.channel_service import ChannelService
from app.services.exceptions import ServiceError
from app.services.product_service import EDITABLE_FIELDS, ProductService
from app.utils.formatting import build_caption, format_quantity
from app.utils.validators import ValidationError

router = Router(name="my_products")


def product_caption(product: Product) -> str:
    return (
        build_caption(product.title, product.description, product.price)
        + f"\n\nE'lon #{product.id} · Holat: {t.STATUS_LABELS[product.status.value]}"
        + f"\nQolgan soni: {format_quantity(product.quantity)}"
    )


async def _render_list(session: AsyncSession, settings: Settings, nursery: Nursery, page: int):
    items, total = await ProductService(session, settings).list_own(nursery.id, page, PER_PAGE)
    if total == 0:
        return "Sizda hali e'lonlar yo'q. «Gul joylash» orqali birinchi e'loningizni joylang.", None
    text = f"Sizning e'lonlaringiz ({total} ta). Ko'rish uchun tanlang:"
    return text, my_products_kb(items, page, total)


@router.message(F.text == t.BTN_MY_PRODUCTS)
async def my_products(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings,
    nursery: Nursery | None, is_admin: bool = False,
) -> None:
    if nursery is None:
        await message.answer(t.NEED_REGISTRATION)
        return
    await state.clear()
    text, kb = await _render_list(session, settings, nursery, 0)
    await message.answer(text, reply_markup=kb or main_menu(is_admin))


@router.callback_query(MyProductCb.filter(F.action == "list"))
async def list_page(
    callback: CallbackQuery, callback_data: MyProductCb, session: AsyncSession,
    settings: Settings, nursery: Nursery | None,
) -> None:
    await callback.answer()
    if nursery is None or callback.message is None:
        return
    text, kb = await _render_list(session, settings, nursery, callback_data.page)
    if callback.message.photo:
        await callback.message.answer(text, reply_markup=kb)
    else:
        await callback.message.edit_text(text, reply_markup=kb)


@router.callback_query(MyProductCb.filter(F.action == "view"))
async def view(
    callback: CallbackQuery, callback_data: MyProductCb, session: AsyncSession,
    settings: Settings, nursery: Nursery | None,
) -> None:
    try:
        product = await ProductService(session, settings).get_own(callback_data.product_id, nursery)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    await callback.message.answer_photo(
        product.telegram_file_id,
        caption=product_caption(product),
        reply_markup=my_product_kb(product, callback_data.page, settings.allow_edit, settings.allow_delete),
    )


@router.callback_query(MyProductCb.filter(F.action == "edit"))
async def choose_field(
    callback: CallbackQuery, callback_data: MyProductCb, session: AsyncSession,
    settings: Settings, nursery: Nursery | None,
) -> None:
    try:
        await ProductService(session, settings).get_own(callback_data.product_id, nursery)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    await callback.message.answer(
        "Qaysi maydonni o'zgartirasiz?", reply_markup=edit_fields_kb(callback_data.product_id)
    )


@router.callback_query(EditCb.filter(F.field.in_(EDITABLE_FIELDS)))
async def ask_value(
    callback: CallbackQuery, callback_data: EditCb, state: FSMContext, session: AsyncSession,
    settings: Settings, nursery: Nursery | None,
) -> None:
    try:
        await ProductService(session, settings).get_own(callback_data.product_id, nursery)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await state.set_state(ProductEdit.value)
    await state.update_data(product_id=callback_data.product_id, field=callback_data.field)
    await callback.answer()
    await callback.message.answer(t.FIELD_PROMPTS[callback_data.field], reply_markup=cancel_kb())


async def _apply_edit(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings,
    nursery: Nursery | None, channel_service: ChannelService, value: str, is_admin: bool = False,
) -> None:
    data = await state.get_data()
    field = data["field"]
    try:
        product = await ProductService(session, settings).update_own(
            data["product_id"], nursery, field, value
        )
    except (ValidationError, ServiceError) as e:
        await message.answer(e.message)
        return
    await state.clear()
    note = ""
    # The quantity is not part of the channel post.
    if field != "quantity" and product.status == ProductStatus.PUBLISHED and product.channel_message_id:
        synced = await channel_service.sync_post(product, photo_changed=(field == "photo"))
        note = "\nKanaldagi post ham yangilandi." if synced else "\nKanaldagi postni yangilab bo'lmadi."
    await message.answer(f"{t.FIELD_LABELS[field]} yangilandi.{note}", reply_markup=main_menu(is_admin))
    await message.answer_photo(product.telegram_file_id, caption=product_caption(product))


@router.message(ProductEdit.value, F.photo)
async def edit_photo(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings,
    nursery: Nursery | None, channel_service: ChannelService, is_admin: bool = False,
) -> None:
    if (await state.get_data()).get("field") != "photo":
        await message.answer(t.SEND_TEXT)
        return
    await _apply_edit(
        message, state, session, settings, nursery, channel_service, message.photo[-1].file_id, is_admin
    )


@router.message(ProductEdit.value, TEXT_INPUT)
async def edit_text(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings,
    nursery: Nursery | None, channel_service: ChannelService, is_admin: bool = False,
) -> None:
    if (await state.get_data()).get("field") == "photo":
        await message.answer(t.P_PHOTO_EXPECTED)
        return
    await _apply_edit(message, state, session, settings, nursery, channel_service, message.text, is_admin)


@router.message(ProductEdit.value)
async def edit_unexpected(message: Message) -> None:
    await message.answer("Iltimos, yangi qiymatni yuboring yoki «Bekor qilish» tugmasini bosing.")


@router.callback_query(MyProductCb.filter(F.action == "delete"))
async def ask_delete(
    callback: CallbackQuery, callback_data: MyProductCb, session: AsyncSession,
    settings: Settings, nursery: Nursery | None,
) -> None:
    try:
        await ProductService(session, settings).get_own(callback_data.product_id, nursery)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    await callback.message.answer(
        f"E'lon #{callback_data.product_id} o'chirilsinmi? Kanaldagi post ham o'chiriladi.",
        reply_markup=delete_confirm_kb(callback_data.product_id, callback_data.page),
    )


@router.callback_query(MyProductCb.filter(F.action == "delete_yes"))
async def do_delete(
    callback: CallbackQuery, callback_data: MyProductCb, session: AsyncSession,
    settings: Settings, nursery: Nursery | None, channel_service: ChannelService,
) -> None:
    try:
        product = await ProductService(session, settings).archive_own(callback_data.product_id, nursery)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    note = ""
    if product.channel_message_id:
        deleted = await channel_service.delete_post(product)
        note = " Kanaldagi post o'chirildi." if deleted else " Kanaldagi postni o'chirib bo'lmadi."
    await callback.message.edit_text(f"E'lon #{product.id} o'chirildi.{note}")
