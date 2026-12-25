import asyncio
from decimal import Decimal

from app.database.models import ProductStatus
from app.database.repositories import ProductRepository
from app.services.channel_service import PublishResult
from app.services.product_service import ProductDraft, ProductService
from app.workers.publish_worker import process_due

DRAFT = ProductDraft(
    file_id="PHOTO_FILE_ID",
    title="Atirgul — yangi nav",
    description="Chiroyli, sifatli va yangi navdagi atirgul.",
    price=Decimal("50000"), quantity=10,
    channel_id=1,
)


async def _create(session, settings, nursery, key="k"):
    product, _ = await ProductService(session, settings).create(nursery, DRAFT, key)
    return product


async def _reload(session_factory, product_id):
    async with session_factory() as s:
        return await ProductRepository(s).get(product_id)


async def test_post_format_and_order(session, settings, nursery, channel_service, fake_bot, session_factory):
    product = await _create(session, settings, nursery)
    assert await channel_service.publish(product.id) == PublishResult.PUBLISHED

    assert len(fake_bot.sent) == 1
    sent = fake_bot.sent[0]
    assert sent["photo"] == "PHOTO_FILE_ID"  # saqlangan file_id qayta ishlatiladi
    assert sent["chat_id"] == -1001234567890  # tanlangan kanal
    assert sent["parse_mode"] == "HTML"
    assert sent["caption"] == (
        "<b>Atirgul — yangi nav</b>\n\n"
        "Chiroyli, sifatli va yangi navdagi atirgul.\n\n"
        "<b>50 000 so'm</b>"
    )
    saved = await _reload(session_factory, product.id)
    assert saved.status == ProductStatus.PUBLISHED
    assert saved.channel_message_id == 101
    assert saved.published_at is not None


async def test_post_contains_no_private_data(session, settings, nursery, channel_service, fake_bot):
    product = await _create(session, settings, nursery)
    await channel_service.publish(product.id)
    caption = fake_bot.sent[0]["caption"]
    for private in ("Gulzor", "+998901234567", "998901234567", "Toshkent", "Chilonzor",
                    "41.285", "69.204", "555", "Tavsif:", "Narxi:"):
        assert private not in caption


async def test_failure_keeps_product_and_retries(
    session, settings, nursery, channel_service, fake_bot, session_factory
):
    fake_bot.fail_times = 1
    product = await _create(session, settings, nursery)
    assert await channel_service.publish(product.id) == PublishResult.FAILED

    saved = await _reload(session_factory, product.id)
    assert saved is not None
    assert saved.status == ProductStatus.QUEUED
    assert saved.channel_message_id is None
    assert saved.publish_attempts == 1
    assert "TelegramNetworkError" in saved.last_error
    assert saved.next_attempt_at is not None

    # Qayta urinish vaqti kelganda worker yuboradi.
    async with session_factory() as s:
        p = await ProductRepository(s).get(product.id)
        p.next_attempt_at = p.created_at
        await s.commit()
    assert await process_due(channel_service, session_factory) == 1
    saved = await _reload(session_factory, product.id)
    assert saved.status == ProductStatus.PUBLISHED
    assert len(fake_bot.sent) == 1


async def test_retry_after_is_respected(session, settings, nursery, channel_service, fake_bot, session_factory):
    fake_bot.fail_times = 1
    fake_bot.fail_with = "retry_after"
    fake_bot.retry_after = 120
    product = await _create(session, settings, nursery)
    assert await channel_service.publish(product.id) == PublishResult.FAILED
    saved = await _reload(session_factory, product.id)
    delay = (saved.next_attempt_at.replace(tzinfo=None) - saved.updated_at.replace(tzinfo=None)).total_seconds()
    assert 100 <= delay <= 140


async def test_short_retry_after_waits_inline(session, nursery, fake_bot, session_factory):
    from app.services.channel_service import ChannelService
    from app.tests.conftest import make_settings

    settings = make_settings(max_inline_retry_after=5)
    service = ChannelService(fake_bot, session_factory, settings)
    fake_bot.fail_times = 1
    fake_bot.fail_with = "retry_after"
    fake_bot.retry_after = 0
    product = await _create(session, settings, nursery)
    assert await service.publish(product.id) == PublishResult.PUBLISHED
    assert len(fake_bot.sent) == 1


