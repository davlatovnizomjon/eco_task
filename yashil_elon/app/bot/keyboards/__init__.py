"""Klaviaturalar. Bot API 9.4+ rangli tugmalari (style) va o'chirilgan tugmalar ishlatiladi:
  success (yashil) - tasdiqlash, danger (qizil) - o'chirish/bekor qilish/bloklash,
  primary (ko'k) - asosiy amallar. Eski Telegram ilovalari style'ni e'tiborsiz qoldiradi.
"""
from collections.abc import Callable, Sequence

from aiogram.enums import ButtonStyle
from aiogram.filters.callback_data import CallbackData
from aiogram.types import (
    ChatAdministratorRights,
    DisabledButton,
    InlineKeyboardButton,
    InlineKeyboardMarkup,
    KeyboardButton,
    KeyboardButtonRequestChat,
    ReplyKeyboardMarkup,
)
from aiogram.utils.keyboard import InlineKeyboardBuilder

from app.bot import texts as t
from app.bot.callbacks import (
    AdminChannelCb,
    AdminNurseryCb,
    AdminProductCb,
    AdminSaleCb,
    AdminSettingsCb,
    AdminUserCb,
    ChannelPickCb,
    DraftCb,
    EditCb,
    MyProductCb,
    RegCb,
)
from app.database.models import Channel, Nursery, NurseryStatus, Product, ProductStatus

PER_PAGE = 8
CHANNEL_REQUEST_ID = 1

PRIMARY = ButtonStyle.PRIMARY
SUCCESS = ButtonStyle.SUCCESS
DANGER = ButtonStyle.DANGER


def ib(text: str, cb: CallbackData | str, style: ButtonStyle | None = None) -> InlineKeyboardButton:
    data = cb if isinstance(cb, str) else cb.pack()
    return InlineKeyboardButton(text=text, callback_data=data, style=style)


def disabled_ib(text: str) -> InlineKeyboardButton:
    """Bosilmaydigan (o'chirilgan) tugma - masalan, sahifa raqami."""
    return InlineKeyboardButton(text=text, callback_data="noop", disabled=DisabledButton())


def rb(text: str, style: ButtonStyle | None = None, **kwargs) -> KeyboardButton:
    return KeyboardButton(text=text, style=style, **kwargs)


def _reply(rows: list[list[KeyboardButton]], placeholder: str | None = None) -> ReplyKeyboardMarkup:
    return ReplyKeyboardMarkup(keyboard=rows, resize_keyboard=True, input_field_placeholder=placeholder)


def main_menu(is_admin: bool = False) -> ReplyKeyboardMarkup:
    """Asosiy menyu. Administratorga qo'shimcha «Admin panel» tugmasi ko'rsatiladi."""
    rows = [
        [rb(t.BTN_ADD_PRODUCT, PRIMARY)],
        [rb(t.BTN_MY_PRODUCTS), rb(t.BTN_PROFILE)],
        [rb(t.BTN_HELP)],
    ]
    if is_admin:
        rows.append([rb(t.BTN_ADMIN_PANEL, SUCCESS)])
    return _reply(rows, placeholder="Bo'limni tanlang")


def admin_menu() -> ReplyKeyboardMarkup:
    return _reply([
        [rb(t.BTN_ADMIN_PRODUCTS, PRIMARY), rb(t.BTN_ADMIN_NURSERIES, PRIMARY)],
        [rb(t.BTN_ADMIN_SALES, SUCCESS), rb(t.BTN_ADMIN_STATS)],
        [rb(t.BTN_ADMIN_USERS), rb(t.BTN_ADMIN_SETTINGS)],
        [rb(t.BTN_MAIN_MENU)],
    ], placeholder="Administrator menyusi")


def cancel_kb() -> ReplyKeyboardMarkup:
    return _reply([[rb(t.BTN_CANCEL, DANGER)]])


def phone_kb() -> ReplyKeyboardMarkup:
    return _reply([
        [rb(t.BTN_SEND_PHONE, PRIMARY, request_contact=True)],
        [rb(t.BTN_CANCEL, DANGER)],
    ], placeholder="+998901234567")


