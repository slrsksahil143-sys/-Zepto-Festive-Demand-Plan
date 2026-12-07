-- ============================================================================
-- Part A — Task 6: Plan Table and Exports (04_plan.sql)
-- Database: zepto_festive.db
-- ============================================================================

-- (a) SKU Festive Plan Table (exported unedited to sku_plan.csv)
WITH pre_festive_baseline AS (
    SELECT sku_id,
           AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive_weeks AS (
    SELECT sku_id,
           AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT s.sku_id,
           s.category,
           f.festive_avg / p.pre_festive_avg AS uplift_ratio
    FROM skus s
    INNER JOIN pre_festive_baseline p ON s.sku_id = p.sku_id
    INNER JOIN festive_weeks f ON s.sku_id = f.sku_id
),
category_uplift_cte AS (
    SELECT category,
           AVG(uplift_ratio) AS raw_category_uplift,
           ROUND(AVG(uplift_ratio), 4) AS category_uplift
    FROM sku_uplift
    GROUP BY category
),
current_baseline AS (
    SELECT sku_id,
           COUNT(*) AS clean_weeks,
           AVG(units_sold) AS raw_baseline_units,
           ROUND(AVG(units_sold), 2) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.sku_id,
       s.sku_name,
       s.category,
       cb.clean_weeks,
       cb.baseline_units,
       cu.category_uplift,
       ROUND(cb.baseline_units * cu.category_uplift, 0) AS planned_weekly_units,
       co.committed_weekly_units
FROM skus s
INNER JOIN current_baseline cb ON s.sku_id = cb.sku_id
INNER JOIN category_uplift_cte cu ON s.category = cu.category
INNER JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id ASC;

-- (b) Clean rows (stockout_days = 0) of the 8 Focus-List SKUs for weeks 77–88 (exported unedited to focus_weeks.csv)
WITH festive_totals AS (
    SELECT s.sku_id,
           s.category,
           SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    INNER JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
),
ranked_festive AS (
    SELECT sku_id,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC) AS rank_in_category
    FROM festive_totals
),
focus_list AS (
    SELECT sku_id
    FROM ranked_festive
    WHERE rank_in_category <= 2
)
SELECT ws.week_no,
       ws.sku_id,
       s.sku_name,
       s.category,
       ws.units_sold
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
INNER JOIN focus_list fl ON ws.sku_id = fl.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY ws.sku_id ASC, ws.week_no ASC;

-- (c) Recompute category_uplift without the stockout_days = 0 filter anywhere (all rows count)
WITH pre_festive_all AS (
    SELECT sku_id,
           AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive_all AS (
    SELECT sku_id,
           AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift_all AS (
    SELECT s.sku_id,
           s.category,
           f.festive_avg / p.pre_festive_avg AS uplift_ratio
    FROM skus s
    INNER JOIN pre_festive_all p ON s.sku_id = p.sku_id
    INNER JOIN festive_all f ON s.sku_id = f.sku_id
)
SELECT category,
       ROUND(AVG(uplift_ratio), 4) AS category_uplift_all_weeks
FROM sku_uplift_all
GROUP BY category
ORDER BY category ASC;

-- ============================================================================
-- Comparison of Clean-Week Category Uplift vs All-Weeks Category Uplift:
--   Category             | Clean-Week Uplift | All-Weeks Uplift | Difference
--   Dry Fruits & Gifting | 2.0771            | 2.0073           | -0.0698
--   Pooja & Decor        | 3.0651            | 2.8552           | -0.2099
--   Snacks & Beverages   | 1.4270            | 1.3723           | -0.0547
--   Sweets & Mithai      | 2.4028            | 2.2939           | -0.1089
--
-- Why the all-weeks uplifts are systematically lower than the clean-week values:
-- Stock-outs occur much more frequently during festive weeks (22.50% of SKU-weeks
-- in weeks 37–40 had stockout_days > 0) than during regular weeks (6.01% in
-- regular weeks). When a SKU stocks out for 1 to 3 days of a 7-day week, recorded
-- units_sold is capped below true demand. Including stock-out weeks therefore
-- depresses the festive numerator (weeks 37–40 average) far more heavily than the
-- pre-festive denominator (weeks 25–36 average), biasing the all-weeks uplift
-- ratio downward in every category.
-- ============================================================================
