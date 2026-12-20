from aiogram import Bot, F, Router
from aiogram.exceptions import TelegramAPIError
from aiogram.filters import Command
from aiogram.fsm.context import FSMContext
from aiogram.types import BufferedInputFile, CallbackQuery, Message
from sqlalchemy.ext.asyncio import AsyncSession

from app.bot import texts as t
from app.bot.callbacks import (
    AdminChannelCb,
    AdminNurseryCb,
    AdminProductCb,
    AdminSettingsCb,
    AdminUserCb,
)
from app.bot.commands import set_admin_commands
from app.bot.filters import TEXT_INPUT, IsAdmin
from app.bot.keyboards import (
    ADMIN_PRODUCT_FILTERS,
    PER_PAGE,
    admin_channel_kb,
    admin_channels_kb,
    admin_menu,
    admin_nurseries_kb,
    admin_nursery_kb,
    admin_product_filters_kb,
    admin_product_kb,
    admin_products_kb,
    admin_settings_kb,
    admin_users_kb,
    cancel_kb,
    main_menu,
    pick_channel_kb,
)
from app.bot.states import AdminInput
from app.config.settings import PublishMode, Settings
from app.database.models import NurseryStatus, Product, ProductStatus
from app.database.repositories import AdminRepository, NurseryRepository, ProductRepository
from app.services.admin_service import AdminService
from app.services.channel_registry_service import ChannelRegistryService
from app.services.channel_service import ChannelService, PublishResult
from app.services.exceptions import ServiceError
from app.services.notification_service import notify_user
from app.services.product_service import ProductService, utcnow
from app.services.report_service import ReportService
from app.services.settings_service import BotSettingsService
from app.utils.formatting import build_caption, escape_html, format_dt, format_quantity

router = Router(name="admin")
router.message.filter(IsAdmin())
router.callback_query.filter(IsAdmin())

MODE_LABELS = {
    PublishMode.AUTO: "Avtomatik (e'lon darhol kanalga chiqadi)",
    PublishMode.MODERATION: "Moderatsiya (administrator tasdig'idan keyin)",
}


@router.message(Command("admin"))
@router.message(F.text == t.BTN_ADMIN_PANEL)
async def admin_entry(message: Message, state: FSMContext) -> None:
    await state.clear()
    await message.answer("🛠 Admin panel.", reply_markup=admin_menu())


@router.message(F.text == t.BTN_MAIN_MENU)
async def to_main_menu(message: Message, state: FSMContext) -> None:
    await state.clear()
    await message.answer("Asosiy menyu.", reply_markup=main_menu(is_admin=True))


# ---------------- Pitomniklar ----------------
async def _nurseries_page(session: AsyncSession, page: int):
    repo = NurseryRepository(session)
    total = await repo.count()
    rows = await repo.list_page(page * PER_PAGE, PER_PAGE)
    text = f"Pitomniklar: {total} ta." if total else "Hali pitomniklar yo'q."
    return text, admin_nurseries_kb(rows, page, total)


async def _send_full_list(message: Message, session: AsyncSession) -> None:
    service = ReportService(session)
    for text in service.render_messages(await service.collect()):
        await message.answer(text)


async def _send_excel(message: Message, session: AsyncSession) -> None:
    data = await ReportService(session).export_xlsx()
    filename = f"pitomniklar_{utcnow():%Y-%m-%d}.xlsx"
    await message.answer_document(
        BufferedInputFile(data, filename=filename),
        caption=(
            "📥 Pitomniklar ro'yxati\n"
            "«Pitomniklar» varag'i: nomi, telefoni, manzili, nechta va qaysi ko'chatlarni joylagani.\n"
            "«Ko'chatlar» varag'i: har bir ko'chat alohida qatorda."
        ),
    )


@router.message(Command("royxat"))
async def cmd_full_list(message: Message, session: AsyncSession) -> None:
    await _send_full_list(message, session)


@router.message(Command("excel"))
async def cmd_excel(message: Message, session: AsyncSession) -> None:
    await _send_excel(message, session)


