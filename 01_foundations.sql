-- ============================================================================
-- Part A — Task 3: Foundational Queries (01_foundations.sql)
-- Database: zepto_festive.db
-- ============================================================================

-- (a) WHERE — SKUs in the Pooja & Decor category
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
WHERE category = 'Pooja & Decor'
ORDER BY sku_id;
-- Returns 6 SKUs (sku_id 13, 14, 15, 16, 17, 18)

-- (b) DISTINCT — the list of categories
SELECT DISTINCT category
FROM skus
ORDER BY category;
-- Returns 4 categories: Dry Fruits & Gifting, Pooja & Decor, Snacks & Beverages, Sweets & Mithai

-- (c) ORDER BY + LIMIT — the 3 highest-priced SKUs
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
ORDER BY unit_price_inr DESC, sku_id ASC
LIMIT 3;
-- Returns:
-- 7  | Assorted Dry Fruit Box 1 kg | 990
-- 19 | Ghee 1 L                    | 640
-- 6  | Cashew Nuts 500 g           | 520

-- (d) IN — SKUs whose category is either Sweets & Mithai or Pooja & Decor
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
WHERE category IN ('Sweets & Mithai', 'Pooja & Decor')
ORDER BY sku_id;
-- Returns 12 SKUs (6 Sweets & Mithai + 6 Pooja & Decor)

-- (e) BETWEEN — SKUs priced from 100 to 300 INR inclusive
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
WHERE unit_price_inr BETWEEN 100 AND 300
ORDER BY sku_id;
-- Returns 9 SKUs (sku_id 2, 3, 4, 9, 12, 16, 17, 18, 20)

-- (f) LIKE with % — SKUs whose name contains Box
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
WHERE sku_name LIKE '%Box%'
ORDER BY sku_id;
-- Returns 2 SKUs:
-- 7  | Assorted Dry Fruit Box 1 kg
-- 21 | Millet Ladoo Gift Box 300 g

-- (g) IS NULL — SKUs with no confirmed lead_time_days
SELECT sku_id, sku_name, category, unit_price_inr, lead_time_days
FROM skus
WHERE lead_time_days IS NULL
ORDER BY sku_id;
-- Returns 1 SKU:
-- 21 | Millet Ladoo Gift Box 300 g | NULL

-- (h) A temporary column with an alias and ROUND — each SKU's name, price and ROUND(unit_price_inr * 0.18, 2) AS tax_amount
SELECT sku_name,
       unit_price_inr,
       ROUND(unit_price_inr * 0.18, 2) AS tax_amount
FROM skus
ORDER BY sku_id;
-- Returns all 21 SKUs with their 18% GST tax_amount rounded to 2 decimal places
