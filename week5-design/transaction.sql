USE climb_risk;

-- Check the starting state.
SELECT contract_id, status
FROM contracts
WHERE contract_id = 20;

SELECT COUNT(*) AS existing_demo_payouts
FROM payouts
WHERE contract_id = 20
  AND payout_reason = 'Week5 rollback proof';

START TRANSACTION;

-- First operation: update the contract status.
UPDATE contracts
SET status = 'Settled'
WHERE contract_id = 20;

-- Second operation: deliberately fail the CHECK constraint because amount
-- cannot be negative.
INSERT INTO payouts (contract_id, payout_date, amount, payout_reason)
VALUES (20, CURDATE(), -500.00, 'Week5 rollback proof');

ROLLBACK;

-- Proof : status is same as the original value, Active on the Week 4 seed data.
SELECT contract_id, status
FROM contracts
WHERE contract_id = 20;