# ClimbRisk Week 6

SQLAlchemy 2.0 models, Alembic migrations, and queries for the five ClimbRisk tables. The initial revision uses the schema in `../week4-sql/schema.sql` from the merged Week 5 work. Use a new MySQL database so the migration demo can safely remove and recreate tables.

## Setup

Run these commands from `week6-orm/` with Python 3.10+ and a running MySQL 8 server. Change the MySQL username, password, and port if needed.
If `python3 --version` shows Python 3.9 and you have `uv`, replace the first command below with `uv venv --python 3.12 --seed .venv`.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt

mysql -h 127.0.0.1 -u root -p -e 'CREATE DATABASE climb_risk_week6 CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci'
export DATABASE_URL='mysql+pymysql://root:YOUR_PASSWORD@127.0.0.1:3306/climb_risk_week6'
```

Replace `YOUR_PASSWORD` with your password. URL-encode characters such as `@` as `%40`. Keep the URL with your real password out of Git.

## Migrations

Run the cycle below **before seeding**. Downgrading to `base` drops the tables and their data. After the last upgrade, `alembic check` checks for differences autogenerate can detect between the models and database.

```bash
alembic upgrade head
alembic downgrade base
alembic upgrade head
alembic check
```

| Revision | Change |
| --- | --- |
| `0001_initial` | Create companies, portfolios, assets, contracts, and payouts with the Week 4 keys and constraints. |
| `0002_contract_updated_at` | Add an optional `updated_at` field to contracts. |
| `0003_payout_date_index` | Replace the payout foreign key's single-column index with `(contract_id, payout_date)`. Downgrading restores the single-column index first so the foreign key always has a usable index. |
| `0004_company_is_active` | Add `is_active` to companies with a database default of true. |

I reviewed an autogenerate draft against `0001_initial`. It suggested both new columns and the composite index. The final revisions also handle removing and restoring the previous foreign key index in the correct order.

Output captured on MySQL 8.4.11, showing the revision steps.

```text
$ alembic upgrade head
INFO [alembic.runtime.migration] Running upgrade  -> 0001_initial, Create the original five ClimbRisk tables.
INFO [alembic.runtime.migration] Running upgrade 0001_initial -> 0002_contract_updated_at, Add an optional update timestamp to contracts.
INFO [alembic.runtime.migration] Running upgrade 0002_contract_updated_at -> 0003_payout_date_index, Replace the payout foreign key index with the Week 5 composite index.
INFO [alembic.runtime.migration] Running upgrade 0003_payout_date_index -> 0004_company_is_active, Add an active flag to companies.
$ alembic downgrade base
INFO [alembic.runtime.migration] Running downgrade 0004_company_is_active -> 0003_payout_date_index, Add an active flag to companies.
INFO [alembic.runtime.migration] Running downgrade 0003_payout_date_index -> 0002_contract_updated_at, Replace the payout foreign key index with the Week 5 composite index.
INFO [alembic.runtime.migration] Running downgrade 0002_contract_updated_at -> 0001_initial, Add an optional update timestamp to contracts.
INFO [alembic.runtime.migration] Running downgrade 0001_initial -> , Create the original five ClimbRisk tables.
$ alembic upgrade head
INFO [alembic.runtime.migration] Running upgrade  -> 0001_initial, Create the original five ClimbRisk tables.
INFO [alembic.runtime.migration] Running upgrade 0001_initial -> 0002_contract_updated_at, Add an optional update timestamp to contracts.
INFO [alembic.runtime.migration] Running upgrade 0002_contract_updated_at -> 0003_payout_date_index, Replace the payout foreign key index with the Week 5 composite index.
INFO [alembic.runtime.migration] Running upgrade 0003_payout_date_index -> 0004_company_is_active, Add an active flag to companies.
$ alembic check
No new upgrade operations detected.
```

## Seed and run

The Week 4 seed script selects `climb_risk` on its first line. The command below removes just that line and loads the seed into the Week 6 database. Run it once after upgrading to head.

```bash
sed '/^USE climb_risk;$/d' ../week4-sql/seed.sql | mysql -h 127.0.0.1 -u root -p climb_risk_week6
python queries.py
python n_plus_one.py
python -m pytest
```

The engine handles connections. A `Session` runs queries and tracks objects within a transaction. The repository uses the session supplied by its caller. `add_payout()` flushes the insert to get its generated ID. The caller chooses whether to commit it or roll it back.

## N+1 demo

Actual SELECT counts with the Week 4 seed (20 contracts):

```text
Lazy loading:    21
With selectinload: 2
```

Lazy loading runs one SELECT for contracts and then one per contract when you access its payouts.
`selectinload` runs one SELECT for the contracts and one more for their payouts together.
The counter excludes connection setup and transaction messages.

## Week 4 SQL and SQLAlchemy output

The SQL below is from the Week 4 file and an actual MySQL run of `queries.py` with `echo=True`. The `%(name)s` placeholders in the generated SQL are filled by the driver using the parameters shown alongside each query.

### Q1 · Registered companies

**Week 4 SQL**

```sql
SELECT company_id, company_name, industry, headquarters_city
FROM companies;
```

**SQLAlchemy echo**

```sql
SELECT companies.company_id, companies.company_name, companies.industry, companies.headquarters_city
FROM companies
```

### Q2 · Assets in Mumbai

**Week 4 SQL**

```sql
SELECT asset_id, asset_name, asset_type, city, asset_value
FROM assets
WHERE city = 'Mumbai';
```

**SQLAlchemy echo**

```sql
SELECT assets.asset_id, assets.asset_name, assets.asset_type, assets.city, assets.asset_value
FROM assets
WHERE assets.city = %(city_1)s
-- Parameters: {'city_1': 'Mumbai'}
```

### Q3 · Assets by value

**Week 4 SQL**

```sql
SELECT asset_name, city, asset_value
FROM assets
ORDER BY asset_value DESC;
```

**SQLAlchemy echo**

```sql
SELECT assets.asset_name, assets.city, assets.asset_value
FROM assets ORDER BY assets.asset_value DESC
```

### Q4 · Five latest contract start dates

**Week 4 SQL**

```sql
SELECT contract_code, start_date, end_date, premium, status
FROM contracts
ORDER BY start_date DESC
LIMIT 5;
```

**SQLAlchemy echo**

```sql
SELECT contracts.contract_code, contracts.start_date, contracts.end_date, contracts.premium, contracts.status
FROM contracts ORDER BY contracts.start_date DESC
 LIMIT %(param_1)s
