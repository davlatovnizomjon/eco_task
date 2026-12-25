from collections.abc import Sequence

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.models import Admin, BotSetting


class AdminRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def exists(self, telegram_user_id: int) -> bool:
        result = await self.session.execute(
            select(Admin.id).where(Admin.telegram_user_id == telegram_user_id)
        )
        return result.scalar_one_or_none() is not None

    async def list_all(self) -> Sequence[Admin]:
        return (await self.session.execute(select(Admin).order_by(Admin.id))).scalars().all()

    def add(self, telegram_user_id: int) -> Admin:
        admin = Admin(telegram_user_id=telegram_user_id)
        self.session.add(admin)
        return admin

    async def remove(self, telegram_user_id: int) -> bool:
        result = await self.session.execute(
            delete(Admin).where(Admin.telegram_user_id == telegram_user_id)
        )
        return (result.rowcount or 0) > 0


class SettingsRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def get(self, key: str) -> str | None:
        setting = await self.session.get(BotSetting, key)
        return setting.value if setting else None

    async def set(self, key: str, value: str) -> None:
        setting = await self.session.get(BotSetting, key)
        if setting is None:
            self.session.add(BotSetting(key=key, value=value))
        else:
            setting.value = value
