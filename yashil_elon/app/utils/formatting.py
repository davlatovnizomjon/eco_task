from datetime import UTC, datetime
from decimal import ROUND_HALF_UP, Decimal
from html import escape
from zoneinfo import ZoneInfo

LOCAL_TZ = ZoneInfo("Asia/Tashkent")


def escape_html(text: str) -> str:
    return escape(text, quote=False)


def format_price(price: Decimal) -> str:
    """50000 -> '50 000', 1500.5 -> '1 500,50'."""
    value = Decimal(price).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    integer, _, fraction = f"{value:.2f}".partition(".")
    grouped = f"{int(integer):,}".replace(",", " ")
    if fraction and fraction != "00":
        return f"{grouped},{fraction}"
    return grouped


def format_quantity(quantity: int | None) -> str:
    return "kiritilmagan" if quantity is None else f"{quantity} ta"


def build_caption(title: str, description: str, price: Decimal) -> str:
    """Kanal posti matni (HTML).

    Qat'iy tartib: nom (qalin) -> tavsif (oddiy) -> narx (qalin).
    Hech qanday emoji, yorliq yoki pitomnik ma'lumoti qo'shilmaydi.
    """
    return (
        f"<b>{escape_html(title)}</b>\n\n"
        f"{escape_html(description)}\n\n"
        f"<b>{format_price(price)} so'm</b>"
    )


def caption_plain_length(title: str, description: str, price: Decimal) -> int:
    """Telegram caption limiti teglarsiz matn uzunligi bo'yicha hisoblanadi."""
    return len(f"{title}\n\n{description}\n\n{format_price(price)} so'm")


def format_dt(value: datetime | None) -> str:
    """Bazadagi vaqtni (UTC) Toshkent vaqtida ko'rsatadi."""
    if value is None:
        return ""
    if value.tzinfo is None:  # SQLite timezone saqlamaydi - qiymat UTC
        value = value.replace(tzinfo=UTC)
    return value.astimezone(LOCAL_TZ).strftime("%d.%m.%Y %H:%M")
