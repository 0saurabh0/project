-- ClimbRisk practice queries for MySQL 8.0
USE climb_risk;

-- 1. What companies are registered in ClimbRisk?
SELECT company_id, company_name, industry, headquarters_city
FROM companies;

-- 2. Which assets are located in Mumbai?
SELECT asset_id, asset_name, asset_type, city, asset_value
FROM assets
WHERE city = 'Mumbai';

-- 3. Which assets have the highest value?
SELECT asset_name, city, asset_value
FROM assets
ORDER BY asset_value DESC;

-- 4. What are the five most recently started contracts?
SELECT contract_code, start_date, end_date, premium, status
FROM contracts
ORDER BY start_date DESC
LIMIT 5;

-- 5. Which portfolios belong to which companies? (INNER JOIN)
SELECT c.company_name, p.portfolio_name, p.risk_strategy
FROM companies AS c
INNER JOIN portfolios AS p ON p.company_id = c.company_id
ORDER BY c.company_name, p.portfolio_name;

-- 6. Which contracts cover each asset? (INNER JOIN across three tables)
SELECT ct.contract_code, a.asset_name, a.city, ct.start_date, ct.end_date, ct.status
FROM contracts AS ct
INNER JOIN assets AS a ON a.asset_id = ct.asset_id
INNER JOIN portfolios AS p ON p.portfolio_id = a.portfolio_id;

-- 7. Which portfolios currently have no assets? (LEFT JOIN keeps unmatched portfolios)
SELECT p.portfolio_id, p.portfolio_name, c.company_name
FROM portfolios AS p
INNER JOIN companies AS c ON c.company_id = p.company_id
LEFT JOIN assets AS a ON a.portfolio_id = p.portfolio_id
WHERE a.asset_id IS NULL;

-- 8. How many payouts has each contract received, including contracts with none? (LEFT JOIN)
SELECT ct.contract_code, COUNT(py.payout_id) AS payout_count,
       COALESCE(SUM(py.amount), 0.00) AS total_payout
FROM contracts AS ct
LEFT JOIN payouts AS py ON py.contract_id = ct.contract_id
GROUP BY ct.contract_id, ct.contract_code
ORDER BY ct.contract_code;

-- 9. How many assets and what average asset value does each portfolio have?
SELECT p.portfolio_name,
       COUNT(a.asset_id) AS asset_count,
       COALESCE(AVG(a.asset_value), 0.00) AS average_asset_value
FROM portfolios AS p
LEFT JOIN assets AS a ON a.portfolio_id = p.portfolio_id
GROUP BY p.portfolio_id, p.portfolio_name
ORDER BY p.portfolio_name;

-- 10. Which portfolios hold more than 20 million in total asset value?
SELECT p.portfolio_name, SUM(a.asset_value) AS portfolio_asset_value
FROM portfolios AS p
INNER JOIN assets AS a ON a.portfolio_id = p.portfolio_id
GROUP BY p.portfolio_id, p.portfolio_name
HAVING SUM(a.asset_value) > 20000000.00
ORDER BY portfolio_asset_value DESC;

-- 11. What is the average value of assets for each asset type?
SELECT asset_type, COUNT(*) AS asset_count, AVG(asset_value) AS average_value
FROM assets
GROUP BY asset_type
ORDER BY average_value DESC;

-- 12. Which companies have at least two portfolios?
SELECT c.company_name, COUNT(p.portfolio_id) AS portfolio_count
FROM companies AS c
INNER JOIN portfolios AS p ON p.company_id = c.company_id
GROUP BY c.company_id, c.company_name
HAVING COUNT(p.portfolio_id) >= 2
ORDER BY portfolio_count DESC, c.company_name;

-- 13. Which assets are worth more than the average value of all assets? (Subquery)
SELECT asset_name, city, asset_value
FROM assets
WHERE asset_value > (SELECT AVG(asset_value) FROM assets)
ORDER BY asset_value DESC;

