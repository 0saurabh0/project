## ER diagram

```mermaid
erDiagram
    COMPANIES ||--o{ PORTFOLIOS : owns
    PORTFOLIOS ||--o{ ASSETS : contains
    ASSETS ||--o{ CONTRACTS : covered_by
    CONTRACTS ||--o{ PAYOUTS : receives

    COMPANIES {
        int company_id PK
        varchar company_name UK
        varchar industry
        varchar headquarters_city
    }
    PORTFOLIOS {
        int portfolio_id PK
        int company_id FK
        varchar portfolio_name
        varchar risk_strategy
    }
    ASSETS {
        int asset_id PK
        int portfolio_id FK
        varchar asset_name
        varchar asset_type
        varchar city
        decimal asset_value
        date acquired_on
    }
    CONTRACTS {
        int contract_id PK
        int asset_id FK
        varchar contract_code UK
        date start_date
        date end_date
        decimal premium
        varchar status
    }
    PAYOUTS {
        int payout_id PK
        int contract_id FK
        date payout_date
        decimal amount
        varchar payout_reason
    }
```
---

**companies** stores each client company once. Portfolios refer to its `company_id`, so company details do not have to be repeated for every portfolio. If it were merged into `portfolios`, changing a company's details would mean updating several rows and a company could not exist before it had a portfolio.

**portfolios** groups assets under one company and stores the portfolio's own name and risk strategy. Keeping it separate allows one company to own several portfolios and allows a portfolio to exist before it has assets. Merging it into `assets` would make an empty portfolio impossible to represent and repeat portfolio details for every asset.

**assets** stores the individual locations or infrastructure being assessed, including its city and value. Each asset belongs to one portfolio. If asset details were columns on `portfolios`, a portfolio could not naturally contain multiple assets without repeating columns or storing lists inside one row.

**contracts** stores the weather coverage attached to an asset, including its dates, premium and status. An asset may have more than one contract over time. Merging contract fields into `assets` would limit that history or require repeated contract columns on an asset row.

**payouts** stores each payment made under a contract. A contract can have many payouts, each with its own date, amount and reason. Merging payouts into `contracts` would either limit the number of payouts or require repeating payout columns, making the data difficult to query and maintain.

## Why payouts link to contracts, not directly to assets

A payout is made under a particular contract, not just against the physical asset. One asset can have multiple contracts, so linking a payout only to `asset_id` would not tell us which contract's premium and coverage terms the payout belongs to. `contract_id` keeps that relationship unambiguous and lets us compare payouts with the correct contract.

## Index list

The list below describes the indexes in the Week 4 schema on InnoDB. Primary keys and `UNIQUE` constraints create indexes automatically. InnoDB also creates a supporting index for `contracts.asset_id`, because the Week 4 schema does not already have an index beginning with that foreign-key column.

| Table | Index | Columns | Why it exists |
|---|---|---|---|
| `companies` | `PRIMARY` | `company_id` | Fast row lookup and the referenced key for portfolios. |
| `companies` | `uq_companies_company_name` | `company_name` | Prevents duplicate company names and supports name lookups. |
| `portfolios` | `PRIMARY` | `portfolio_id` | Identifies each portfolio. |
| `portfolios` | `uq_portfolios_company_name` | `company_id, portfolio_name` | Prevents duplicate portfolio names within one company; its leftmost `company_id` also supports the company foreign key. |
| `assets` | `PRIMARY` | `asset_id` | Identifies each asset. |
| `assets` | `uq_assets_portfolio_name` | `portfolio_id, asset_name` | Prevents duplicate asset names within a portfolio; its leftmost `portfolio_id` also supports the portfolio foreign key. |
| `contracts` | `PRIMARY` | `contract_id` | Identifies each contract. |
| `contracts` | `uq_contracts_contract_code` | `contract_code` | Prevents duplicate contract codes and supports code lookups. |
| `contracts` | InnoDB foreign-key index (normally `fk_contracts_asset`) | `asset_id` | Supports the foreign key from contracts to assets; InnoDB creates it because no suitable leading-column index exists. |
| `payouts` | `PRIMARY` | `payout_id` | Identifies each payout. |



## Keys

The tables use auto-increment integer IDs as primary keys because names and codes can change, may be long, and are not always suitable relationship values. The IDs stay small and stable; `UNIQUE` constraints still protect natural values such as `company_name` and `contract_code` from duplicates.

## Deletes

Use **RESTRICT** when deleting a company that still has portfolios. The existing foreign keys already use `ON DELETE RESTRICT`, so the company cannot be deleted while its child records exist. This protects contract and payout history instead of silently deleting business records.

