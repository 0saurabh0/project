USE climb_risk;

INSERT INTO companies (company_id, company_name, industry, headquarters_city) VALUES
    (1, 'Northstar Energy', 'Renewable Energy', 'Jaipur'),
    (2, 'Harbor Logistics', 'Logistics', 'Mumbai'),
    (3, 'GreenGrid Utilities', 'Utilities', 'Bengaluru'),
    (4, 'Alpine Hospitality', 'Hospitality', 'Shimla'),
    (5, 'MetroWater Infrastructure', 'Water Infrastructure', 'Ahmedabad'),
    (6, 'TerraAgri Foods', 'Agriculture', 'Indore');

INSERT INTO portfolios (portfolio_id, company_id, portfolio_name, risk_strategy) VALUES
    (1, 1, 'Solar Generation', 'Climate Resilience'),
    (2, 1, 'Wind Generation', 'Balanced'),
    (3, 2, 'Cold Chain Network', 'Operational Continuity'),
    (4, 2, 'Coastal Logistics', 'Flood Protection'),
    (5, 3, 'Hydro and Grid', 'Infrastructure Protection'),
    (6, 4, 'Mountain Properties', 'Weather Diversification'),
    (7, 5, 'Water Treatment', 'Drought Resilience'),
    (8, 6, 'Irrigation Systems', 'Water Availability'),
    (9, 6, 'Food Storage', 'Supply Chain Resilience'),
    (10, 4, 'Expansion Pipeline', 'Growth');

INSERT INTO assets
    (asset_id, portfolio_id, asset_name, asset_type, city, asset_value, acquired_on)
VALUES
    (1, 1, 'Amber Solar Farm', 'Solar Farm', 'Jaipur', 12500000.00, '2021-04-15'),
    (2, 2, 'Thar Wind Park', 'Wind Farm', 'Jaisalmer', 18000000.00, '2020-09-10'),
    (3, 2, 'Kutch Ridge Turbines', 'Wind Farm', 'Bhuj', 14500000.00, '2022-02-18'),
    (4, 3, 'Mumbai Central Warehouse', 'Warehouse', 'Mumbai', 8200000.00, '2019-06-01'),
    (5, 3, 'Pune Cold Store', 'Cold Storage', 'Pune', 6400000.00, '2020-11-20'),
    (6, 4, 'Chennai Port Terminal', 'Port Terminal', 'Chennai', 22700000.00, '2018-08-12'),
    (7, 4, 'Kochi Distribution Hub', 'Distribution Hub', 'Kochi', 9600000.00, '2021-01-05'),
    (8, 5, 'Sutlej Hydro Plant', 'Hydro Plant', 'Shimla', 31800000.00, '2017-05-23'),
    (9, 5, 'Nagpur Grid Substation', 'Substation', 'Nagpur', 11300000.00, '2019-03-14'),
    (10, 1, 'Bhopal Solar Park', 'Solar Farm', 'Bhopal', 15400000.00, '2022-07-30'),
    (11, 6, 'Manali Ridge Resort', 'Resort', 'Manali', 12800000.00, '2016-12-10'),
    (12, 6, 'Gulmarg Alpine Lodge', 'Hotel', 'Gulmarg', 7400000.00, '2019-10-02'),
    (13, 7, 'Sabarmati Water Plant', 'Water Treatment Plant', 'Ahmedabad', 20200000.00, '2018-02-19'),
    (14, 7, 'Surat Pumping Station', 'Pumping Station', 'Surat', 5800000.00, '2021-09-08'),
    (15, 8, 'Nashik Irrigation Canal', 'Irrigation System', 'Nashik', 9100000.00, '2020-04-04'),
    (16, 9, 'Indore Grain Silo', 'Grain Storage', 'Indore', 4900000.00, '2022-03-27'),
    (17, 9, 'Ludhiana Cold Store', 'Cold Storage', 'Ludhiana', 6700000.00, '2021-11-11'),
    (18, 1, 'Bengaluru Rooftop Solar', 'Solar Farm', 'Bengaluru', 3800000.00, '2023-01-17'),
    (19, 2, 'Kutch Coastal Turbine', 'Wind Farm', 'Kutch', 8600000.00, '2022-06-16'),
    (20, 7, 'Patna Flood Barrier', 'Flood Barrier', 'Patna', 27000000.00, '2017-07-21');

INSERT INTO contracts
    (contract_id, asset_id, contract_code, start_date, end_date, premium, status)
