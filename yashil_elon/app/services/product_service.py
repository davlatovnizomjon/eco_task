from dataclasses import dataclass
from datetime import UTC, datetime
from decimal import Decimal

from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.config.settings import TELEGRAM_CAPTION_LIMIT, PublishMode, Settings
from app.database.models import Nursery, Product, ProductStatus
from app.database.repositories import ProductRepository
from app.services.channel_registry_service import ChannelRegistryService
from app.services.exceptions import InvalidStateError, NotFoundError, NurseryBlockedError
from app.services.settings_service import BotSettingsService
from app.utils.formatting import caption_plain_length
from app.utils.validators import ValidationError, clean_text, parse_price, parse_quantity

EDITABLE_FIELDS = ("title", "description", "price", "quantity", "photo")


def utcnow() -> datetime:
    return datetime.now(UTC)


@dataclass(slots=True)
class ProductDraft:
    file_id: str
    title: str
    description: str
    price: Decimal
    quantity: int
    channel_id: int | None = None


class ProductService:
    def __init__(self, session: AsyncSession, settings: Settings) -> None:
        self.session = session
        self.settings = settings
        self.repo = ProductRepository(session)

    # ---------- validatsiya ----------
    def validate_title(self, value: str | None) -> str:
        return clean_text(value, "Gul nomi", self.settings.title_max_length)

    def validate_description(self, value: str | None) -> str:
        return clean_text(value, "Tavsif", self.settings.description_max_length, multiline=True)

    def validate_price(self, value: str | None) -> Decimal:
        return parse_price(value, self.settings.price_max)

    @staticmethod
    def validate_quantity(value: str | None) -> int:
        return parse_quantity(value)

    @staticmethod
    def validate_file_id(value: str | None) -> str:
        if not value:
            raise ValidationError("Gul rasmi majburiy.")
        return value

    @staticmethod
    def _check_caption(title: str, description: str, price: Decimal) -> None:
        if caption_plain_length(title, description, price) > TELEGRAM_CAPTION_LIMIT:
            raise ValidationError("Matn juda uzun: Telegram post limiti 1024 belgi.")

    def validate_draft(self, draft: ProductDraft) -> ProductDraft:
        title = self.validate_title(draft.title)
        description = self.validate_description(draft.description)
        price = parse_price(str(draft.price), self.settings.price_max)
        quantity = parse_quantity(str(draft.quantity))
        file_id = self.validate_file_id(draft.file_id)
        self._check_caption(title, description, price)
        return ProductDraft(
            file_id=file_id, title=title, description=description, price=price,
            quantity=quantity,
            channel_id=draft.channel_id,
        )

    # ---------- pitomnik amallari ----------
    async def create(
        self, nursery: Nursery, draft: ProductDraft, idempotency_key: str
    ) -> tuple[Product, bool]:
        """E'lonni saqlaydi. Qaytaradi: (e'lon, yangi_yaratildimi).

        Bir xil idempotency_key bilan qayta chaqirilsa, mavjud e'lon qaytariladi.
        """
        existing = await self.repo.get_by_idempotency_key(idempotency_key)
        if existing is not None:
            return existing, False
        if nursery.is_blocked:
            raise NurseryBlockedError()

        clean = self.validate_draft(draft)
        channel = await ChannelRegistryService(self.session).get_active(clean.channel_id)
        mode = await BotSettingsService(self.session, self.settings).get_publish_mode()
        now = utcnow()
        product = Product(
            nursery_id=nursery.id,
            channel_id=channel.id,
            title=clean.title,
            description=clean.description,
            price=clean.price,
            quantity=clean.quantity,
            currency="UZS",
            telegram_file_id=clean.file_id,
            idempotency_key=idempotency_key,
            status=ProductStatus.QUEUED if mode == PublishMode.AUTO else ProductStatus.PENDING,
            next_attempt_at=now if mode == PublishMode.AUTO else None,
            publish_attempts=0,
        )
        self.repo.add(product)
        try:
            await self.session.commit()
        except IntegrityError:
            await self.session.rollback()
            existing = await self.repo.get_by_idempotency_key(idempotency_key)
            if existing is None:
                raise
            return existing, False
        return product, True

    async def list_own(self, nursery_id: int, page: int, per_page: int) -> tuple[list[Product], int]:
        total = await self.repo.count_by_nursery(nursery_id)
        items = await self.repo.list_by_nursery(nursery_id, page * per_page, per_page)
        return list(items), total

    async def get_own(self, product_id: int, nursery: Nursery | None) -> Product:
        """Faqat o'z e'lonini qaytaradi; begona e'lon "topilmadi" deb ko'rsatiladi."""
        product = await self.repo.get(product_id)
        if (
            product is None
            or nursery is None
            or product.nursery_id != nursery.id
            or product.status == ProductStatus.ARCHIVED
        ):
            raise NotFoundError()
        return product

    async def update_own(
        self, product_id: int, nursery: Nursery | None, field: str, value: str
    ) -> Product:
        if not self.settings.allow_edit:
            raise InvalidStateError("E'lonni tahrirlash o'chirilgan.")
        product = await self.get_own(product_id, nursery)
        if nursery is not None and nursery.is_blocked:
            raise NurseryBlockedError()
        if product.status == ProductStatus.PUBLISHING:
            raise InvalidStateError("E'lon hozir kanalga yuborilmoqda. Birozdan so'ng urinib ko'ring.")

        title, description, price = product.title, product.description, product.price
        if field == "title":
            title = self.validate_title(value)
        elif field == "description":
            description = self.validate_description(value)
        elif field == "price":
            price = self.validate_price(value)
        elif field == "quantity":
            # 0 is allowed: the owner may have sold the rest elsewhere.
            product.quantity = parse_quantity(value, minimum=0)
        elif field == "photo":
            product.telegram_file_id = self.validate_file_id(value)
        else:
            raise InvalidStateError("Noma'lum maydon.")
        self._check_caption(title, description, price)
        product.title, product.description, product.price = title, description, price
        await self.session.commit()
        return product

    async def archive_own(self, product_id: int, nursery: Nursery | None) -> Product:
        if not self.settings.allow_delete:
            raise InvalidStateError("E'lonni o'chirish o'chirilgan.")
        product = await self.get_own(product_id, nursery)
        if product.status == ProductStatus.PUBLISHING:
            raise InvalidStateError("E'lon hozir kanalga yuborilmoqda. Birozdan so'ng urinib ko'ring.")
        product.status = ProductStatus.ARCHIVED
        product.next_attempt_at = None
        await self.session.commit()
        return product

    # ---------- administrator amallari ----------
    async def _get_any(self, product_id: int) -> Product:
        product = await self.repo.get_with_nursery(product_id)
        if product is None:
            raise NotFoundError()
        return product

    async def approve(self, product_id: int) -> Product:
        product = await self._get_any(product_id)
        if product.status not in (ProductStatus.PENDING, ProductStatus.REJECTED):
            raise InvalidStateError("Bu e'lon moderatsiya holatida emas.")
        product.status = ProductStatus.QUEUED
        product.publish_attempts = 0
        product.next_attempt_at = utcnow()
        product.last_error = None
        await self.session.commit()
        return product

    async def reject(self, product_id: int) -> Product:
        product = await self._get_any(product_id)
        if product.status != ProductStatus.PENDING:
            raise InvalidStateError("Faqat moderatsiyadagi e'lonni rad etish mumkin.")
        product.status = ProductStatus.REJECTED
        await self.session.commit()
        return product

    async def request_retry(self, product_id: int) -> Product:
        """Kanalga yuborilmay qolgan e'lonni qayta navbatga qo'yadi."""
        product = await self._get_any(product_id)
        if product.channel_message_id is not None:
            raise InvalidStateError("E'lon allaqachon kanalga chiqarilgan.")
        if product.status not in (ProductStatus.QUEUED, ProductStatus.PUBLISHING):
            raise InvalidStateError("Bu e'lonni qayta yuborib bo'lmaydi.")
        product.status = ProductStatus.QUEUED
        product.publish_attempts = 0
        product.next_attempt_at = utcnow()
        await self.session.commit()
        return product

    async def admin_archive(self, product_id: int) -> Product:
        product = await self._get_any(product_id)
        if product.status == ProductStatus.ARCHIVED:
            raise InvalidStateError("E'lon allaqachon arxivlangan.")
        product.status = ProductStatus.ARCHIVED
        product.next_attempt_at = None
        await self.session.commit()
        return product
