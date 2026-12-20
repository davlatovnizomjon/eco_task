from decimal import Decimal

import pytest

from app.bot import texts as t
from app.bot.keyboards import admin_menu, sale_done_kb
from app.database.models import ProductStatus
from app.services.exceptions import InvalidStateError, NotFoundError
from app.services.product_service import ProductDraft, ProductService
from app.services.sale_service import SaleService
from app.tests.conftest import CHANNEL_CHAT_ID
from app.utils.validators import ValidationError, parse_quantity

ADMIN_ID = 1000


@pytest.fixture
async def published(session, settings, nursery, channel_service):
    draft = ProductDraft(
        file_id="F", title="Atirgul", description="Qizil", price=Decimal("50000"), quantity=10, channel_id=1
    )
    product, _ = await ProductService(session, settings).create(nursery, draft, "sale")
    await channel_service.publish(product.id)
    await session.refresh(product)
    return product


async def test_forwarded_post_finds_the_product(session, published):
    service = SaleService(session)
    found = await service.find_by_post(CHANNEL_CHAT_ID, published.channel_message_id)
    assert found.id == published.id
    with pytest.raises(NotFoundError):
        await service.find_by_post(CHANNEL_CHAT_ID, published.channel_message_id + 1)
    with pytest.raises(NotFoundError):
        await service.find_by_post(-100999, published.channel_message_id)


async def test_sale_is_taken_off_the_stock(session, published):
    service = SaleService(session)
    _, product = await service.sell(published.id, 4, ADMIN_ID)
    assert product.quantity == 6
    _, product = await service.sell(published.id, 6, ADMIN_ID)
    assert product.quantity == 0
    rows, total = await service.stock_page(0, 10)
    assert total == 1 and [(p.id, sold) for p, sold in rows] == [(published.id, 10)]
    assert await service.total_sold() == 10


async def test_cannot_sell_more_than_left(session, published):
    service = SaleService(session)
    with pytest.raises(InvalidStateError):
        await service.sell(published.id, 11, ADMIN_ID)
    await session.refresh(published)
    assert published.quantity == 10 and await service.total_sold() == 0


async def test_undo_returns_the_stock_once(session, published):
    service = SaleService(session)
    sale, _ = await service.sell(published.id, 3, ADMIN_ID)
    returned, product = await service.undo(sale.id)
    assert returned == 3 and product.quantity == 10
    with pytest.raises(NotFoundError):
        await service.undo(sale.id)
    await session.refresh(published)
    assert published.quantity == 10


async def test_unknown_stock_can_be_sold(session, published):
    published.quantity = None  # a listing created before quantities existed
    await session.commit()
    _, product = await SaleService(session).sell(published.id, 2, ADMIN_ID)
    assert product.quantity is None


async def test_archived_listing_cannot_be_sold(session, settings, published):
    await ProductService(session, settings).admin_archive(published.id)
    service = SaleService(session)
    with pytest.raises(InvalidStateError):
        await service.find_by_post(CHANNEL_CHAT_ID, published.channel_message_id)
    with pytest.raises(InvalidStateError):
        await service.sell(published.id, 1, ADMIN_ID)
    assert published.status == ProductStatus.ARCHIVED


async def test_owner_corrects_the_quantity(session, settings, nursery, published):
    service = ProductService(session, settings)
    assert (await service.update_own(published.id, nursery, "quantity", "25 ta")).quantity == 25
    assert (await service.update_own(published.id, nursery, "quantity", "0")).quantity == 0


async def test_quantity_is_not_shown_in_the_channel(published, fake_bot):
    assert fake_bot.sent[0]["caption"] == "<b>Atirgul</b>\n\nQizil\n\n<b>50 000 so'm</b>"


@pytest.mark.parametrize(("raw", "value"), [("10", 10), (" 10 ta", 10), ("5 dona", 5), ("1 000", 1000)])
def test_parse_quantity(raw, value):
    assert parse_quantity(raw) == value


@pytest.mark.parametrize("raw", [None, "", "0", "-5", "1.5", "o'nta", "1000001"])
def test_parse_quantity_rejects(raw):
    with pytest.raises(ValidationError):
        parse_quantity(raw)


async def test_remove_button_only_when_sold_out(session, published):
    service = SaleService(session)
    sale, product = await service.sell(published.id, 9, ADMIN_ID)
    assert len(sale_done_kb(sale.id, product).inline_keyboard) == 1
    sale, product = await service.sell(published.id, 1, ADMIN_ID)
    assert len(sale_done_kb(sale.id, product).inline_keyboard) == 2


def test_sales_section_is_in_the_admin_menu():
    assert t.BTN_ADMIN_SALES in [b.text for row in admin_menu().keyboard for b in row]
