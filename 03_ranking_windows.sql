-- ============================================================================
-- Part A — Task 5: Ranking and Window Functions (03_ranking_windows.sql)
-- Database: zepto_festive.db (SQLite 3.25+)
-- ============================================================================

-- (a) The Focus List — top 2 SKUs in each category by total units_sold across weeks 37–40
WITH festive_totals AS (
    SELECT s.sku_id,
           s.sku_name,
           s.category,
           SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    INNER JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_festive AS (
    SELECT sku_id,
           sku_name,
           category,
           festive_units,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC) AS rank_in_category
    FROM festive_totals
)
SELECT sku_id,
       sku_name,
       category,
       festive_units,
       rank_in_category
FROM ranked_festive
WHERE rank_in_category <= 2
ORDER BY category ASC, rank_in_category ASC;
-- Result (8 Focus SKUs):
-- Dry Fruits & Gifting: sku_id 20 (Dates 500 g, 6063) & sku_id 6 (Cashew Nuts 500 g, 4602)
-- Pooja & Decor:        sku_id 17 (Incense Sticks (6 packs), 10409) & sku_id 13 (Diya Set (12 pcs), 4184)
-- Snacks & Beverages:   sku_id 10 (Potato Chips Family Pack, 12580) & sku_id 11 (Cola 2 L, 11670)
-- Sweets & Mithai:      sku_id 19 (Ghee 1 L, 9330) & sku_id 1 (Kaju Katli 250 g, 8678)

-- (b) Running total: for category Sweets & Mithai only, network units_sold per week for weeks 33–40
WITH weekly_sweets AS (
    SELECT ws.week_no,
           SUM(ws.units_sold) AS units
    FROM weekly_sales ws
    INNER JOIN skus s ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)
SELECT week_no,
       units,
       SUM(units) OVER (ORDER BY week_no ASC) AS running_units
FROM weekly_sweets
ORDER BY week_no ASC;
-- Result:
-- week 33: 3539 | running_units:  3539
-- week 34: 4242 | running_units:  7781
-- week 35: 3452 | running_units: 11233
-- week 36: 4005 | running_units: 15238
-- week 37: 8276 | running_units: 23514
-- week 38: 9410 | running_units: 32924
-- week 39: 9093 | running_units: 42017
-- week 40: 7920 | running_units: 49937
