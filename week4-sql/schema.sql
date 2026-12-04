CREATE DATABASE IF NOT EXISTS climb_risk
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE climb_risk;

CREATE TABLE companies (
    company_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    company_name VARCHAR(120) NOT NULL,
    industry VARCHAR(80) NOT NULL,
    headquarters_city VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (company_id),
    CONSTRAINT uq_companies_company_name UNIQUE (company_name)
) ENGINE = InnoDB;

CREATE TABLE portfolios (
    portfolio_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    company_id INT UNSIGNED NOT NULL,
    portfolio_name VARCHAR(120) NOT NULL,
    risk_strategy VARCHAR(80) NOT NULL DEFAULT 'Balanced',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (portfolio_id),
    CONSTRAINT uq_portfolios_company_name UNIQUE (company_id, portfolio_name),
    CONSTRAINT fk_portfolios_company
        FOREIGN KEY (company_id) REFERENCES companies (company_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;


CREATE TABLE assets (
    asset_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    portfolio_id INT UNSIGNED NOT NULL,
    asset_name VARCHAR(140) NOT NULL,
    asset_type VARCHAR(80) NOT NULL,
    city VARCHAR(100) NOT NULL,
    asset_value DECIMAL(15, 2) NOT NULL,
    acquired_on DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (asset_id),
    CONSTRAINT uq_assets_portfolio_name UNIQUE (portfolio_id, asset_name),
    CONSTRAINT chk_assets_nonnegative_value CHECK (asset_value >= 0),
    CONSTRAINT fk_assets_portfolio
        FOREIGN KEY (portfolio_id) REFERENCES portfolios (portfolio_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE contracts (
    contract_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    asset_id INT UNSIGNED NOT NULL,
    contract_code VARCHAR(40) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    premium DECIMAL(15, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (contract_id),
    CONSTRAINT uq_contracts_contract_code UNIQUE (contract_code),
    CONSTRAINT chk_contracts_date_range CHECK (end_date > start_date),
    CONSTRAINT chk_contracts_nonnegative_premium CHECK (premium >= 0),
    CONSTRAINT chk_contracts_status CHECK (status IN ('Active', 'Pending', 'Expired', 'Settled')),
    CONSTRAINT fk_contracts_asset
        FOREIGN KEY (asset_id) REFERENCES assets (asset_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE payouts (
    payout_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    contract_id INT UNSIGNED NOT NULL,
    payout_date DATE NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    payout_reason VARCHAR(180) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (payout_id),
    CONSTRAINT chk_payouts_nonnegative_amount CHECK (amount >= 0),
    CONSTRAINT fk_payouts_contract
        FOREIGN KEY (contract_id) REFERENCES contracts (contract_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

