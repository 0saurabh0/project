"""Add an active flag to companies."""

from alembic import op
import sqlalchemy as sa

revision = "0004_company_is_active"
down_revision = "0003_payout_date_index"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "companies",
        sa.Column("is_active", sa.Boolean(), server_default=sa.text("1"), nullable=False),
    )


def downgrade() -> None:
    op.drop_column("companies", "is_active")
