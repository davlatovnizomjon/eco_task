from collections.abc import Iterable, Sequence
from datetime import datetime

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import joinedload

from app.database.models import Product, ProductStatus


class ProductRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add(self, product: Product) -> None:
        self.session.add(product)

    async def get(self, product_id: int) -> Product | None:
        return await self.session.get(Product, product_id)

    async def get_with_nursery(self, product_id: int) -> Product | None:
        result = await self.session.execute(
            select(Product)
            .options(joinedload(Product.nursery), joinedload(Product.channel))
            .where(Product.id == product_id)
        )
        return result.scalar_one_or_none()

    async def claim_for_publish(self, product_id: int) -> bool:
        """Atomar band qilish: faqat bitta jarayon QUEUED -> PUBLISHING o'tkaza oladi."""
        result = await self.session.execute(
            update(Product)
            .where(
                Product.id == product_id,
                Product.status == ProductStatus.QUEUED,
                Product.channel_message_id.is_(None),
            )
            .values(status=ProductStatus.PUBLISHING, publish_attempts=Product.publish_attempts + 1)
            .execution_options(synchronize_session=False)
        )
        return result.rowcount == 1

    async def get_by_idempotency_key(self, key: str) -> Product | None:
        result = await self.session.execute(select(Product).where(Product.idempotency_key == key))
        return result.scalar_one_or_none()

    async def list_by_nursery(self, nursery_id: int, offset: int, limit: int) -> Sequence[Product]:
        result = await self.session.execute(
            select(Product)
            .where(Product.nursery_id == nursery_id, Product.status != ProductStatus.ARCHIVED)
            .order_by(Product.id.desc())
            .offset(offset)
            .limit(limit)
        )
        return result.scalars().all()

    async def count_by_nursery(self, nursery_id: int) -> int:
        result = await self.session.execute(
            select(func.count(Product.id)).where(
                Product.nursery_id == nursery_id, Product.status != ProductStatus.ARCHIVED
            )
        )
        return int(result.scalar_one())

    def _filtered(self, stmt, statuses: Iterable[ProductStatus] | None, nursery_id: int | None):
        if statuses is not None:
            stmt = stmt.where(Product.status.in_(list(statuses)))
        if nursery_id is not None:
            stmt = stmt.where(Product.nursery_id == nursery_id)
        return stmt

    async def list_filtered(
        self,
        offset: int,
        limit: int,
        statuses: Iterable[ProductStatus] | None = None,
        nursery_id: int | None = None,
    ) -> Sequence[Product]:
        stmt = self._filtered(
            select(Product).options(joinedload(Product.nursery), joinedload(Product.channel)),
            statuses, nursery_id,
        ).order_by(Product.id.desc()).offset(offset).limit(limit)
        return (await self.session.execute(stmt)).scalars().all()

    async def count_filtered(
        self, statuses: Iterable[ProductStatus] | None = None, nursery_id: int | None = None
    ) -> int:
        stmt = self._filtered(select(func.count(Product.id)), statuses, nursery_id)
        return int((await self.session.execute(stmt)).scalar_one())

    async def list_due_for_publish(self, now: datetime, limit: int) -> Sequence[int]:
        result = await self.session.execute(
            select(Product.id)
            .where(
                Product.status == ProductStatus.QUEUED,
                Product.channel_message_id.is_(None),
                Product.next_attempt_at.is_not(None),
                Product.next_attempt_at <= now,
            )
            .order_by(Product.next_attempt_at)
            .limit(limit)
        )
        return result.scalars().all()

    async def count_by_status(self) -> dict[ProductStatus, int]:
        result = await self.session.execute(
            select(Product.status, func.count(Product.id)).group_by(Product.status)
        )
        return {ProductStatus(status): int(count) for status, count in result.all()}

    async def count_created_since(self, since: datetime) -> int:
        result = await self.session.execute(
            select(func.count(Product.id)).where(Product.created_at >= since)
        )
        return int(result.scalar_one())
