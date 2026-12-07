-- ============================================================================
-- Part A — Task 2: Verify the Data (verify.sql)
-- Database: zepto_festive.db
-- ============================================================================
-- Verification Results:
-- skus:            21 rows
-- calendar_weeks:  92 rows
-- weekly_sales:  1760 rows
-- committed_orders: 20 rows
-- calendar_weeks by season:
--   Festive |  8
--   Regular | 84
-- ============================================================================

-- 1. Count rows in skus
SELECT COUNT(*) AS skus_count FROM skus;

-- 2. Count rows in calendar_weeks
SELECT COUNT(*) AS calendar_weeks_count FROM calendar_weeks;

-- 3. Count rows in weekly_sales
SELECT COUNT(*) AS weekly_sales_count FROM weekly_sales;

-- 4. Count rows in committed_orders
SELECT COUNT(*) AS committed_orders_count FROM committed_orders;

-- 5. Count calendar_weeks grouped by season
SELECT season, COUNT(*) AS week_count
FROM calendar_weeks
GROUP BY season
ORDER BY season ASC;
