# Zepto Festive Demand Plan — SQL, Python & Spreadsheet Stocking-Risk Review

An end-to-end 88-week sales diagnostic and 4-week festive demand plan (weeks 89–92) across 21 SKUs (20 active SKUs with sales history plus 1 new launch) in four festive categories: `Dry Fruits & Gifting`, `Pooja & Decor`, `Snacks & Beverages`, and `Sweets & Mithai`.

## Repository Contents

All deliverables across Parts A, B, and C live on the `main` branch:

### Part A — SQL: Baseline, Festive Uplift & Plan Table (40 Marks)
- `generate_data.py` — Deterministic database generator (`random.Random(2026)`).
- `zepto_festive.db` — SQLite database holding `skus` (21 rows), `calendar_weeks` (92 rows: 8 `Festive`, 84 `Regular`), `weekly_sales` (1,760 rows), and `committed_orders` (20 rows).
- `verify.sql` — Row counts for all four tables and `GROUP BY season` split recorded as comments at the top of the file.
- `01_foundations.sql` — Foundational queries `(a)` through `(h)` (`WHERE`, `DISTINCT`, `ORDER BY + LIMIT 3`, `IN`, `BETWEEN 100 AND 300`, `LIKE '%Box%'`, `IS NULL`, and `ROUND(unit_price_inr * 0.18, 2) AS tax_amount`).
- `02_aggregation_joins.sql` — Category totals with `HAVING SUM(units_sold) > 300000`, `LEFT JOIN` surfacing `sku_id 21` with `sku_weeks = 0`, and two-CTE seasonal stock-out incidence (`Festive 22.50%` vs `Regular 6.01%`).
- `03_ranking_windows.sql` — Focus List (`ROW_NUMBER() OVER (PARTITION BY category ORDER BY festive_units DESC)` filtered to `<= 2`, returning the 8 Focus SKUs) and `Sweets & Mithai` running total across weeks 33–40 (ending at `49,937`).
- `04_plan.sql` — Five-CTE plan table exported to `sku_plan.csv`, Focus List clean weeks (77–88) exported to `focus_weeks.csv`, and all-weeks uplift comparison (`2.0073`, `2.8552`, `1.3723`, `2.2939` vs clean-week `2.0771`, `3.0651`, `1.4270`, `2.4028`).
- `05_holdback.sql` — Hold-back accuracy check comparing weeks 85–88 all-row actuals against weeks 73–84 clean baselines (`-3.37%`, `-2.77%`, `-1.15%`, `+2.12%`).
- `06_index.sql` — `EXPLAIN QUERY PLAN` before (`SCAN weekly_sales`) and after (`SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)`) creating `idx_ws_sku`.
- **Unmodified CSV Exports:**
  - `sku_plan.csv` (20 rows, 8 columns)
  - `focus_weeks.csv` (92 rows, 5 columns)

### Part B — Python: Independent Cross-Check (25 Marks)
- `cross_check.py` — Independent Python verification using `fetch_rows`, `clean_values`, and `mean_of` with plain loops, lists, and dictionaries.
- `python_check_output.txt` — Exact output of `python3 cross_check.py > python_check_output.txt` ending with `ALL CHECKS PASSED`.

### Part C — Spreadsheet Stocking-Risk Review & Decision Memo (35 Marks)
- `zepto_festive_risk_review.xlsx` — Excel workbook containing:
  - `Plan` (20 unmodified rows from `sku_plan.csv`)
  - `Focus Weeks` (92 unmodified rows from `focus_weeks.csv`)
  - `Category View` (Pivot summary comparing planned vs committed totals per category, plus `gap` and `gap_pct`)
  - `Focus Stats` (all 8 Focus SKUs with working formulas, `$-anchored` `VLOOKUP` calls, `NORM.DIST` cover probabilities with conditional formatting fills, `status`, `full_cover_level`, `topup_units` totaling `2,117`, `shape_flag` reading `OK` for all 8 SKUs, and `Matches Part A?` reading `Yes` for all 8 SKUs)
- `docs/decision_memo.md` — Executive decision memo (`Headline`, `Context`, `Insight`, and `Recommendation` within 250 words, followed by `Limitations`).
- `ai_log.md` — Structured AI prompt (`Task`, `Context`, `Constraints`, `Format`), concrete first-draft problems and prompt fixes, and the 6-field validation note.
