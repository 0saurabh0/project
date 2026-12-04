USE climb_risk;

-- Allow the recursive CTE to generate 50,000 rows as MySQL's default is 1,000.
SET SESSION cte_max_recursion_depth = 60000;

-- Remove this script's previous demo batch so it can be run again safely.
DELETE FROM payouts
WHERE payout_reason LIKE 'Week5 demo payout #%';

-- Generate 50,000 sample payouts across contracts 1-19.
-- payout_id is AUTO_INCREMENT, so MySQL assigns it automatically.
INSERT INTO payouts (contract_id, payout_date, amount, payout_reason)
WITH RECURSIVE numbers (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1
    FROM numbers
    WHERE n < 50000
)
SELECT
    MOD(n - 1, 19) + 1,
    DATE_SUB(CURDATE(), INTERVAL MOD(n, 730) DAY),
    CAST(1000 + MOD(n * 137, 500000) / 100 AS DECIMAL(15, 2)),
    CONCAT('Week5 demo payout #', n)
FROM numbers;

-- Confirm that at least 50,000 demo rows were inserted.
SELECT COUNT(*) AS demo_payout_rows
FROM payouts
WHERE payout_reason LIKE 'Week5 demo payout #%';

ANALYZE TABLE payouts;


-- BEFORE:
EXPLAIN
SELECT payout_id, payout_date, amount
FROM payouts
WHERE contract_id = 7
ORDER BY payout_date DESC;

-- Add the composite index: equality filter first, sort column second.
CREATE INDEX idx_payouts_contract_date
ON payouts (contract_id, payout_date);

ANALYZE TABLE payouts;

-- AFTER:
EXPLAIN
SELECT payout_id, payout_date, amount
FROM payouts
WHERE contract_id = 7
ORDER BY payout_date DESC;



-- BEFORE INDEX:

-- ```
-- id	1
-- select_type	SIMPLE
-- table	payouts
-- partitions	
-- type	ref
-- possible_keys	fk_payouts_contract
-- key	fk_payouts_contract
-- key_len	4
-- ref	const
-- rows	2633
-- filtered	100.00
-- Extra	Using filesort

-- ```

-- AFTER INDEX:

-- ```
-- id	1
-- select_type	SIMPLE
-- table	payouts
-- partitions	
-- type	ref
-- possible_keys	idx_payouts_contract_date
-- key	idx_payouts_contract_date
-- key_len	4
-- ref	const
-- rows	2633
-- filtered	100.00
-- Extra	Backward index scan

-- ```

-- the composite index improved the query by eliminating the expensive sorting step. 
-- Before adding the index, MySQL used the single-column foreign key index (fk_payouts_contract) 
-- to find the 2,633 rows for contract_id = 7, but because the dates inside were unordered, 
-- it had to perform a manual sort in memory/disk (Using filesort). After creating idx_payouts_contract_date, 
-- MySQL switched to the new composite index where payout_date is already stored in sorted 
-- order for each contract, allowing it to simply read the pre-sorted index in reverse 
-- (Backward index scan) with zero extra sorting overhead.
