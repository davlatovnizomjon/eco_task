from dataclasses import dataclass
from datetime import timedelta

from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.config.settings import Settings
from app.database.models import Nursery, NurseryStatus, ProductStatus
from app.database.repositories import AdminRepository, NurseryRepository, ProductRepository
from app.services.exceptions import InvalidStateError, NotFoundError
from app.services.product_service import utcnow


@dataclass(slots=True)
class Stats:
    nurseries_total: int
    nurseries_active: int
    nurseries_blocked: int
    products_by_status: dict[ProductStatus, int]
    products_today: int
    products_week: int


class AdminService:
    def __init__(self, session: AsyncSession, settings: Settings) -> None:
        self.session = session
        self.settings = settings
        self.admins = AdminRepository(session)
        self.nurseries = NurseryRepository(session)
        self.products = ProductRepository(session)

    async def is_admin(self, telegram_user_id: int) -> bool:
        if telegram_user_id in self.settings.admin_id_set:
            return True
        return await self.admins.exists(telegram_user_id)

    async def all_admin_ids(self) -> set[int]:
        ids = set(self.settings.admin_id_set)
        ids.update(a.telegram_user_id for a in await self.admins.list_all())
        return ids

    async def add_admin(self, telegram_user_id: int) -> None:
        if await self.is_admin(telegram_user_id):
            raise InvalidStateError("Bu foydalanuvchi allaqachon administrator.")
        self.admins.add(telegram_user_id)
        try:
            await self.session.commit()
        except IntegrityError:
            await self.session.rollback()
            raise InvalidStateError("Bu foydalanuvchi allaqachon administrator.") from None

    async def remove_admin(self, telegram_user_id: int) -> None:
        if telegram_user_id in self.settings.admin_id_set:
            raise InvalidStateError(".env (ADMIN_IDS) dagi administratorni bot orqali o'chirib bo'lmaydi.")
        if not await self.admins.remove(telegram_user_id):
            raise NotFoundError("Administrator topilmadi.")
        await self.session.commit()

    async def set_nursery_status(self, nursery_id: int, status: NurseryStatus) -> Nursery:
        nursery = await self.nurseries.get(nursery_id)
        if nursery is None:
            raise NotFoundError("Pitomnik topilmadi.")
        nursery.status = status
        await self.session.commit()
        return nursery

    async def stats(self) -> Stats:
        now = utcnow()
        start_of_day = now.replace(hour=0, minute=0, second=0, microsecond=0)
        return Stats(
            nurseries_total=await self.nurseries.count(),
            nurseries_active=await self.nurseries.count(NurseryStatus.ACTIVE),
            nurseries_blocked=await self.nurseries.count(NurseryStatus.BLOCKED),
            products_by_status=await self.products.count_by_status(),
            products_today=await self.products.count_created_since(start_of_day),
            products_week=await self.products.count_created_since(now - timedelta(days=7)),
        )