def location_kb() -> ReplyKeyboardMarkup:
    return _reply([
        [rb(t.BTN_SEND_LOCATION, PRIMARY, request_location=True)],
        [rb(t.BTN_SKIP)],
        [rb(t.BTN_CANCEL, DANGER)],
    ])


def _channel_rights() -> ChatAdministratorRights:
    no = False
    return ChatAdministratorRights(
        is_anonymous=no, can_manage_chat=no, can_delete_messages=True, can_manage_video_chats=no,
        can_restrict_members=no, can_promote_members=no, can_change_info=no, can_invite_users=no,
        can_post_stories=no, can_edit_stories=no, can_delete_stories=no, can_send_welcome_messages=no,
        can_post_messages=True, can_edit_messages=True,
    )


def pick_channel_kb() -> ReplyKeyboardMarkup:
    """Telegram'ning o'z oynasi orqali kanal tanlash. Bot kerakli huquqlar bilan avtomatik qo'shiladi."""
    rights = _channel_rights()
    return _reply([
        [rb(t.BTN_PICK_CHANNEL, PRIMARY, request_chat=KeyboardButtonRequestChat(
            request_id=CHANNEL_REQUEST_ID,
            chat_is_channel=True,
            user_administrator_rights=rights,
            bot_administrator_rights=rights,
            request_title=True,
            request_username=True,
        ))],
        [rb(t.BTN_CANCEL, DANGER)],
    ])


def registration_confirm_kb() -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[
        ib("✅ Tasdiqlash", RegCb(action="confirm"), SUCCESS),
        ib("🔄 Qaytadan", RegCb(action="restart")),
    ]])


def profile_kb() -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[
        ib("✏️ Profilni yangilash", RegCb(action="edit"), PRIMARY),
    ]])


def choose_channel_kb(channels: Sequence[Channel]) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for channel in channels:
        builder.row(ib(f"📢 {short(channel.display_name, 50)}", ChannelPickCb(channel_id=channel.id), PRIMARY))
    return builder.as_markup()


def draft_confirm_kb() -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[
        ib("✅ Tasdiqlash", DraftCb(action="confirm"), SUCCESS),
        ib("✖️ Bekor qilish", DraftCb(action="cancel"), DANGER),
    ]])


def _pagination(
    builder: InlineKeyboardBuilder, page: int, total: int, make: Callable[[int], CallbackData]
) -> None:
    pages = max(1, (total + PER_PAGE - 1) // PER_PAGE)
    if pages <= 1:
        return
    prev_btn = ib("« Oldingi", make(page - 1)) if page > 0 else disabled_ib("« Oldingi")
    next_btn = ib("Keyingi »", make(page + 1)) if page < pages - 1 else disabled_ib("Keyingi »")
    builder.row(prev_btn, disabled_ib(f"{page + 1}/{pages}"), next_btn)


def short(text: str, limit: int = 40) -> str:
    return text if len(text) <= limit else text[: limit - 1] + "…"


STATUS_ICONS = {
    ProductStatus.DRAFT: "📝",
    ProductStatus.PENDING: "⏳",
    ProductStatus.QUEUED: "🔁",
    ProductStatus.PUBLISHING: "📤",
    ProductStatus.PUBLISHED: "✅",
    ProductStatus.REJECTED: "⛔",
    ProductStatus.ARCHIVED: "🗄",
}


# ---------- Mening e'lonlarim ----------
def my_products_kb(products: Sequence[Product], page: int, total: int) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for p in products:
        builder.row(ib(
            f"{STATUS_ICONS[p.status]} #{p.id} {short(p.title)}",
            MyProductCb(action="view", product_id=p.id, page=page),
        ))
    _pagination(builder, page, total, lambda pg: MyProductCb(action="list", page=pg))
    return builder.as_markup()


def my_product_kb(product: Product, page: int, allow_edit: bool, allow_delete: bool) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    row = []
    if allow_edit:
        row.append(ib("✏️ Tahrirlash", MyProductCb(action="edit", product_id=product.id, page=page), PRIMARY))
    if allow_delete:
        row.append(ib("🗑 O'chirish", MyProductCb(action="delete", product_id=product.id, page=page), DANGER))
    if row:
        builder.row(*row)
    builder.row(ib("« Ro'yxat", MyProductCb(action="list", page=page)))
    return builder.as_markup()


FIELD_ICONS = {"photo": "🖼", "title": "🏷", "description": "📝", "price": "💰", "quantity": "🔢"}


def edit_fields_kb(product_id: int) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for field, label in t.FIELD_LABELS.items():
        builder.add(ib(f"{FIELD_ICONS[field]} {label}", EditCb(product_id=product_id, field=field)))
    builder.adjust(2)
    return builder.as_markup()


def delete_confirm_kb(product_id: int, page: int) -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[
        ib("🗑 Ha, o'chirish", MyProductCb(action="delete_yes", product_id=product_id, page=page), DANGER),
        ib("Yo'q", MyProductCb(action="view", product_id=product_id, page=page)),
    ]])