VALUES
    (1, 1, 'CR-2026-001', DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 335 DAY), 185000.00, 'Active'),
    (2, 2, 'CR-2025-002', DATE_SUB(CURDATE(), INTERVAL 220 DAY), DATE_SUB(CURDATE(), INTERVAL 40 DAY), 240000.00, 'Settled'),
    (3, 3, 'CR-2026-003', DATE_ADD(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 385 DAY), 162500.00, 'Pending'),
    (4, 4, 'CR-2026-004', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 355 DAY), 97500.00, 'Active'),
    (5, 5, 'CR-2025-005', DATE_SUB(CURDATE(), INTERVAL 400 DAY), DATE_SUB(CURDATE(), INTERVAL 35 DAY), 81500.00, 'Settled'),
    (6, 6, 'CR-2026-006', DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 360 DAY), 310000.00, 'Active'),
    (7, 7, 'CR-2025-007', DATE_SUB(CURDATE(), INTERVAL 200 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), 112000.00, 'Expired'),
    (8, 8, 'CR-2026-008', DATE_SUB(CURDATE(), INTERVAL 45 DAY), DATE_ADD(CURDATE(), INTERVAL 320 DAY), 425000.00, 'Active'),
    (9, 9, 'CR-2026-009', DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 305 DAY), 138000.00, 'Active'),
    (10, 10, 'CR-2026-010', DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 375 DAY), 205000.00, 'Pending'),
    (11, 11, 'CR-2026-011', DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_ADD(CURDATE(), INTERVAL 265 DAY), 174000.00, 'Active'),
    (12, 12, 'CR-2025-012', DATE_SUB(CURDATE(), INTERVAL 300 DAY), DATE_SUB(CURDATE(), INTERVAL 20 DAY), 92000.00, 'Settled'),
    (13, 13, 'CR-2026-013', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 345 DAY), 268000.00, 'Active'),
    (14, 14, 'CR-2025-014', DATE_SUB(CURDATE(), INTERVAL 180 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY), 76000.00, 'Expired'),
    (15, 15, 'CR-2026-015', DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 350 DAY), 121000.00, 'Active'),
    (16, 16, 'CR-2025-016', DATE_SUB(CURDATE(), INTERVAL 270 DAY), DATE_SUB(CURDATE(), INTERVAL 15 DAY), 54000.00, 'Settled'),
    (17, 17, 'CR-2026-017', DATE_SUB(CURDATE(), INTERVAL 75 DAY), DATE_ADD(CURDATE(), INTERVAL 290 DAY), 88000.00, 'Active'),
    (18, 18, 'CR-2026-018', DATE_ADD(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 370 DAY), 49000.00, 'Pending'),
    (19, 19, 'CR-2026-019', DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_ADD(CURDATE(), INTERVAL 340 DAY), 103000.00, 'Active'),
    (20, 20, 'CR-2026-020', DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 335 DAY), 295000.00, 'Active');

INSERT INTO payouts (payout_id, contract_id, payout_date, amount, payout_reason) VALUES
    (1, 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 42000.00, 'Heavy rainfall interruption'),
    (2, 2, DATE_SUB(CURDATE(), INTERVAL 55 DAY), 65000.00, 'Windstorm damage'),
    (3, 4, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 18500.00, 'Urban flood disruption'),
    (4, 5, DATE_SUB(CURDATE(), INTERVAL 60 DAY), 12000.00, 'Cold-chain power outage'),
    (5, 6, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 97000.00, 'Coastal surge disruption'),
    (6, 7, DATE_SUB(CURDATE(), INTERVAL 25 DAY), 22500.00, 'Storm-related logistics delay'),
    (7, 8, DATE_SUB(CURDATE(), INTERVAL 12 DAY), 135000.00, 'Low water availability'),
    (8, 9, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 31000.00, 'Grid heat stress'),
    (9, 11, DATE_SUB(CURDATE(), INTERVAL 18 DAY), 28500.00, 'Extreme snowfall closure'),
    (10, 12, DATE_SUB(CURDATE(), INTERVAL 80 DAY), 14500.00, 'Snowstorm damage'),
    (11, 13, DATE_SUB(CURDATE(), INTERVAL 4 DAY), 73000.00, 'Water supply contamination event'),
    (12, 14, DATE_SUB(CURDATE(), INTERVAL 35 DAY), 9000.00, 'Localised flooding'),
    (13, 15, DATE_SUB(CURDATE(), INTERVAL 7 DAY), 26000.00, 'Drought-related pumping costs'),
    (14, 16, DATE_SUB(CURDATE(), INTERVAL 100 DAY), 11000.00, 'Heat damage to stored grain'),
    (15, 17, DATE_SUB(CURDATE(), INTERVAL 9 DAY), 19500.00, 'Cold storage interruption'),
    (16, 19, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 22000.00, 'High-wind maintenance');