@router.callback_query(AdminNurseryCb.filter(F.action == "full"))
async def nurseries_full_list(callback: CallbackQuery, session: AsyncSession) -> None:
    await callback.answer()
    await _send_full_list(callback.message, session)


@router.callback_query(AdminNurseryCb.filter(F.action == "excel"))
async def nurseries_excel(callback: CallbackQuery, session: AsyncSession) -> None:
    await callback.answer("Fayl tayyorlanmoqda…")
    await _send_excel(callback.message, session)


@router.message(F.text == t.BTN_ADMIN_NURSERIES)
async def nurseries(message: Message, session: AsyncSession) -> None:
    text, kb = await _nurseries_page(session, 0)
    await message.answer(text, reply_markup=kb)


@router.callback_query(AdminNurseryCb.filter(F.action == "list"))
async def nurseries_page(callback: CallbackQuery, callback_data: AdminNurseryCb, session: AsyncSession) -> None:
    await callback.answer()
    text, kb = await _nurseries_page(session, callback_data.page)
    await callback.message.edit_text(text, reply_markup=kb)


async def _nursery_text(session: AsyncSession, nursery) -> str:
    count = await ProductRepository(session).count_by_nursery(nursery.id)
    location = (
        f"{nursery.latitude}, {nursery.longitude}" if nursery.latitude is not None else "kiritilmagan"
    )
    return (
        f"<b>Pitomnik #{nursery.id}</b>\n"
        f"Nomi: {escape_html(nursery.name)}\n"
        f"Telefon: {escape_html(nursery.phone)}\n"
        f"Manzil: {escape_html(nursery.address)}\n"
        f"Lokatsiya: {location}\n"
        f"Telegram ID: <code>{nursery.telegram_user_id}</code>\n"
        f"Holat: {'bloklangan' if nursery.is_blocked else 'faol'}\n"
        f"E'lonlar: {count} ta\n"
        f"Ro'yxatdan o'tgan: {format_dt(nursery.created_at)}"
    )


@router.callback_query(AdminNurseryCb.filter(F.action == "view"))
async def nursery_view(callback: CallbackQuery, callback_data: AdminNurseryCb, session: AsyncSession) -> None:
    nursery = await NurseryRepository(session).get(callback_data.nursery_id)
    if nursery is None:
        await callback.answer("Pitomnik topilmadi.", show_alert=True)
        return
    await callback.answer()
    await callback.message.edit_text(
        await _nursery_text(session, nursery), reply_markup=admin_nursery_kb(nursery, callback_data.page)
    )


@router.callback_query(AdminNurseryCb.filter(F.action.in_({"block", "unblock"})))
async def nursery_block(
    callback: CallbackQuery, callback_data: AdminNurseryCb, session: AsyncSession,
    settings: Settings, bot: Bot,
) -> None:
    status = NurseryStatus.BLOCKED if callback_data.action == "block" else NurseryStatus.ACTIVE
    try:
        nursery = await AdminService(session, settings).set_nursery_status(callback_data.nursery_id, status)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer("Bloklandi." if status == NurseryStatus.BLOCKED else "Blokdan chiqarildi.")
    await callback.message.edit_text(
        await _nursery_text(session, nursery), reply_markup=admin_nursery_kb(nursery, callback_data.page)
    )
    await notify_user(
        bot, nursery.telegram_user_id,
        t.BLOCKED if status == NurseryStatus.BLOCKED
        else "Hisobingiz blokdan chiqarildi. Endi yana e'lon joylashingiz mumkin.",
    )


@router.callback_query(AdminNurseryCb.filter(F.action == "location"))
async def nursery_location(callback: CallbackQuery, callback_data: AdminNurseryCb, session: AsyncSession) -> None:
    nursery = await NurseryRepository(session).get(callback_data.nursery_id)
    await callback.answer()
    if nursery and nursery.latitude is not None:
        await callback.message.answer_location(float(nursery.latitude), float(nursery.longitude))


