"""Replace the payout foreign key index with the Week 5 composite index."""

from alembic import op

revision = "0003_payout_date_index"
down_revision = "0002_contract_updated_at"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Keep an index starting with contract_id available for the foreign key.
    op.create_index("idx_payouts_contract_date", "payouts", ["contract_id", "payout_date"])
    op.drop_index("fk_payouts_contract", table_name="payouts")


def downgrade() -> None:
    op.create_index("fk_payouts_contract", "payouts", ["contract_id"])
    op.drop_index("idx_payouts_contract_date", table_name="payouts")
