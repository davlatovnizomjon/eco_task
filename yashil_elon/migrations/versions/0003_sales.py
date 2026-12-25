"""sales: remaining quantity of a product and the sales journal

Revision ID: 0003_sales
Revises: 0002_channels
Create Date: 2026-12-20
"""
import sqlalchemy as sa
from alembic import op

revision = "0003_sales"
down_revision = "0002_channels"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Nullable: the quantity of listings created before this migration is unknown.
    op.add_column("products", sa.Column("quantity", sa.Integer(), nullable=True))
    op.create_table(
        "sales",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("product_id", sa.Integer(), nullable=False),
        sa.Column("quantity", sa.Integer(), nullable=False),
        sa.Column("admin_telegram_id", sa.BigInteger(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.ForeignKeyConstraint(
            ["product_id"], ["products.id"], name="fk_sales_product_id_products", ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("id", name="pk_sales"),
    )
    op.create_index("ix_sales_product_id", "sales", ["product_id"])


def downgrade() -> None:
    op.drop_index("ix_sales_product_id", table_name="sales")
    op.drop_table("sales")
    op.drop_column("products", "quantity")