-- 14. Which portfolios belong to companies that own more than one portfolio? (Subquery)
SELECT portfolio_name, company_id
FROM portfolios
WHERE company_id IN (
    SELECT company_id
    FROM portfolios
    GROUP BY company_id
    HAVING COUNT(*) > 1
)
ORDER BY company_id, portfolio_name;

-- 15. Which contracts charge a premium above the average contract premium? (Subquery)
SELECT contract_code, premium, status
FROM contracts
WHERE premium > (SELECT AVG(premium) FROM contracts)
ORDER BY premium DESC;

-- 16. What is the total asset value held by each company? (CTE)
WITH company_asset_totals AS (
    SELECT p.company_id, SUM(a.asset_value) AS total_asset_value,
           COUNT(a.asset_id) AS asset_count
    FROM portfolios AS p
    LEFT JOIN assets AS a ON a.portfolio_id = p.portfolio_id
    GROUP BY p.company_id
)
SELECT c.company_name,
       COALESCE(cat.asset_count, 0) AS asset_count,
       COALESCE(cat.total_asset_value, 0.00) AS total_asset_value
FROM companies AS c
LEFT JOIN company_asset_totals AS cat ON cat.company_id = c.company_id
ORDER BY total_asset_value DESC;

-- 17. Which contracts have payouts above 50,000 in total? (CTE)
WITH contract_payout_totals AS (
    SELECT contract_id, SUM(amount) AS total_paid
    FROM payouts
    GROUP BY contract_id
)
SELECT ct.contract_code, COALESCE(cpt.total_paid, 0.00) AS total_paid
FROM contracts AS ct
LEFT JOIN contract_payout_totals AS cpt ON cpt.contract_id = ct.contract_id
WHERE COALESCE(cpt.total_paid, 0.00) > 50000.00
ORDER BY total_paid DESC;

-- 18. Which contracts have no payout rows?
-- A LEFT JOIN supplies NULL for missing payout columns. Use IS NULL, not = NULL:
-- comparisons with NULL evaluate to UNKNOWN, so = NULL does not match missing rows.
SELECT ct.contract_code, ct.premium
FROM contracts AS ct
LEFT JOIN payouts AS py ON py.contract_id = ct.contract_id
WHERE py.payout_id IS NULL;

-- 19. Which contracts are active today based on their date range?
SELECT contract_code, start_date, end_date, premium, status
FROM contracts
WHERE CURDATE() BETWEEN start_date AND end_date
ORDER BY end_date;

-- 20. What are total premiums and total payouts for each company?
-- Aggregate premiums and payouts separately first, preventing payout rows from multiplying premiums.
WITH company_premiums AS (
    SELECT co.company_id, SUM(ct.premium) AS total_premium
    FROM companies AS co
    INNER JOIN portfolios AS po ON po.company_id = co.company_id
    INNER JOIN assets AS a ON a.portfolio_id = po.portfolio_id
    INNER JOIN contracts AS ct ON ct.asset_id = a.asset_id
    GROUP BY co.company_id
),
company_payouts AS (
    SELECT co.company_id, SUM(py.amount) AS total_payouts
    FROM companies AS co
    INNER JOIN portfolios AS po ON po.company_id = co.company_id
    INNER JOIN assets AS a ON a.portfolio_id = po.portfolio_id
    INNER JOIN contracts AS ct ON ct.asset_id = a.asset_id
    INNER JOIN payouts AS py ON py.contract_id = ct.contract_id
    GROUP BY co.company_id
)
SELECT co.company_name,
       COALESCE(cp.total_premium, 0.00) AS total_premium,
       COALESCE(cpay.total_payouts, 0.00) AS total_payouts
FROM companies AS co
LEFT JOIN company_premiums AS cp ON cp.company_id = co.company_id
LEFT JOIN company_payouts AS cpay ON cpay.company_id = co.company_id
ORDER BY co.company_name;
