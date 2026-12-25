from collections.abc import Sequence

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.models import Nursery, NurseryStatus, Product, ProductStatus


class NurseryRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def get(self, nursery_id: int) -> Nursery | None:
        return await self.session.get(Nursery, nursery_id)

    async def get_by_telegram_id(self, telegram_user_id: int) -> Nursery | None:
        result = await self.session.execute(
            select(Nursery).where(Nursery.telegram_user_id == telegram_user_id)
        )
        return result.scalar_one_or_none()

    def add(self, nursery: Nursery) -> None:
        self.session.add(nursery)

    async def list_page(
        self, offset: int, limit: int, status: NurseryStatus | None = None
    ) -> Sequence[tuple[Nursery, int]]:
        """Pitomniklar va ularning (arxivlanmagan) e'lonlari soni."""
        product_count = (
            select(func.count(Product.id))
            .where(Product.nursery_id == Nursery.id, Product.status != ProductStatus.ARCHIVED)
            .correlate(Nursery)
            .scalar_subquery()
        )
        stmt = select(Nursery, product_count).order_by(Nursery.id.desc()).offset(offset).limit(limit)
        if status is not None:
            stmt = stmt.where(Nursery.status == status)
        result = await self.session.execute(stmt)
        return [(row[0], int(row[1])) for row in result.all()]

    async def count(self, status: NurseryStatus | None = None) -> int:
        stmt = select(func.count(Nursery.id))
        if status is not None:
            stmt = stmt.where(Nursery.status == status)
        return int((await self.session.execute(stmt)).scalar_one())