-- Parameters: {'param_1': 5}
```

### Q5 · Companies and their portfolios

**Week 4 SQL**

```sql
SELECT c.company_name, p.portfolio_name, p.risk_strategy
FROM companies AS c
INNER JOIN portfolios AS p ON p.company_id = c.company_id
ORDER BY c.company_name, p.portfolio_name;
```

**SQLAlchemy echo**

```sql
SELECT companies.company_name, portfolios.portfolio_name, portfolios.risk_strategy
FROM companies INNER JOIN portfolios ON portfolios.company_id = companies.company_id ORDER BY companies.company_name, portfolios.portfolio_name
```

### Q7 · Portfolios with no assets

**Week 4 SQL**

```sql
SELECT p.portfolio_id, p.portfolio_name, c.company_name
FROM portfolios AS p
INNER JOIN companies AS c ON c.company_id = p.company_id
LEFT JOIN assets AS a ON a.portfolio_id = p.portfolio_id
WHERE a.asset_id IS NULL;
```

**SQLAlchemy echo**

```sql
SELECT portfolios.portfolio_id, portfolios.portfolio_name, companies.company_name
FROM portfolios INNER JOIN companies ON companies.company_id = portfolios.company_id LEFT OUTER JOIN assets ON assets.portfolio_id = portfolios.portfolio_id
WHERE assets.asset_id IS NULL
```

### Q8 · Payout totals for all contracts

**Week 4 SQL**

```sql
SELECT ct.contract_code, COUNT(py.payout_id) AS payout_count,
       COALESCE(SUM(py.amount), 0.00) AS total_payout
FROM contracts AS ct
LEFT JOIN payouts AS py ON py.contract_id = ct.contract_id
GROUP BY ct.contract_id, ct.contract_code
ORDER BY ct.contract_code;
```

**SQLAlchemy echo**

```sql
SELECT contracts.contract_code, count(payouts.payout_id) AS payout_count, coalesce(sum(payouts.amount), %(coalesce_1)s) AS total_payout
FROM contracts LEFT OUTER JOIN payouts ON payouts.contract_id = contracts.contract_id GROUP BY contracts.contract_id, contracts.contract_code ORDER BY contracts.contract_code
-- Parameters: {'coalesce_1': Decimal('0.00')}
```

### Q10 · Portfolios worth over 20 million

**Week 4 SQL**

```sql
SELECT p.portfolio_name, SUM(a.asset_value) AS portfolio_asset_value
FROM portfolios AS p
INNER JOIN assets AS a ON a.portfolio_id = p.portfolio_id
GROUP BY p.portfolio_id, p.portfolio_name
HAVING SUM(a.asset_value) > 20000000.00
ORDER BY portfolio_asset_value DESC;
```

**SQLAlchemy echo**

```sql
SELECT portfolios.portfolio_name, sum(assets.asset_value) AS portfolio_asset_value
FROM portfolios INNER JOIN assets ON assets.portfolio_id = portfolios.portfolio_id GROUP BY portfolios.portfolio_id, portfolios.portfolio_name
HAVING sum(assets.asset_value) > %(param_1)s ORDER BY portfolio_asset_value DESC
-- Parameters: {'param_1': Decimal('20000000.00')}
```

### Q13 · Assets worth more than the average

**Week 4 SQL**

```sql
SELECT asset_name, city, asset_value
FROM assets
WHERE asset_value > (SELECT AVG(asset_value) FROM assets)
ORDER BY asset_value DESC;
```

**SQLAlchemy echo**

```sql
SELECT assets.asset_name, assets.city, assets.asset_value
FROM assets
WHERE assets.asset_value > (SELECT avg(assets.asset_value) AS avg_1
FROM assets) ORDER BY assets.asset_value DESC
```

### Q18 · Contracts with no payout rows

**Week 4 SQL**

```sql
SELECT ct.contract_code, ct.premium
FROM contracts AS ct
LEFT JOIN payouts AS py ON py.contract_id = ct.contract_id
WHERE py.payout_id IS NULL;
```

**SQLAlchemy echo**

```sql
SELECT contracts.contract_code, contracts.premium
FROM contracts LEFT OUTER JOIN payouts ON payouts.contract_id = contracts.contract_id
WHERE payouts.payout_id IS NULL
```
