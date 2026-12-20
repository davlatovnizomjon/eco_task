from enum import StrEnum

from sqlalchemy import Enum as SAEnum


class NurseryStatus(StrEnum):
    ACTIVE = "active"
    BLOCKED = "blocked"


class ProductStatus(StrEnum):
    DRAFT = "draft"
    PENDING = "pending"          # administrator tasdig'ini kutmoqda
    QUEUED = "queued"            # kanalga yuborish navbatida (yoki xatodan keyin qayta urinish)
    PUBLISHING = "publishing"    # hozir kanalga yuborilmoqda (ikki marta chiqmasligi uchun band qilingan)
    PUBLISHED = "published"
    REJECTED = "rejected"
    ARCHIVED = "archived"


def str_enum(enum_cls: type[StrEnum]) -> SAEnum:
    """Enum qiymatini oddiy VARCHAR sifatida saqlaydi (PostgreSQL native enum'siz)."""
    return SAEnum(
        enum_cls,
        native_enum=False,
        create_constraint=False,
        length=20,
        values_callable=lambda e: [m.value for m in e],
    )
