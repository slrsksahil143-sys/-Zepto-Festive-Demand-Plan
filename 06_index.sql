-- ============================================================================
-- Part A — Task 8: Index Performance Check (06_index.sql)
-- Database: zepto_festive.db
-- ============================================================================

-- 1. Query plan BEFORE creating the index on weekly_sales(sku_id):
EXPLAIN QUERY PLAN
SELECT * FROM weekly_sales WHERE sku_id = 13;
-- Recorded Plan (Before Index):
-- SCAN weekly_sales
-- (Because the primary key of weekly_sales is the composite (week_no, sku_id) with week_no first,
-- filtering by sku_id alone forces SQLite to perform a full table scan across all 1,760 rows.)

-- 2. Create the index on weekly_sales(sku_id):
CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- 3. Query plan AFTER creating the index on weekly_sales(sku_id):
EXPLAIN QUERY PLAN
SELECT * FROM weekly_sales WHERE sku_id = 13;
-- Recorded Plan (After Index):
-- SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)

-- Why sku_id suits an index:
-- The table's primary key is (week_no, sku_id) with week_no as the leading column, so queries and joins that filter or group by sku_id (which is high-selectivity, matching only 88 of the 1,760 rows per SKU) cannot use the primary-key index and benefit directly from a dedicated secondary B-tree index on sku_id.