async def test_max_attempts_stops_auto_retry(session, nursery, fake_bot, session_factory):
    from app.services.channel_service import ChannelService
    from app.tests.conftest import make_settings

    settings = make_settings(publish_max_attempts=1)
    service = ChannelService(fake_bot, session_factory, settings)
    fake_bot.fail_times = 1
    product = await _create(session, settings, nursery)
    await service.publish(product.id)
    saved = await _reload(session_factory, product.id)
    assert saved.status == ProductStatus.QUEUED and saved.next_attempt_at is None

    # Administrator qo'lda qayta yuboradi.
    async with session_factory() as s:
        await ProductService(s, settings).request_retry(product.id)
    assert await service.publish(product.id) == PublishResult.PUBLISHED


async def test_duplicate_publish_posts_once(session, settings, nursery, channel_service, fake_bot):
    product = await _create(session, settings, nursery)
    first = await channel_service.publish(product.id)
    second = await channel_service.publish(product.id)
    assert first == PublishResult.PUBLISHED
    assert second == PublishResult.ALREADY_PUBLISHED
    assert len(fake_bot.sent) == 1


async def test_concurrent_publish_posts_once(session, settings, nursery, channel_service, fake_bot):
    product = await _create(session, settings, nursery)
    results = await asyncio.gather(*(channel_service.publish(product.id) for _ in range(5)))
    assert results.count(PublishResult.PUBLISHED) == 1
    assert len(fake_bot.sent) == 1


async def test_duplicate_confirm_creates_one_post(session, settings, nursery, channel_service, fake_bot):
    service = ProductService(session, settings)
    p1, _ = await service.create(nursery, DRAFT, "create:555:draft1")
    p2, _ = await service.create(nursery, DRAFT, "create:555:draft1")
    await channel_service.publish(p1.id)
    await channel_service.publish(p2.id)
    assert p1.id == p2.id
    assert len(fake_bot.sent) == 1


async def test_pending_product_is_not_published(session, settings, nursery, channel_service, fake_bot):
    from app.config.settings import PublishMode
    from app.services.settings_service import BotSettingsService

    await BotSettingsService(session, settings).set_publish_mode(PublishMode.MODERATION)
    product = await _create(session, settings, nursery)
    assert await channel_service.publish(product.id) == PublishResult.SKIPPED
    assert fake_bot.sent == []


async def test_edit_and_delete_sync_channel(session, settings, nursery, channel_service, fake_bot, session_factory):
    product = await _create(session, settings, nursery)
    await channel_service.publish(product.id)
    async with session_factory() as s:
        service = ProductService(s, settings)
        updated = await service.update_own(product.id, nursery, "price", "60000")
        assert await channel_service.sync_post(updated, photo_changed=False)
        assert fake_bot.edited[-1]["caption"].endswith("<b>60 000 so'm</b>")
        assert fake_bot.edited[-1]["message_id"] == updated.channel_message_id

        updated = await service.update_own(product.id, nursery, "photo", "NEW_FILE")
        assert await channel_service.sync_post(updated, photo_changed=True)
        assert fake_bot.edited[-1]["media"].media == "NEW_FILE"

        archived = await service.archive_own(product.id, nursery)
        assert await channel_service.delete_post(archived)
        assert fake_bot.deleted[-1]["message_id"] == archived.channel_message_id


async def test_post_goes_to_selected_channel(session, settings, nursery, channel_service, fake_bot):
    from app.services.channel_registry_service import ChannelRegistryService

    second, _ = await ChannelRegistryService(session).upsert(-100999, "Samarqand gullari", None)
    draft = ProductDraft(
        file_id="F", title="Lola", description="Qizil lola", price=Decimal("1000"), quantity=10, channel_id=second.id
    )
    product, _ = await ProductService(session, settings).create(nursery, draft, "k-second")
    assert await channel_service.publish(product.id) == PublishResult.PUBLISHED
    assert fake_bot.sent[-1]["chat_id"] == -100999


async def test_edit_uses_product_channel(session, settings, nursery, channel_service, fake_bot):
    from app.services.channel_registry_service import ChannelRegistryService

    second, _ = await ChannelRegistryService(session).upsert(-100777, "Ikkinchi", None)
    draft = ProductDraft(file_id="F", title="Lola", description="T", price=Decimal("1000"), quantity=10, channel_id=second.id)
    product, _ = await ProductService(session, settings).create(nursery, draft, "k2")
    await channel_service.publish(product.id)
    await session.refresh(product)
    assert await channel_service.sync_post(product, photo_changed=False)
    assert fake_bot.edited[-1]["chat_id"] == -100777
