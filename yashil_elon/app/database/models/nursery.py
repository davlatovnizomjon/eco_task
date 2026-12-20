from decimal import Decimal

from sqlalchemy import BigInteger, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base, TimestampMixin
from app.database.models.enums import NurseryStatus, str_enum


class Nursery(TimestampMixin, Base):
    __tablename__ = "nurseries"

    id: Mapped[int] = mapped_column(primary_key=True)
    telegram_user_id: Mapped[int] = mapped_column(BigInteger, unique=True, nullable=False)
    name: Mapped[str] = mapped_column(String(128), nullable=False)
    phone: Mapped[str] = mapped_column(String(20), nullable=False)
    address: Mapped[str] = mapped_column(String(255), nullable=False)
    latitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6), nullable=True)
    longitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6), nullable=True)
    status: Mapped[NurseryStatus] = mapped_column(
        str_enum(NurseryStatus), nullable=False, default=NurseryStatus.ACTIVE,
        server_default=NurseryStatus.ACTIVE.value,
    )

    @property
    def is_blocked(self) -> bool:
        return self.status == NurseryStatus.BLOCKED
