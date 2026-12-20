from collections.abc import Sequence

from sqlalchemy.ext.asyncio import AsyncSession

from app.database.models import Product, ProductStatus, Sale
from app.database.repositories import ProductRepository, SaleRepository
from app.services.exceptions import InvalidStateError, NotFoundError


class SaleService:
    """Sales recorded by administrators from a forwarded channel post."""

    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.repo = SaleRepository(session)
        self.products = ProductRepository(session)

    @staticmethod
    def _check_published(product: Product) -> None:
        if product.status != ProductStatus.PUBLISHED:
            raise InvalidStateError(f"E'lon #{product.id} kanaldan olib tashlangan, sotuvni yozib bo'lmaydi.")

    async def find_by_post(self, chat_id: int, message_id: int) -> Product:
        product = await self.repo.find_product_by_post(chat_id, message_id)
        if product is None:
            raise NotFoundError("Bu post bo'yicha ko'chat topilmadi. Bot chiqargan kanal postini yuboring.")
        self._check_published(product)
        return product

    async def sell(self, product_id: int, quantity: int, admin_telegram_id: int) -> tuple[Sale, Product]:
        product = await self.products.get(product_id)
        if product is None:
            raise NotFoundError()
        if quantity <= 0:
            raise InvalidStateError("Soni noldan katta bo'lishi kerak.")
        taken = await self.repo.take_stock(product_id, quantity)
        await self.session.refresh(product)
        if not taken:
            self._check_published(product)
            raise InvalidStateError(f"Buncha ko'chat yo'q: {product.quantity} ta qolgan.")
        sale = Sale(product_id=product_id, quantity=quantity, admin_telegram_id=admin_telegram_id)
        self.repo.add(sale)
        await self.session.commit()
        return sale, product

    async def undo(self, sale_id: int) -> tuple[int, Product]:
        """Deletes a mistaken sale and puts the plants back. Returns (returned amount, product)."""
        sale = await self.repo.get(sale_id)
        # The DELETE decides the winner when the button is pressed twice.
        if sale is None or not await self.repo.delete(sale_id):
            raise NotFoundError("Bu sotuv allaqachon bekor qilingan.")
        await self.repo.return_stock(sale.product_id, sale.quantity)
        product = await self.products.get(sale.product_id)
        if product is None:
            raise NotFoundError()
        await self.session.refresh(product)
        await self.session.commit()
        return sale.quantity, product

    async def stock_page(self, page: int, per_page: int) -> tuple[Sequence[tuple[Product, int]], int]:
        return await self.repo.stock_page(page * per_page, per_page)

    async def total_sold(self) -> int:
        return await self.repo.total_sold()
