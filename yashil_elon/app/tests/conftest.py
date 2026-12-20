from dataclasses import dataclass, field
from decimal import Decimal
from typing import Any

import pytest
from aiogram.exceptions import TelegramNetworkError, TelegramRetryAfter
from aiogram.methods import SendPhoto
from sqlalchemy.ext.asyncio import create_async_engine

from app.config.settings import PublishMode, Settings
from app.database import models  # noqa: F401
from app.database.base import Base
from app.database.session import create_session_factory
from app.services.channel_service import ChannelService
from app.services.registration_service import NurseryProfile, RegistrationService


def make_settings(**overrides: Any) -> Settings:
    values: dict[str, Any] = dict(
        bot_token="123456:TEST",
        admin_ids="1000",
        database_url="sqlite+aiosqlite://",
        publish_mode=PublishMode.AUTO,
        publish_retry_base_delay=30,
        max_inline_retry_after=0,
    )
    values.update(overrides)
    return Settings(_env_file=None, **values)  # type: ignore[call-arg]


@pytest.fixture
def settings() -> Settings:
    return make_settings()


@pytest.fixture
async def session_factory(tmp_path):
    engine = create_async_engine(f"sqlite+aiosqlite:///{tmp_path / 'test.db'}")
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield create_session_factory(engine)
    await engine.dispose()


@pytest.fixture
async def session(session_factory):
    async with session_factory() as s:
        yield s


@dataclass
class SentMessage:
    message_id: int


@dataclass
class FakeBot:
    """Telegram Bot API o'rnida: chaqiruvlarni yozib boradi."""

    fail_times: int = 0
    fail_with: str = "network"  # network | retry_after
    retry_after: int = 1
    sent: list[dict] = field(default_factory=list)
    edited: list[dict] = field(default_factory=list)
    deleted: list[dict] = field(default_factory=list)
    messages: list[dict] = field(default_factory=list)
    _next_id: int = 100

    async def send_photo(self, chat_id, photo, caption=None, parse_mode=None, **kw):
        if self.fail_times > 0:
            self.fail_times -= 1
            if self.fail_with == "retry_after":
                raise TelegramRetryAfter(
                    method=SendPhoto(chat_id=chat_id, photo=photo),
                    message="Too Many Requests",
                    retry_after=self.retry_after,
                )
            raise TelegramNetworkError(method=SendPhoto(chat_id=chat_id, photo=photo), message="timeout")
        self._next_id += 1
        self.sent.append(dict(chat_id=chat_id, photo=photo, caption=caption, parse_mode=parse_mode))
        return SentMessage(message_id=self._next_id)

    async def edit_message_caption(self, **kw):
        self.edited.append(kw)

    async def edit_message_media(self, **kw):
        self.edited.append(kw)

    async def delete_message(self, **kw):
        self.deleted.append(kw)
        return True

    async def send_message(self, chat_id, text, **kw):
        self.messages.append(dict(chat_id=chat_id, text=text))


@pytest.fixture
def fake_bot() -> FakeBot:
    return FakeBot()


@pytest.fixture
def channel_service(fake_bot, session_factory, settings) -> ChannelService:
    return ChannelService(fake_bot, session_factory, settings)  # type: ignore[arg-type]


PRIVATE_PROFILE = NurseryProfile(
    name="Gulzor Pitomnik",
    phone="+998901234567",
    address="Toshkent sh., Chilonzor 5",
    latitude=41.285,
    longitude=69.204,
)


CHANNEL_CHAT_ID = -1001234567890


@pytest.fixture(autouse=True)
async def channel(session_factory):
    """Har bir testda bitta faol kanal (id=1) mavjud."""
    from app.services.channel_registry_service import ChannelRegistryService

    async with session_factory() as s:
        ch, _ = await ChannelRegistryService(s).upsert(CHANNEL_CHAT_ID, "Gullar kanali", "gullar")
    return ch


@pytest.fixture
async def nursery(session, settings):
    n, _ = await RegistrationService(session, settings).register_or_update(555, PRIVATE_PROFILE)
    return n


@pytest.fixture
async def other_nursery(session, settings):
    n, _ = await RegistrationService(session, settings).register_or_update(
        777, NurseryProfile(name="Boshqa", phone="+998911111111", address="Samarqand")
    )
    return n


DEFAULT_PRICE = Decimal("50000")
