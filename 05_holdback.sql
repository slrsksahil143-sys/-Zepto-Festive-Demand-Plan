-- ============================================================================
-- Part A — Task 7: Hold-Back Check (05_holdback.sql)
-- Database: zepto_festive.db
-- ============================================================================

WITH holdback_baseline AS (
    SELECT sku_id,
           AVG(units_sold) AS baseline_73_84
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
      AND stockout_days = 0
    GROUP BY sku_id
),
holdback_actual AS (
    SELECT sku_id,
           AVG(units_sold) AS actual_85_88
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
)
SELECT s.category,
       COUNT(s.sku_id) AS num_skus,
       ROUND(AVG((a.actual_85_88 - b.baseline_73_84) * 100.0 / b.baseline_73_84), 2) AS avg_gap_pct
FROM skus s
INNER JOIN holdback_baseline b ON s.sku_id = b.sku_id
INNER JOIN holdback_actual a ON s.sku_id = a.sku_id
GROUP BY s.category
ORDER BY s.category ASC;

-- Result:
-- Dry Fruits & Gifting | 5 | -3.37
-- Pooja & Decor        | 6 | -2.77
-- Snacks & Beverages   | 4 | -1.15
-- Sweets & Mithai      | 5 |  2.12