# ---------- Administrator ----------
ADMIN_PRODUCT_FILTERS: dict[str, tuple[str, tuple[ProductStatus, ...] | None]] = {
    "pending": ("⏳ Moderatsiyada", (ProductStatus.PENDING,)),
    "queue": ("🔁 Navbatda / xatolik", (ProductStatus.QUEUED, ProductStatus.PUBLISHING)),
    "published": ("✅ Chiqarilgan", (ProductStatus.PUBLISHED,)),
    "rejected": ("⛔ Rad etilgan", (ProductStatus.REJECTED,)),
    "archived": ("🗄 Arxiv", (ProductStatus.ARCHIVED,)),
    "all": ("📚 Barchasi", None),
}


def admin_product_filters_kb(counts: dict[str, int]) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for key, (label, _) in ADMIN_PRODUCT_FILTERS.items():
        text = f"{label} ({counts.get(key, 0)})"
        if counts.get(key, 0) == 0:
            builder.add(disabled_ib(text))
        else:
            style = PRIMARY if key in ("pending", "queue") else None
            builder.add(ib(text, AdminProductCb(action="list", flt=key), style))
    builder.adjust(2)
    return builder.as_markup()


def admin_products_kb(products: Sequence[Product], page: int, total: int, flt: str) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for p in products:
        builder.row(ib(
            f"{STATUS_ICONS[p.status]} #{p.id} {short(p.title, 30)}",
            AdminProductCb(action="view", product_id=p.id, page=page, flt=flt),
        ))
    _pagination(builder, page, total, lambda pg: AdminProductCb(action="list", page=pg, flt=flt))
    builder.row(ib("« Filtrlar", AdminProductCb(action="filters")))
    return builder.as_markup()


def admin_product_kb(product: Product, page: int = 0, flt: str = "all") -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()

    def cb(action: str) -> AdminProductCb:
        return AdminProductCb(action=action, product_id=product.id, page=page, flt=flt)

    status = product.status
    if status in (ProductStatus.PENDING, ProductStatus.REJECTED):
        builder.add(ib("✅ Tasdiqlash", cb("approve"), SUCCESS))
    if status == ProductStatus.PENDING:
        builder.add(ib("⛔ Rad etish", cb("reject"), DANGER))
    if status in (ProductStatus.QUEUED, ProductStatus.PUBLISHING) and product.channel_message_id is None:
        builder.add(ib("🔁 Qayta yuborish", cb("retry"), PRIMARY))
    if status != ProductStatus.ARCHIVED:
        builder.add(ib("🗄 Arxivlash", cb("archive"), DANGER))
    builder.add(ib("« Ro'yxat", cb("list")))
    builder.adjust(2)
    return builder.as_markup()


def sales_kb(page: int, total: int) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    _pagination(builder, page, total, lambda pg: AdminSaleCb(action="list", page=pg))
    return builder.as_markup()


def _remove_post_button(product_id: int) -> InlineKeyboardButton:
    return ib("🗄 Kanaldan olib tashlash", AdminProductCb(action="archive", product_id=product_id), DANGER)


def sold_out_kb(product_id: int) -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[_remove_post_button(product_id)]])


