USE campus_lending_26;

-- 1. Baseline row counts (expected: 5, 500, 1000, 50000)
SELECT 'category' AS table_name, COUNT(*) AS row_count FROM category
UNION ALL SELECT 'borrower', COUNT(*) FROM borrower
UNION ALL SELECT 'asset', COUNT(*) FROM asset
UNION ALL SELECT 'loan', COUNT(*) FROM loan;

-- 2. Asset distribution (expected: 200 per category)
SELECT c.label, COUNT(*) AS asset_count
FROM asset a JOIN category c USING(category_id)
GROUP BY c.category_id, c.label ORDER BY c.category_id;

-- 3. Current availability (expected: 160 per category; 800 total)
SELECT label, COUNT(*) AS available_count
FROM available_asset GROUP BY label ORDER BY label;
SELECT COUNT(*) AS total_available FROM available_asset;

-- 4. Open and overdue loan counts for the report cutoff (expected: 200 open, 100 overdue)
SELECT COUNT(*) AS open_loans FROM loan WHERE returned_on IS NULL;
SELECT COUNT(*) AS overdue_open_loans
FROM loan WHERE returned_on IS NULL AND due_on < '2026-12-06';

-- 5. Valid transaction demonstration. Expected: the insert succeeds, then rollback removes it.
START TRANSACTION;
INSERT INTO loan(asset_id, borrower_id, issued_on, due_on)
VALUES (201, 42, '2026-12-06', '2026-12-10');
SELECT COUNT(*) AS temporary_open_loan
FROM loan WHERE open_asset=201;
ROLLBACK;
SELECT COUNT(*) AS after_rollback
FROM loan WHERE open_asset=201;

-- 6. Negative tests: execute each separately and confirm that MySQL rejects it.
-- Duplicate borrower email:
-- INSERT INTO borrower VALUES (501,'Duplicate','s1@example.org');
-- Invalid category reference:
-- INSERT INTO asset VALUES (1001,'EQ-1001',999);
-- Due date must be later than issue date:
-- INSERT INTO loan(asset_id,borrower_id,issued_on,due_on)
-- VALUES (201,42,'2026-12-10','2026-12-10');
-- Duplicate outstanding loan for an already-issued asset:
-- INSERT INTO loan(asset_id,borrower_id,issued_on,due_on)
-- VALUES (1,42,'2026-12-06','2026-12-10');
-- Trigger overlap test (run after triggers.sql):
-- INSERT INTO loan(asset_id,borrower_id,issued_on,due_on,returned_on)
-- VALUES (1,42,'2026-11-30','2026-12-02','2026-12-01');