# ---------------- E'lonlar ----------------
def _resolve_filter(flt: str) -> tuple[str, tuple[ProductStatus, ...] | None, int | None]:
    if flt.startswith("n") and flt[1:].isdigit():
        return f"Pitomnik #{flt[1:]} e'lonlari", None, int(flt[1:])
    label, statuses = ADMIN_PRODUCT_FILTERS.get(flt, ADMIN_PRODUCT_FILTERS["all"])
    return label, statuses, None


async def _filters_view(session: AsyncSession):
    repo = ProductRepository(session)
    counts = {key: await repo.count_filtered(statuses) for key, (_, statuses) in ADMIN_PRODUCT_FILTERS.items()}
    return "E'lonlar bo'limi. Filtrni tanlang:", admin_product_filters_kb(counts)


@router.message(F.text == t.BTN_ADMIN_PRODUCTS)
async def products(message: Message, session: AsyncSession) -> None:
    text, kb = await _filters_view(session)
    await message.answer(text, reply_markup=kb)


@router.callback_query(AdminProductCb.filter(F.action == "filters"))
async def products_filters(callback: CallbackQuery, session: AsyncSession) -> None:
    await callback.answer()
    text, kb = await _filters_view(session)
    if callback.message.photo:
        await callback.message.answer(text, reply_markup=kb)
    else:
        await callback.message.edit_text(text, reply_markup=kb)


@router.callback_query(AdminProductCb.filter(F.action == "list"))
async def products_list(callback: CallbackQuery, callback_data: AdminProductCb, session: AsyncSession) -> None:
    await callback.answer()
    label, statuses, nursery_id = _resolve_filter(callback_data.flt)
    repo = ProductRepository(session)
    total = await repo.count_filtered(statuses, nursery_id)
    items = await repo.list_filtered(callback_data.page * PER_PAGE, PER_PAGE, statuses, nursery_id)
    text = f"{label}: {total} ta." if total else f"{label}: e'lonlar yo'q."
    kb = admin_products_kb(items, callback_data.page, total, callback_data.flt)
    if callback.message.photo:
        await callback.message.answer(text, reply_markup=kb)
    else:
        await callback.message.edit_text(text, reply_markup=kb)


def _admin_caption(product: Product) -> str:
    nursery = product.nursery
    lines = [
        build_caption(product.title, product.description, product.price),
        "",
        "— — — (faqat administrator uchun)",
        f"E'lon #{product.id} · {t.STATUS_LABELS[product.status.value]} · Qolgan: {format_quantity(product.quantity)}",
        f"Kanal: {escape_html(product.channel.display_name) if product.channel else '—'}",
        f"Pitomnik: #{nursery.id} {escape_html(nursery.name)} · {escape_html(nursery.phone)}",
        f"Yaratilgan: {format_dt(product.created_at)}",
    ]
    if product.channel_message_id:
        lines.append(f"Kanal message_id: {product.channel_message_id}")
    if product.last_error:
        lines.append(f"Oxirgi xato ({product.publish_attempts} urinish): {escape_html(product.last_error[:200])}")
    return "\n".join(lines)[:1024]


@router.callback_query(AdminProductCb.filter(F.action == "view"))
async def product_view(callback: CallbackQuery, callback_data: AdminProductCb, session: AsyncSession) -> None:
    product = await ProductRepository(session).get_with_nursery(callback_data.product_id)
    if product is None:
        await callback.answer("E'lon topilmadi.", show_alert=True)
        return
    await callback.answer()
    await callback.message.answer_photo(
        product.telegram_file_id,
        caption=_admin_caption(product),
        reply_markup=admin_product_kb(product, callback_data.page, callback_data.flt),
    )


