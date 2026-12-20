from decimal import Decimal

from app.utils.formatting import build_caption, format_price


def test_format_price():
    assert format_price(Decimal("50000")) == "50 000"
    assert format_price(Decimal("1250000.00")) == "1 250 000"
    assert format_price(Decimal("1500.5")) == "1 500,50"


def test_caption_matches_spec_example():
    caption = build_caption(
        "Atirgul — yangi nav", "Chiroyli, sifatli va yangi navdagi atirgul.", Decimal("50000")
    )
    assert caption == (
        "<b>Atirgul — yangi nav</b>\n\n"
        "Chiroyli, sifatli va yangi navdagi atirgul.\n\n"
        "<b>50 000 so'm</b>"
    )


def test_caption_has_no_labels_and_escapes_html():
    caption = build_caption("<i>Lola</i>", "a & b <script>", Decimal("1000"))
    assert "<i>" not in caption and "<script>" not in caption
    assert "&lt;i&gt;Lola&lt;/i&gt;" in caption
    assert "a &amp; b &lt;script&gt;" in caption
    assert "Tavsif:" not in caption and "Narxi:" not in caption


def test_bot_profile_texts_fit_telegram_limits():
    from app.bot import texts as t

    assert 0 < len(t.BOT_DESCRIPTION) <= 512
    assert 0 < len(t.BOT_SHORT_DESCRIPTION) <= 120


def test_format_dt_uses_tashkent_time():
    from datetime import UTC, datetime

    from app.utils.formatting import format_dt

    assert format_dt(datetime(2026, 12, 10, 19, 30, tzinfo=UTC)) == "11.12.2026 00:30"
    assert format_dt(datetime(2026, 12, 10, 19, 30)) == "11.12.2026 00:30"  # SQLite: tz yo'q
    assert format_dt(None) == ""
