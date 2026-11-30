# ClimbRisk — Week 4 SQL

A small MySQL 8 database for a climate-risk application. It tracks client companies, their portfolios, physical assets, weather contracts and contract payouts.

## Repository layout

```text
week4-sql/
├── schema.sql
├── seed.sql
├── queries.sql
└── README.md
```

## What each table stores

- **companies** — the client organisations that own portfolios.
- **portfolios** — named groups of assets owned by a company; a portfolio may be empty.
- **assets** — physical locations or infrastructure tracked for climate exposure, including city and insured value.
- **contracts** — weather-risk coverage attached to an asset, including its coverage dates, premium and status.
- **payouts** — payments made against a contract, including payout date, amount and reason.

## Relationships

```text
companies  1 ─── many  portfolios
portfolios 1 ─── many  assets
assets     1 ─── many  contracts
contracts  1 ─── many  payouts
```

All tables use an integer primary key. Foreign keys protect the relationships. Money is stored as `DECIMAL(15,2)`. Unique constraints prevent duplicate company names, duplicate portfolio names within the same company, duplicate asset names within a portfolio, and duplicate contract codes. The schema also uses `CHECK` constraints for non-negative amounts, valid contract statuses and `end_date > start_date`.

## 1. Install and start MySQL 8

### Windows (MySQL Installer)

1. Download **MySQL Installer 8.0** from the [official MySQL Installer download page](https://dev.mysql.com/downloads/installer/).
2. Run the installer. Choose **Developer Default** if you want Server and Workbench, or **Server Only** if you only need the database server and CLI.
3. Select a MySQL Server **8.0.x** release and complete the configuration wizard. Set a root password and keep the default port `3306` unless you have a reason to change it.
4. Open MySQL Command Line Client, PowerShell or a terminal and connect:

   ```bash
   mysql -u root -p
   ```

5. Confirm the server version:

   ```sql
   SELECT VERSION();
   ```

   The version should start with `8.`.


## 2. Create the database and tables

Run this from the directory containing the SQL files:

```bash
mysql -u root -p < schema.sql
```

This creates the `climb_risk` database (if it does not already exist) and its five tables.

## 3. Load the seed data

```bash
mysql -u root -p climb_risk < seed.sql
```

The seed script inserts the data.