def sale_done_kb(sale_id: int, product: Product) -> InlineKeyboardMarkup:
    """Undo for a mistyped amount; a sold-out plant can also be taken off the channel."""
    rows = [[ib("↩️ Sotuvni bekor qilish", AdminSaleCb(action="undo", sale_id=sale_id))]]
    if product.quantity == 0:
        rows.append([_remove_post_button(product.id)])
    return InlineKeyboardMarkup(inline_keyboard=rows)


def moderation_kb(product_id: int) -> InlineKeyboardMarkup:
    return InlineKeyboardMarkup(inline_keyboard=[[
        ib("✅ Tasdiqlash", AdminProductCb(action="approve", product_id=product_id), SUCCESS),
        ib("⛔ Rad etish", AdminProductCb(action="reject", product_id=product_id), DANGER),
    ]])


def admin_nurseries_kb(rows: Sequence[tuple[Nursery, int]], page: int, total: int) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for nursery, count in rows:
        icon = "🚫" if nursery.status == NurseryStatus.BLOCKED else "🏡"
        builder.row(ib(
            f"{icon} #{nursery.id} {short(nursery.name, 30)} · {count} e'lon",
            AdminNurseryCb(action="view", nursery_id=nursery.id, page=page),
        ))
    _pagination(builder, page, total, lambda pg: AdminNurseryCb(action="list", page=pg))
    builder.row(
        ib("📄 To'liq ro'yxat", AdminNurseryCb(action="full"), PRIMARY),
        ib("📥 Excel yuklab olish", AdminNurseryCb(action="excel"), SUCCESS),
    )
    return builder.as_markup()


def admin_nursery_kb(nursery: Nursery, page: int) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    if nursery.status == NurseryStatus.BLOCKED:
        builder.add(ib("🔓 Blokdan chiqarish", AdminNurseryCb(action="unblock", nursery_id=nursery.id, page=page), SUCCESS))
    else:
        builder.add(ib("🚫 Bloklash", AdminNurseryCb(action="block", nursery_id=nursery.id, page=page), DANGER))
    builder.add(ib("📰 E'lonlari", AdminProductCb(action="list", flt=f"n{nursery.id}"), PRIMARY))
    if nursery.latitude is not None:
        builder.add(ib("📍 Lokatsiya", AdminNurseryCb(action="location", nursery_id=nursery.id, page=page)))
    builder.add(ib("« Ro'yxat", AdminNurseryCb(action="list", page=page)))
    builder.adjust(2)
    return builder.as_markup()


def admin_users_kb(removable_ids: Sequence[int]) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    builder.row(ib("➕ Administrator qo'shish", AdminUserCb(action="add"), SUCCESS))
    for uid in removable_ids:
        builder.row(ib(f"➖ O'chirish: {uid}", AdminUserCb(action="remove", user_id=uid), DANGER))
    return builder.as_markup()


def admin_settings_kb() -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    builder.row(ib("📢 Kanallar", AdminChannelCb(action="list"), PRIMARY))
    builder.row(ib("🔀 Chiqarish rejimini almashtirish", AdminSettingsCb(action="toggle_mode")))
    return builder.as_markup()


def admin_channels_kb(channels: Sequence[Channel]) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    for ch in channels:
        icon = "🟢" if ch.is_active else "⚪️"
        builder.row(ib(f"{icon} {short(ch.display_name, 45)}", AdminChannelCb(action="view", channel_id=ch.id)))
    builder.row(ib("➕ Kanal qo'shish", AdminChannelCb(action="add"), SUCCESS))
    return builder.as_markup()


def admin_channel_kb(channel: Channel) -> InlineKeyboardMarkup:
    builder = InlineKeyboardBuilder()
    if channel.is_active:
        builder.add(ib("⏸ O'chirib qo'yish", AdminChannelCb(action="toggle", channel_id=channel.id), DANGER))
    else:
        builder.add(ib("▶️ Yoqish", AdminChannelCb(action="toggle", channel_id=channel.id), SUCCESS))
    builder.add(ib("🔎 Huquqlarni tekshirish", AdminChannelCb(action="check", channel_id=channel.id), PRIMARY))
    builder.add(ib("« Kanallar", AdminChannelCb(action="list")))
    builder.adjust(2)
    return builder.as_markup()
