from decimal import Decimal
from enum import StrEnum
from functools import lru_cache

from pydantic import SecretStr, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

# Telegram caption limiti (formatlash teglarisiz) - 1024 belgi.
TELEGRAM_CAPTION_LIMIT = 1024
# Nom/tavsif/narx orasidagi qatorlar va narx uchun zaxira.
CAPTION_RESERVED = 48


class PublishMode(StrEnum):
    AUTO = "auto"
    MODERATION = "moderation"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    bot_token: SecretStr
    # Ixtiyoriy: bo'lsa, ishga tushishda kanallar ro'yxatiga qo'shiladi.
    # Asosiy usul - admin «Sozlamalar → Kanallar» orqali kanal ulaydi.
    channel_id: str | None = None
    admin_ids: str = ""

    database_url: str
    db_pool_size: int = 10
    db_max_overflow: int = 20
    db_echo: bool = False

    redis_url: str | None = None

    publish_mode: PublishMode = PublishMode.AUTO
    allow_edit: bool = True
    allow_delete: bool = True

    nursery_name_max_length: int = 128
    address_max_length: int = 255
    title_max_length: int = 100
    description_max_length: int = 800
    price_max: Decimal = Decimal("1000000000000")

    publish_max_attempts: int = 5
    publish_retry_base_delay: int = 30
    max_inline_retry_after: int = 10
    worker_interval: int = 15

    log_level: str = "INFO"

    @model_validator(mode="after")
    def _check_limits(self) -> "Settings":
        if self.title_max_length + self.description_max_length > TELEGRAM_CAPTION_LIMIT - CAPTION_RESERVED:
            raise ValueError(
                "TITLE_MAX_LENGTH + DESCRIPTION_MAX_LENGTH Telegram caption limitidan "
                f"({TELEGRAM_CAPTION_LIMIT - CAPTION_RESERVED}) oshmasligi kerak"
            )
        if self.price_max <= 0:
            raise ValueError("PRICE_MAX musbat bo'lishi kerak")
        return self

    @property
    def admin_id_set(self) -> frozenset[int]:
        ids = set()
        for part in self.admin_ids.replace(";", ",").split(","):
            part = part.strip()
            if part:
                ids.add(int(part))
        return frozenset(ids)

    @property
    def channel_chat_id(self) -> int | str | None:
        value = (self.channel_id or "").strip()
        if not value:
            return None
        return int(value) if value.lstrip("-").isdigit() else value


@lru_cache
def get_settings() -> Settings:
    return Settings()  # type: ignore[call-arg]