@router.callback_query(AdminProductCb.filter(F.action.in_({"approve", "reject", "retry", "archive"})))
async def product_action(
    callback: CallbackQuery, callback_data: AdminProductCb, session: AsyncSession,
    settings: Settings, bot: Bot, channel_service: ChannelService,
) -> None:
    service = ProductService(session, settings)
    action = callback_data.action
    try:
        if action == "approve":
            product = await service.approve(callback_data.product_id)
        elif action == "reject":
            product = await service.reject(callback_data.product_id)
        elif action == "retry":
            product = await service.request_retry(callback_data.product_id)
        else:
            product = await service.admin_archive(callback_data.product_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return

    owner_id = product.nursery.telegram_user_id
    title = escape_html(product.title)
    result_text = ""
    if action in ("approve", "retry"):
        result = await channel_service.publish(product.id)
        if result in (PublishResult.PUBLISHED, PublishResult.ALREADY_PUBLISHED):
            result_text = "Kanalga chiqarildi."
            await notify_user(bot, owner_id, f"E'loningiz tasdiqlandi va kanalga chiqarildi: <b>{title}</b>")
        else:
            result_text = "Saqlandi, kanalga yuborish keyinroq qayta uriniladi."
            if action == "approve":
                await notify_user(bot, owner_id, f"E'loningiz tasdiqlandi: <b>{title}</b>")
    elif action == "reject":
        result_text = "Rad etildi."
        await notify_user(bot, owner_id, f"E'loningiz administrator tomonidan rad etildi: <b>{title}</b>")
    else:
        deleted = await channel_service.delete_post(product) if product.channel_message_id else False
        result_text = "Arxivlandi." + (" Kanaldagi post o'chirildi." if deleted else "")

    await callback.answer(result_text, show_alert=True)
    try:
        await callback.message.edit_reply_markup(reply_markup=None)
    except TelegramAPIError:
        pass


# ---------------- Foydalanuvchilar ----------------
async def _users_view(session: AsyncSession, settings: Settings):
    db_admins = await AdminRepository(session).list_all()
    blocked = await NurseryRepository(session).count(NurseryStatus.BLOCKED)
    lines = ["<b>Administratorlar</b>"]
    for uid in sorted(settings.admin_id_set):
        lines.append(f"• <code>{uid}</code> (.env)")
    for admin in db_admins:
        lines.append(f"• <code>{admin.telegram_user_id}</code>")
    lines.append(f"\nBloklangan pitomniklar: {blocked} ta (boshqarish — «Pitomniklar» bo'limida).")
    removable = [a.telegram_user_id for a in db_admins if a.telegram_user_id not in settings.admin_id_set]
    return "\n".join(lines), admin_users_kb(removable)


@router.message(F.text == t.BTN_ADMIN_USERS)
async def users(message: Message, session: AsyncSession, settings: Settings) -> None:
    text, kb = await _users_view(session, settings)
    await message.answer(text, reply_markup=kb)


@router.callback_query(AdminUserCb.filter(F.action == "add"))
async def user_add(callback: CallbackQuery, state: FSMContext) -> None:
    await callback.answer()
    await state.set_state(AdminInput.new_admin_id)
    await callback.message.answer(
        "Yangi administratorning Telegram ID raqamini yuboring:", reply_markup=cancel_kb()
    )


@router.message(AdminInput.new_admin_id, TEXT_INPUT)
async def user_add_value(
    message: Message, state: FSMContext, session: AsyncSession, settings: Settings, bot: Bot
) -> None:
    raw = message.text.strip()
    if not raw.isdigit():
        await message.answer("Telegram ID faqat raqamlardan iborat bo'lishi kerak.")
        return
    try:
        await AdminService(session, settings).add_admin(int(raw))
    except ServiceError as e:
        await message.answer(e.message)
        return
    await state.clear()
    await set_admin_commands(bot, int(raw))
    await message.answer(f"Administrator qo'shildi: <code>{raw}</code>", reply_markup=admin_menu())


@router.callback_query(AdminUserCb.filter(F.action == "remove"))
async def user_remove(
    callback: CallbackQuery, callback_data: AdminUserCb, session: AsyncSession, settings: Settings, bot: Bot
) -> None:
    if callback_data.user_id == callback.from_user.id:
        await callback.answer("O'zingizni o'chira olmaysiz.", show_alert=True)
        return
    try:
        await AdminService(session, settings).remove_admin(callback_data.user_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await set_admin_commands(bot, callback_data.user_id, enabled=False)
    await callback.answer("O'chirildi.")
    text, kb = await _users_view(session, settings)
    await callback.message.edit_text(text, reply_markup=kb)


# ---------------- Statistika ----------------
@router.message(F.text == t.BTN_ADMIN_STATS)
async def stats(message: Message, session: AsyncSession, settings: Settings) -> None:
    s = await AdminService(session, settings).stats()
    total_products = sum(s.products_by_status.values())
    lines = [
        "<b>Statistika</b>",
        f"Pitomniklar: {s.nurseries_total} (faol: {s.nurseries_active}, bloklangan: {s.nurseries_blocked})",
        f"E'lonlar jami: {total_products}",
        f"Bugun qo'shilgan: {s.products_today}",
        f"So'nggi 7 kunda: {s.products_week}",
        "",
        "<b>Holatlar bo'yicha</b>",
    ]
    for status in ProductStatus:
        lines.append(f"{t.STATUS_LABELS[status.value]}: {s.products_by_status.get(status, 0)}")
    await message.answer("\n".join(lines))


# ---------------- Sozlamalar ----------------
def _on_off(value: bool) -> str:
    return "yoqilgan" if value else "o'chirilgan"


async def _settings_text(session: AsyncSession, settings: Settings) -> str:
    mode = await BotSettingsService(session, settings).get_publish_mode()
    channels = await ChannelRegistryService(session).list_all()
    active = sum(1 for c in channels if c.is_active)
    return (
        "<b>⚙️ Sozlamalar</b>\n"
        f"Kanallar: {len(channels)} ta (faol: {active})\n"
        f"Chiqarish rejimi: {MODE_LABELS[mode]}\n"
        f"Tahrirlash: {_on_off(settings.allow_edit)}\n"
        f"O'chirish: {_on_off(settings.allow_delete)}\n"
        f"Gul nomi limiti: {settings.title_max_length} belgi\n"
        f"Tavsif limiti: {settings.description_max_length} belgi\n"
        f"Qayta urinishlar: {settings.publish_max_attempts} marta"
    )


@router.message(F.text == t.BTN_ADMIN_SETTINGS)
async def settings_view(message: Message, session: AsyncSession, settings: Settings) -> None:
    await message.answer(await _settings_text(session, settings), reply_markup=admin_settings_kb())


@router.callback_query(AdminSettingsCb.filter(F.action == "toggle_mode"))
async def toggle_mode(callback: CallbackQuery, session: AsyncSession, settings: Settings) -> None:
    mode = await BotSettingsService(session, settings).toggle_publish_mode()
    await callback.answer(f"Rejim: {MODE_LABELS[mode]}")
    await callback.message.edit_text(await _settings_text(session, settings), reply_markup=admin_settings_kb())


# ---------------- Kanallar ----------------
async def _channels_view(session: AsyncSession):
    service = ChannelRegistryService(session)
    channels = await service.list_all()
    counts = await service.published_counts()
    if not channels:
        text = (
            "<b>📢 Kanallar</b>\n\nHali kanal ulanmagan. «Kanal qo'shish» tugmasini bosing — "
            "Telegram kanal tanlash oynasini ochadi va botni kerakli huquqlar bilan qo'shadi."
        )
    else:
        lines = ["<b>📢 Kanallar</b>", "🟢 faol — pitomniklar tanlay oladi, ⚪️ o'chirilgan", ""]
        for ch in channels:
            icon = "🟢" if ch.is_active else "⚪️"
            lines.append(f"{icon} {escape_html(ch.display_name)} — {counts.get(ch.id, 0)} ta e'lon")
        text = "\n".join(lines)
    return text, admin_channels_kb(channels)


@router.callback_query(AdminChannelCb.filter(F.action == "list"))
async def channels_list(callback: CallbackQuery, session: AsyncSession) -> None:
    await callback.answer()
    text, kb = await _channels_view(session)
    await callback.message.edit_text(text, reply_markup=kb)


_OFF = "⚪️ o'chirilgan"


def _channel_text(channel) -> str:
    return (
        f"<b>📢 {escape_html(channel.title)}</b>\n"
        f"Username: {'@' + escape_html(channel.username) if channel.username else '—'}\n"
        f"Chat ID: <code>{channel.chat_id}</code>\n"
        f"Holat: {'🟢 faol' if channel.is_active else _OFF}\n"
        f"Qo'shilgan: {format_dt(channel.created_at)}"
    )


@router.callback_query(AdminChannelCb.filter(F.action == "view"))
async def channel_view(callback: CallbackQuery, callback_data: AdminChannelCb, session: AsyncSession) -> None:
    try:
        channel = await ChannelRegistryService(session).get(callback_data.channel_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer()
    await callback.message.edit_text(_channel_text(channel), reply_markup=admin_channel_kb(channel))


@router.callback_query(AdminChannelCb.filter(F.action == "toggle"))
async def channel_toggle(callback: CallbackQuery, callback_data: AdminChannelCb, session: AsyncSession) -> None:
    service = ChannelRegistryService(session)
    try:
        channel = await service.get(callback_data.channel_id)
        channel = await service.set_active(channel.id, not channel.is_active)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    await callback.answer("Yoqildi." if channel.is_active else "O'chirib qo'yildi.")
    await callback.message.edit_text(_channel_text(channel), reply_markup=admin_channel_kb(channel))


def _rights_text(info: dict) -> str:
    def yn(v: bool) -> str:
        return "✅" if v else "❌"

    return (
        f"Bot holati: {info['status']}\n"
        f"{yn(info['can_post_messages'])} Post yuborish\n"
        f"{yn(info['can_edit_messages'])} Tahrirlash\n"
        f"{yn(info['can_delete_messages'])} O'chirish"
    )


@router.callback_query(AdminChannelCb.filter(F.action == "check"))
async def channel_check(
    callback: CallbackQuery, callback_data: AdminChannelCb, session: AsyncSession,
    channel_service: ChannelService,
) -> None:
    try:
        channel = await ChannelRegistryService(session).get(callback_data.channel_id)
        info = await channel_service.check_permissions(channel.chat_id)
    except ServiceError as e:
        await callback.answer(e.message, show_alert=True)
        return
    except TelegramAPIError as e:
        await callback.answer(f"Kanalni tekshirib bo'lmadi: {e.message}"[:200], show_alert=True)
        return
    await callback.answer(_rights_text(info), show_alert=True)


@router.callback_query(AdminChannelCb.filter(F.action == "add"))
async def channel_add(callback: CallbackQuery, state: FSMContext) -> None:
    await callback.answer()
    await state.set_state(AdminInput.channel_pick)
    await callback.message.answer(
        "Pastdagi «📢 Kanalni tanlash» tugmasini bosing va kanalni tanlang. "
        "Bot kanalga post yuborish, tahrirlash va o'chirish huquqlari bilan qo'shiladi.\n\n"
        "Siz o'sha kanalda administrator bo'lishingiz kerak.",
        reply_markup=pick_channel_kb(),
    )


@router.message(F.chat_shared)
async def channel_shared(
    message: Message, state: FSMContext, session: AsyncSession, channel_service: ChannelService, bot: Bot,
) -> None:
    shared = message.chat_shared
    title = shared.title
    username = shared.username
    if not title:
        try:
            chat = await bot.get_chat(shared.chat_id)
            title, username = chat.title, chat.username
        except TelegramAPIError:
            title = str(shared.chat_id)
    channel, created = await ChannelRegistryService(session).upsert(shared.chat_id, title, username)
    await state.clear()
    try:
        rights = "\n\n" + _rights_text(await channel_service.check_permissions(channel.chat_id))
    except TelegramAPIError:
        rights = "\n\n⚠️ Botning kanaldagi huquqlarini tekshirib bo'lmadi. Bot kanalda admin ekanini tekshiring."
    action = "Kanal qo'shildi" if created else "Kanal yangilandi"
    await message.answer(
        f"{action}: "
        f"<b>{escape_html(channel.display_name)}</b>{rights}",
        reply_markup=admin_menu(),
    )
