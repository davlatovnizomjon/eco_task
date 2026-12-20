from sqlalchemy.ext.asyncio import AsyncSession

from app.config.settings import PublishMode, Settings
from app.database.repositories import SettingsRepository

PUBLISH_MODE_KEY = "publish_mode"


class BotSettingsService:
    """Administrator ish vaqtida o'zgartiradigan sozlamalar (.env qiymati standart hisoblanadi)."""

    def __init__(self, session: AsyncSession, settings: Settings) -> None:
        self.session = session
        self.settings = settings
        self.repo = SettingsRepository(session)

    async def get_publish_mode(self) -> PublishMode:
        value = await self.repo.get(PUBLISH_MODE_KEY)
        try:
            return PublishMode(value) if value else self.settings.publish_mode
        except ValueError:
            return self.settings.publish_mode

    async def set_publish_mode(self, mode: PublishMode) -> None:
        await self.repo.set(PUBLISH_MODE_KEY, mode.value)
        await self.session.commit()

    async def toggle_publish_mode(self) -> PublishMode:
        current = await self.get_publish_mode()
        new = PublishMode.MODERATION if current == PublishMode.AUTO else PublishMode.AUTO
        await self.set_publish_mode(new)
        return new
