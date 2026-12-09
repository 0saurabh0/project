"""Create the original five ClimbRisk tables."""

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import mysql

revision = "0001_initial"
down_revision = None
branch_labels = None
depends_on = None

table_options = {
    "mysql_engine": "InnoDB",
    "mysql_charset": "utf8mb4",
    "mysql_collate": "utf8mb4_0900_ai_ci",
}


def upgrade() -> None:
    op.create_table(
        "companies",
        sa.Column("company_id", mysql.INTEGER(unsigned=True), primary_key=True),
        sa.Column("company_name", sa.String(120), nullable=False),
        sa.Column("industry", sa.String(80), nullable=False),
        sa.Column("headquarters_city", sa.String(100), nullable=False),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            server_default=sa.text("CURRENT_TIMESTAMP"),
            nullable=False,
        ),
        sa.UniqueConstraint("company_name", name="uq_companies_company_name"),
        **table_options,
    )
    op.create_table(
        "portfolios",
        sa.Column("portfolio_id", mysql.INTEGER(unsigned=True), primary_key=True),
        sa.Column("company_id", mysql.INTEGER(unsigned=True), nullable=False),
        sa.Column("portfolio_name", sa.String(120), nullable=False),
        sa.Column("risk_strategy", sa.String(80), server_default="Balanced", nullable=False),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            server_default=sa.text("CURRENT_TIMESTAMP"),
            nullable=False,
        ),
        sa.UniqueConstraint(
            "company_id", "portfolio_name", name="uq_portfolios_company_name"
        ),
        sa.ForeignKeyConstraint(
            ["company_id"],
            ["companies.company_id"],
            name="fk_portfolios_company",
            onupdate="CASCADE",
            ondelete="RESTRICT",
        ),
        **table_options,
    )
    op.create_table(
        "assets",
        sa.Column("asset_id", mysql.INTEGER(unsigned=True), primary_key=True),
        sa.Column("portfolio_id", mysql.INTEGER(unsigned=True), nullable=False),
        sa.Column("asset_name", sa.String(140), nullable=False),
        sa.Column("asset_type", sa.String(80), nullable=False),
        sa.Column("city", sa.String(100), nullable=False),
        sa.Column("asset_value", sa.Numeric(15, 2), nullable=False),
        sa.Column("acquired_on", sa.Date(), nullable=False),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            server_default=sa.text("CURRENT_TIMESTAMP"),
            nullable=False,
        ),
        sa.UniqueConstraint(
            "portfolio_id", "asset_name", name="uq_assets_portfolio_name"
        ),
        sa.CheckConstraint("asset_value >= 0", name="chk_assets_nonnegative_value"),
        sa.ForeignKeyConstraint(
            ["portfolio_id"],
            ["portfolios.portfolio_id"],
            name="fk_assets_portfolio",
            onupdate="CASCADE",
            ondelete="RESTRICT",
        ),
        **table_options,
    )
    op.create_table(
        "contracts",
        sa.Column("contract_id", mysql.INTEGER(unsigned=True), primary_key=True),
        sa.Column("asset_id", mysql.INTEGER(unsigned=True), nullable=False),
        sa.Column("contract_code", sa.String(40), nullable=False),
        sa.Column("start_date", sa.Date(), nullable=False),
        sa.Column("end_date", sa.Date(), nullable=False),
        sa.Column("premium", sa.Numeric(15, 2), nullable=False),
        sa.Column("status", sa.String(20), server_default="Active", nullable=False),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            server_default=sa.text("CURRENT_TIMESTAMP"),
            nullable=False,
        ),
        sa.UniqueConstraint("contract_code", name="uq_contracts_contract_code"),
        sa.CheckConstraint("end_date > start_date", name="chk_contracts_date_range"),
        sa.CheckConstraint("premium >= 0", name="chk_contracts_nonnegative_premium"),
        sa.CheckConstraint(
            "status IN ('Active', 'Pending', 'Expired', 'Settled')",
            name="chk_contracts_status",
        ),
        sa.ForeignKeyConstraint(
            ["asset_id"],
            ["assets.asset_id"],
            name="fk_contracts_asset",
            onupdate="CASCADE",
            ondelete="RESTRICT",
        ),
        **table_options,
    )
    op.create_table(
        "payouts",
        sa.Column("payout_id", mysql.INTEGER(unsigned=True), primary_key=True),
        sa.Column("contract_id", mysql.INTEGER(unsigned=True), nullable=False),
        sa.Column("payout_date", sa.Date(), nullable=False),
        sa.Column("amount", sa.Numeric(15, 2), nullable=False),
        sa.Column("payout_reason", sa.String(180), nullable=False),
        sa.Column(
            "created_at",
            sa.TIMESTAMP(),
            server_default=sa.text("CURRENT_TIMESTAMP"),
            nullable=False,
        ),
        sa.CheckConstraint("amount >= 0", name="chk_payouts_nonnegative_amount"),
        **table_options,
    )
    # Add the index before the FK so it is explicit rather than automatic.
    op.create_index("fk_payouts_contract", "payouts", ["contract_id"])
    op.create_foreign_key(
        "fk_payouts_contract",
        "payouts",
        "contracts",
        ["contract_id"],
        ["contract_id"],
        onupdate="CASCADE",
        ondelete="RESTRICT",
    )


def downgrade() -> None:
    op.drop_table("payouts")
    op.drop_table("contracts")
    op.drop_table("assets")
    op.drop_table("portfolios")
    op.drop_table("companies")
