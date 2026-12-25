from collections.abc import Sequence

from sqlalchemy import delete, func, or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.models import Channel, Product, ProductStatus, Sale


class SaleRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add(self, sale: Sale) -> None:
        self.session.add(sale)

    async def find_product_by_post(self, chat_id: int, message_id: int) -> Product | None:
        result = await self.session.execute(
            select(Product)
            .join(Channel, Product.channel_id == Channel.id)
            .where(Channel.chat_id == chat_id, Product.channel_message_id == message_id)
        )
        return result.scalars().first()

    async def take_stock(self, product_id: int, quantity: int) -> bool:
        """Atomic, so two administrators cannot sell the same plants. Unknown stock (NULL) stays NULL."""
        result = await self.session.execute(
            update(Product)
            .where(
                Product.id == product_id,
                Product.status == ProductStatus.PUBLISHED,
                or_(Product.quantity.is_(None), Product.quantity >= quantity),
            )
            .values(quantity=Product.quantity - quantity)
            .execution_options(synchronize_session=False)
        )
        return result.rowcount == 1

    async def return_stock(self, product_id: int, quantity: int) -> None:
        await self.session.execute(
            update(Product)
            .where(Product.id == product_id)
            .values(quantity=Product.quantity + quantity)
            .execution_options(synchronize_session=False)
        )

    async def get(self, sale_id: int) -> Sale | None:
        return await self.session.get(Sale, sale_id)

    async def delete(self, sale_id: int) -> bool:
        result = await self.session.execute(
            delete(Sale).where(Sale.id == sale_id).execution_options(synchronize_session=False)
        )
        return result.rowcount == 1

    async def total_sold(self) -> int:
        return int((await self.session.execute(select(func.coalesce(func.sum(Sale.quantity), 0)))).scalar_one())

    async def stock_page(self, offset: int, limit: int) -> tuple[Sequence[tuple[Product, int]], int]:
        """Listings that are in a channel or were ever sold, newest first, with the sold amount."""
        sold = (
            select(Sale.product_id, func.sum(Sale.quantity).label("sold")).group_by(Sale.product_id).subquery()
        )
        condition = or_(Product.status == ProductStatus.PUBLISHED, sold.c.sold.is_not(None))
        rows = await self.session.execute(
            select(Product, func.coalesce(sold.c.sold, 0))
            .outerjoin(sold, sold.c.product_id == Product.id)
            .where(condition)
            .order_by(Product.id.desc())
            .offset(offset)
            .limit(limit)
        )
        total = await self.session.execute(
            select(func.count(Product.id)).outerjoin(sold, sold.c.product_id == Product.id).where(condition)
        )
        return [(row[0], int(row[1])) for row in rows.all()], int(total.scalar_one())
