from collections.abc import Sequence

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.models import Channel, Product, ProductStatus


class ChannelRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def get(self, channel_id: int) -> Channel | None:
        return await self.session.get(Channel, channel_id)

    async def get_by_chat_id(self, chat_id: int) -> Channel | None:
        result = await self.session.execute(select(Channel).where(Channel.chat_id == chat_id))
        return result.scalar_one_or_none()

    def add(self, channel: Channel) -> None:
        self.session.add(channel)

    async def list_all(self, active_only: bool = False) -> Sequence[Channel]:
        stmt = select(Channel).order_by(Channel.title, Channel.id)
        if active_only:
            stmt = stmt.where(Channel.is_active.is_(True))
        return (await self.session.execute(stmt)).scalars().all()

    async def published_counts(self) -> dict[int, int]:
        result = await self.session.execute(
            select(Product.channel_id, func.count(Product.id))
            .where(Product.status == ProductStatus.PUBLISHED, Product.channel_id.is_not(None))
            .group_by(Product.channel_id)
        )
        return {int(cid): int(n) for cid, n in result.all()}
