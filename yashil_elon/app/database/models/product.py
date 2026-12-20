from datetime import datetime
from decimal import Decimal

from sqlalchemy import BigInteger, DateTime, ForeignKey, Index, Integer, Numeric, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database.base import Base, TimestampMixin
from app.database.models.channel import Channel
from app.database.models.enums import ProductStatus, str_enum
from app.database.models.nursery import Nursery


class Product(TimestampMixin, Base):
    __tablename__ = "products"
    __table_args__ = (
        Index("ix_products_status_next_attempt_at", "status", "next_attempt_at"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    nursery_id: Mapped[int] = mapped_column(
        ForeignKey("nurseries.id", ondelete="CASCADE"), nullable=False, index=True
    )
    # Pitomnik tanlagan kanal (kanallar o'chirilmaydi, faqat nofaol qilinadi).
    channel_id: Mapped[int | None] = mapped_column(
        ForeignKey("channels.id", ondelete="RESTRICT"), nullable=True, index=True
    )
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    price: Mapped[Decimal] = mapped_column(Numeric(16, 2), nullable=False)
    currency: Mapped[str] = mapped_column(String(3), nullable=False, default="UZS", server_default="UZS")
    # Plants left in stock; NULL for listings created before quantities were introduced.
    quantity: Mapped[int | None] = mapped_column(Integer, nullable=True)
    telegram_file_id: Mapped[str] = mapped_column(String(255), nullable=False)
    channel_message_id: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    status: Mapped[ProductStatus] = mapped_column(
        str_enum(ProductStatus), nullable=False, default=ProductStatus.DRAFT,
        server_default=ProductStatus.DRAFT.value,
    )
    # Takroriy update/callback bir xil e'lonni ikki marta yaratmasligi uchun.
    idempotency_key: Mapped[str | None] = mapped_column(String(128), unique=True, nullable=True)
    # Kanalga yuborishni qayta urinish ma'lumotlari.
    publish_attempts: Mapped[int] = mapped_column(Integer, nullable=False, default=0, server_default="0")
    next_attempt_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    last_error: Mapped[str | None] = mapped_column(Text, nullable=True)
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    nursery: Mapped[Nursery] = relationship(lazy="raise")
    channel: Mapped[Channel | None] = relationship(lazy="raise")
