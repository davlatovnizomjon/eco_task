from decimal import Decimal

import pytest

from app.utils.validators import ValidationError, clean_text, normalize_phone, parse_price

MAX = Decimal("1000000000000")


@pytest.mark.parametrize(
    "raw,expected",
    [
        ("50000", Decimal("50000")),
        ("50 000", Decimal("50000")),
        ("50.000", Decimal("50000")),
        ("1,250,000", Decimal("1250000")),
        ("50000 so'm", Decimal("50000")),
        ("1500.50", Decimal("1500.50")),
        ("1500,5", Decimal("1500.50")),
    ],
)
def test_parse_price_valid(raw, expected):
    assert parse_price(raw, MAX) == expected


@pytest.mark.parametrize("raw", ["", "0", "-5", "abc", "12a", "0.00", "1.2.3", "  "])
def test_parse_price_invalid(raw):
    with pytest.raises(ValidationError):
        parse_price(raw, MAX)


def test_parse_price_too_large():
    with pytest.raises(ValidationError):
        parse_price("5000", Decimal("1000"))


def test_clean_text_rejects_empty_and_long():
    with pytest.raises(ValidationError):
        clean_text("   ", "Gul nomi", 10)
    with pytest.raises(ValidationError):
        clean_text("x" * 11, "Gul nomi", 10)
    assert clean_text("  Atirgul   qizil ", "Gul nomi", 50) == "Atirgul qizil"


@pytest.mark.parametrize(
    "raw,expected",
    [
        ("+998 90 123-45-67", "+998901234567"),
        ("998901234567", "+998901234567"),
        ("901234567", "+998901234567"),
    ],
)
def test_normalize_phone(raw, expected):
    assert normalize_phone(raw) == expected


@pytest.mark.parametrize("raw", ["", "abc", "12345", "+99890123456789012"])
def test_normalize_phone_invalid(raw):
    with pytest.raises(ValidationError):
        normalize_phone(raw)
