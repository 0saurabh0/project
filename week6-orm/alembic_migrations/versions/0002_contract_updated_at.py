"""Add an optional update timestamp to contracts."""

from alembic import op
import sqlalchemy as sa

revision = "0002_contract_updated_at"
down_revision = "0001_initial"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("contracts", sa.Column("updated_at", sa.DateTime(), nullable=True))


def downgrade() -> None:
    op.drop_column("contracts", "updated_at")
