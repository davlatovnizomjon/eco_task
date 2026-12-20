import re
from decimal import Decimal, InvalidOperation


class ValidationError(Exception):
    """Foydalanuvchiga ko'rsatiladigan validatsiya xatosi."""

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


def clean_text(value: str | None, field_name: str, max_length: int, multiline: bool = False) -> str:
    text = (value or "").strip()
    if multiline:
        # Ortiqcha bo'sh qatorlarni qisqartiramiz.
        text = re.sub(r"\n{3,}", "\n\n", text.replace("\r\n", "\n"))
    else:
        text = re.sub(r"\s+", " ", text)
    if not text:
        raise ValidationError(f"{field_name} bo'sh bo'lmasligi kerak.")
    if len(text) > max_length:
        raise ValidationError(
            f"{field_name} {max_length} belgidan oshmasligi kerak (hozir {len(text)} ta)."
        )
    return text


_PRICE_SUFFIX_RE = re.compile(r"(so['ʻ’`]?m|сум|sum|uzs)$", re.IGNORECASE)
_PLAIN_RE = re.compile(r"^\d+(?:[.,]\d{1,2})?$")
_GROUPED_RE = re.compile(r"^\d{1,3}(?:([.,])\d{3})(?:\1\d{3})*$")


def parse_price(raw: str | None, max_value: Decimal) -> Decimal:
    """'50000', '50 000', '50.000', '50 000 so'm', '1500.50' kabi qiymatlarni qabul qiladi."""
    error = ValidationError(
        "Narx noto'g'ri. Iltimos, faqat raqam kiriting, masalan: 50000 yoki 50 000."
    )
    text = (raw or "").strip()
    text = _PRICE_SUFFIX_RE.sub("", text).strip()
    text = re.sub(r"[\s _']", "", text)
    if not text:
        raise error
    if text.startswith("-"):
        raise ValidationError("Narx noldan katta bo'lishi kerak.")

    if _GROUPED_RE.match(text):
        normalized = re.sub(r"[.,]", "", text)
    elif _PLAIN_RE.match(text):
        normalized = text.replace(",", ".")
    else:
        raise error

    try:
        price = Decimal(normalized)
    except InvalidOperation:
        raise error from None
    if price <= 0:
        raise ValidationError("Narx noldan katta bo'lishi kerak.")
    if price > max_value:
        raise ValidationError("Narx juda katta. Iltimos, to'g'ri qiymat kiriting.")
    return price.quantize(Decimal("0.01"))


_QUANTITY_SUFFIX_RE = re.compile(r"(ta|dona)$", re.IGNORECASE)
QUANTITY_MAX = 1_000_000


def parse_quantity(raw: str | None, minimum: int = 1) -> int:
    """Accepts '10', '10 ta', '10 dona', '1 000'."""
    text = _QUANTITY_SUFFIX_RE.sub("", (raw or "").strip())
    text = re.sub(r"\s", "", text)
    if not re.fullmatch(r"[0-9]{1,10}", text):
        raise ValidationError("Soni noto'g'ri. Iltimos, butun son kiriting, masalan: 10.")
    value = int(text)
    if value < minimum:
        raise ValidationError(f"Soni kamida {minimum} bo'lishi kerak.")
    if value > QUANTITY_MAX:
        raise ValidationError(f"Soni {QUANTITY_MAX} dan oshmasligi kerak.")
    return value


def normalize_phone(raw: str | None) -> str:
    text = re.sub(r"[\s\-()]", "", (raw or "").strip())
    if text.startswith("00"):
        text = "+" + text[2:]
    digits = text[1:] if text.startswith("+") else text
    if not digits.isdigit():
        raise ValidationError("Telefon raqami noto'g'ri. Masalan: +998901234567")
    if len(digits) == 9:  # O'zbekiston mahalliy formati: 901234567
        digits = "998" + digits
    if not 10 <= len(digits) <= 15:
        raise ValidationError("Telefon raqami noto'g'ri. Masalan: +998901234567")
    return "+" + digits
