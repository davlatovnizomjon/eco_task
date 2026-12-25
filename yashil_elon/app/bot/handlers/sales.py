"""Sales: an administrator forwards a channel post, the bot finds the plant and takes the sold amount off its stock."""
from aiogram import F, Router
from aiogram.filters import StateFilter
from aiogram.fsm.context import FSMContext
from aiogram.types import CallbackQuery, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.callbacks import AdminSaleCb
from app.bot.filters import TEXT_INPUT, IsAdmin
from app.bot.keyboards import PER_PAGE, admin_menu, cancel_kb, sale_done_kb, sales_kb, sold_out_kb
from app.bot.states import AdminInput
from app.services.exceptions import ServiceError
from app.services.sale_service import SaleService
from app.utils.formatting import escape_html, format_quantity
from app.utils.validators import ValidationError, parse_quantity

router = Router(name="sales")
router.message.filter(IsAdmin())
router.callback_query.filter(IsAdmin())


async def _sales_view(session: AsyncSession, page: int):
    service = SaleService(session)
    rows, total = await service.stock_page(page, PER_PAGE)
    lines = [t.S_HEADER.format(total=await service.total_sold())]
    if not rows:
        lines.append(t.S_EMPTY)
    for product, sold in rows:
        lines.append(
            f"<b>#{product.id} {escape_html(product.title)}</b>\n"
            f"Sotilgan: {sold} ta · Qolgan: {format_quantity(product.quantity)}"
        )
    return "\n\n".join(lines), sales_kb(page, total)


@router.message(F.text == t.BTN_ADMIN_SALES)
async def sales(message: Message, state: FSMContext, session: AsyncSession) -> None:
    await state.clear()
    text, kb = await _sales_view(session, 0)
    await message.answer(text, reply_markup=kb)


@router.callback_query(AdminSaleCb.filter(F.action == "list"))
async def sales_page(callback: CallbackQuery, callback_data: AdminSaleCb, session: AsyncSession) -> None:
    await callback.answer()
    text, kb = await _sales_view(session, callback_data.page)
    await callback.message.edit_text(text, reply_markup=kb)


# Only outside other dialogs: a forwarded photo may be an answer to "send the picture".
@router.message(StateFilter(None, AdminInput.sale_quantity), F.forward_origin.type == "channel")
async def post_forwarded(message: Message, state: FSMContext, session: AsyncSession) -> None:
    origin = message.forward_origin
    # A failed lookup must not leave the previous plant waiting for a number.
    await state.clear()
    try:
        product = await SaleService(session).find_by_post(origin.chat.id, origin.message_id)
    except ServiceError as e:
        await message.answer(e.message, reply_markup=admin_menu())
        return
    title = escape_html(product.title)
    if product.quantity == 0:
        await message.answer(t.S_SOLD_OUT.format(id=product.id, title=title), reply_markup=sold_out_kb(product.id))
        return
    await state.set_state(AdminInput.sale_quantity)
    await state.update_data(sale_product_id=product.id)
    await message.answer(
        t.S_ASK_QUANTITY.format(id=product.id, title=title, left=format_quantity(product.quantity)),
        reply_markup=cancel_kb(),
    )


@router.message(AdminInput.sale_quantity, TEXT_INPUT)
async def got_sale_quantity(message: Message, state: FSMContext, session: AsyncSession) -> None:
    data = await state.get_data()
    try:
        quantity = parse_quantity(message.text)
        sale, product = await SaleService(session).sell(data["sale_product_id"], quantity, message.from_user.id)
    except (ValidationError, ServiceError) as e:
        await message.answer(e.message)
        return
    await state.clear()
    await message.answer("✅ Sotuv yozildi.", reply_markup=admin_menu())
    await message.answer(
        t.S_DONE.format(
            id=product.id, title=escape_html(product.title), sold=quantity, left=format_quantity(product.quantity)
        ),
        reply_markup=sale_done_kb(sale.id, product),
    )


@router.message(AdminInput.sale_quantity)
async def sale_quantity_expected(message: Message) -> None:
    await message.answer(t.S_QUANTITY_EXPECTED)


@router.callback_query(AdminSaleCb.filter(F.action == "undo"))
async def undo_sale(callback: CallbackQuery, callback_data: AdminSaleCb, session: AsyncSession) -> None:
    try:
        quantity, product = await SaleService(session).undo(callback_data.sale_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer("Bekor qilindi.")
    await callback.message.edit_text(
        t.S_UNDONE.format(
            id=product.id, title=escape_html(product.title), sold=quantity, left=format_quantity(product.quantity)
        )
    )
