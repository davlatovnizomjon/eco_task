"""channels: bir nechta kanal va e'lon uchun kanal tanlash

Revision ID: 0002_channels
Revises: 0001_initial
Create Date: 2026-12-11
"""
import sqlalchemy as sa
from alembic import op

revision = "0002_channels"
down_revision = "0001_initial"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "channels",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("chat_id", sa.BigInteger(), nullable=False),
        sa.Column("title", sa.String(length=255), nullable=False),
        sa.Column("username", sa.String(length=64), nullable=True),
        sa.Column("is_active", sa.Boolean(), server_default=sa.true(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.PrimaryKeyConstraint("id", name="pk_channels"),
        sa.UniqueConstraint("chat_id", name="uq_channels_chat_id"),
    )
    with op.batch_alter_table("products") as batch:
        batch.add_column(sa.Column("channel_id", sa.Integer(), nullable=True))
        batch.create_foreign_key(
            "fk_products_channel_id_channels", "channels", ["channel_id"], ["id"], ondelete="RESTRICT"
        )
        batch.create_index("ix_products_channel_id", ["channel_id"])


def downgrade() -> None:
    with op.batch_alter_table("products") as batch:
        batch.drop_index("ix_products_channel_id")
        batch.drop_constraint("fk_products_channel_id_channels", type_="foreignkey")
        batch.drop_column("channel_id")
    op.drop_table("channels")
