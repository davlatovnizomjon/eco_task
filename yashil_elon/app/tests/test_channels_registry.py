from decimal import Decimal

import pytest

from app.services.channel_registry_service import ChannelRegistryService
from app.services.exceptions import InvalidStateError
from app.services.product_service import ProductDraft, ProductService


async def test_upsert_and_toggle(session):
    service = ChannelRegistryService(session)
    ch, created = await service.upsert(-1005, "Yangi kanal", "yangi")
    assert created and ch.is_active and ch.display_name == "Yangi kanal (@yangi)"
    same, created2 = await service.upsert(-1005, "Nomi o'zgardi", None)
    assert not created2 and same.id == ch.id and same.title == "Nomi o'zgardi"

    await service.set_active(ch.id, False)
    assert ch.id not in [c.id for c in await service.list_active()]
    # Admin o'chirgan kanal .env sinxronizatsiyasida qayta yoqilmaydi.
    again, _ = await service.upsert(-1005, "X", None, activate=False)
    assert not again.is_active


async def test_deactivate_by_chat_id(session):
    service = ChannelRegistryService(session)
    ch, _ = await service.upsert(-1006, "K", None)
    await service.deactivate_by_chat_id(-1006)
    assert not (await service.get(ch.id)).is_active
    assert await service.deactivate_by_chat_id(-404) is None


@pytest.mark.parametrize("channel_id", [None, 999])
async def test_create_requires_existing_channel(session, settings, nursery, channel_id):
    draft = ProductDraft(file_id="F", title="A", description="B", price=Decimal("1"), quantity=10, channel_id=channel_id)
    with pytest.raises(InvalidStateError):
        await ProductService(session, settings).create(nursery, draft, "k")


async def test_create_rejects_inactive_channel(session, settings, nursery, channel):
    await ChannelRegistryService(session).set_active(channel.id, False)
    draft = ProductDraft(file_id="F", title="A", description="B", price=Decimal("1"), quantity=10, channel_id=channel.id)
    with pytest.raises(InvalidStateError):
        await ProductService(session, settings).create(nursery, draft, "k")
