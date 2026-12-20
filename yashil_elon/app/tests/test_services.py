from decimal import Decimal

import pytest

from app.config.settings import PublishMode
from app.database.models import NurseryStatus, ProductStatus
from app.services.admin_service import AdminService
from app.services.exceptions import InvalidStateError, NotFoundError, NurseryBlockedError
from app.services.product_service import ProductDraft, ProductService
from app.services.registration_service import NurseryProfile, RegistrationService
from app.services.settings_service import BotSettingsService
from app.utils.validators import ValidationError

DRAFT = ProductDraft(file_id="FILE1", title="Atirgul", description="Qizil atirgul", price=Decimal("50000"), quantity=10, channel_id=1)


async def test_new_nursery_registration(session, settings):
    service = RegistrationService(session, settings)
    nursery, created = await service.register_or_update(
        42, NurseryProfile(name=" Gulzor ", phone="90 123 45 67", address="Toshkent")
    )
    assert created
    assert nursery.name == "Gulzor"
    assert nursery.phone == "+998901234567"
    assert nursery.status == NurseryStatus.ACTIVE
    assert nursery.latitude is None

    again, created_again = await service.register_or_update(
        42, NurseryProfile(name="Yangi nom", phone="+998901234567", address="Toshkent")
    )
    assert not created_again and again.id == nursery.id and again.name == "Yangi nom"


async def test_registration_requires_fields(session, settings):
    service = RegistrationService(session, settings)
    with pytest.raises(ValidationError):
        await service.register_or_update(1, NurseryProfile(name="", phone="+998901234567", address="x"))
    with pytest.raises(ValidationError):
        await service.register_or_update(1, NurseryProfile(name="a", phone="xx", address="x"))
    with pytest.raises(ValidationError):
        await service.register_or_update(1, NurseryProfile(name="a", phone="+998901234567", address=" "))


async def test_create_product_auto_mode_is_queued(session, settings, nursery):
    product, created = await ProductService(session, settings).create(nursery, DRAFT, "k1")
    assert created
    assert product.status == ProductStatus.QUEUED
    assert product.price == Decimal("50000.00")
    assert product.currency == "UZS"
    assert product.channel_message_id is None


async def test_create_product_moderation_mode_is_pending(session, settings, nursery):
    await BotSettingsService(session, settings).set_publish_mode(PublishMode.MODERATION)
    product, _ = await ProductService(session, settings).create(nursery, DRAFT, "k1")
    assert product.status == ProductStatus.PENDING


async def test_create_is_idempotent(session, settings, nursery):
    service = ProductService(session, settings)
    first, created1 = await service.create(nursery, DRAFT, "same-key")
    second, created2 = await service.create(nursery, DRAFT, "same-key")
    assert created1 and not created2
    assert first.id == second.id


@pytest.mark.parametrize(
    "draft",
    [
        ProductDraft(file_id="", title="A", description="B", price=Decimal("1"), quantity=10, channel_id=1),
        ProductDraft(file_id="F", title=" ", description="B", price=Decimal("1"), quantity=10, channel_id=1),
        ProductDraft(file_id="F", title="A", description="", price=Decimal("1"), quantity=10, channel_id=1),
        ProductDraft(file_id="F", title="A", description="B", price=Decimal("0"), quantity=10, channel_id=1),
        ProductDraft(file_id="F", title="A", description="B", price=Decimal("-10"), quantity=10, channel_id=1),
    ],
)
async def test_create_rejects_invalid(session, settings, nursery, draft):
    with pytest.raises(ValidationError):
        await ProductService(session, settings).create(nursery, draft, "k")


async def test_blocked_nursery_cannot_create(session, settings, nursery):
    await AdminService(session, settings).set_nursery_status(nursery.id, NurseryStatus.BLOCKED)
    with pytest.raises(NurseryBlockedError):
        await ProductService(session, settings).create(nursery, DRAFT, "k")


async def test_nursery_cannot_touch_foreign_product(session, settings, nursery, other_nursery):
    service = ProductService(session, settings)
    product, _ = await service.create(nursery, DRAFT, "k")
    with pytest.raises(NotFoundError):
        await service.get_own(product.id, other_nursery)
    with pytest.raises(NotFoundError):
        await service.update_own(product.id, other_nursery, "title", "Buzildi")
    with pytest.raises(NotFoundError):
        await service.archive_own(product.id, other_nursery)
    await session.refresh(product)
    assert product.title == "Atirgul" and product.status == ProductStatus.QUEUED


async def test_owner_can_edit_and_archive(session, settings, nursery):
    service = ProductService(session, settings)
    product, _ = await service.create(nursery, DRAFT, "k")
    updated = await service.update_own(product.id, nursery, "price", "75 000")
    assert updated.price == Decimal("75000")
    with pytest.raises(ValidationError):
        await service.update_own(product.id, nursery, "price", "0")
    archived = await service.archive_own(product.id, nursery)
    assert archived.status == ProductStatus.ARCHIVED
    items, total = await service.list_own(nursery.id, 0, 10)
    assert total == 0 and items == []


async def test_moderation_approve_reject(session, settings, nursery):
    await BotSettingsService(session, settings).set_publish_mode(PublishMode.MODERATION)
    service = ProductService(session, settings)
    p1, _ = await service.create(nursery, DRAFT, "k1")
    p2, _ = await service.create(nursery, DRAFT, "k2")
    approved = await service.approve(p1.id)
    assert approved.status == ProductStatus.QUEUED and approved.next_attempt_at is not None
    rejected = await service.reject(p2.id)
    assert rejected.status == ProductStatus.REJECTED
    with pytest.raises(InvalidStateError):
        await service.reject(p2.id)


async def test_admin_rights(session, settings):
    service = AdminService(session, settings)
    assert await service.is_admin(1000)          # .env ADMIN_IDS
    assert not await service.is_admin(2000)
    await service.add_admin(2000)
    assert await service.is_admin(2000)
    with pytest.raises(InvalidStateError):
        await service.add_admin(2000)
    with pytest.raises(InvalidStateError):
        await service.remove_admin(1000)          # .env admini o'chirilmaydi
    await service.remove_admin(2000)
    assert not await service.is_admin(2000)


async def test_admin_filter_uses_role():
    from app.bot.filters import IsAdmin

    f = IsAdmin()
    assert await f(object(), is_admin=True) is True
    assert await f(object(), is_admin=False) is False
    assert await f(object()) is False
