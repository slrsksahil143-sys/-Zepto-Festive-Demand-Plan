# Zepto Festive Demand Plan — AI-Assisted Workflow & Validation Log (`ai_log.md`)

## 1. Exact Structured Prompt (Task, Context, Constraints, Format)

Below is the final structured prompt used with the AI chat assistant to draft the prose of `docs/decision_memo.md` from our already-verified SQL, Python cross-check, and spreadsheet outputs (requesting writing only, with zero recomputation):

```text
Task:
Draft a concise one-page executive decision memo for Zepto's four category leads summarizing our Festive Demand Plan and Stocking-Risk Review for upcoming festive weeks 89–92. Keep the Headline, Context, Insight, and Recommendation sections combined to strictly 250 words or fewer, followed by a separate Limitations section. Use ONLY the verified numbers pasted in the Context table below—never calculate, round, estimate, or recompute any numbers.

Context:
- Situation: Zepto's festive season (weeks 89–92) starts next week. Category leads have already committed weekly supplier purchase quantities across 20 active SKUs in 4 categories (`Dry Fruits & Gifting`, `Pooja & Decor`, `Snacks & Beverages`, `Sweets & Mithai`) and must decide before week 89 which commitments are safe (`Covered`, cover probability >= 0.80) and which require immediate supplier top-ups (`Top-up needed`, cover probability < 0.80).
- Data Source & Definitions: Simulated SQLite database `zepto_festive.db` (`skus` = 21 rows, `calendar_weeks` = 92 rows [8 Festive, 84 Regular], `weekly_sales` = 1,760 rows across weeks 1–88, `committed_orders` = 20 rows). A clean week has `stockout_days = 0`. `baseline_units` = average `units_sold` over clean weeks in weeks 77–88. SKU uplift = clean average in weeks 37–40 divided by clean average in weeks 25–36. `category_uplift` = plain average of SKU uplifts in that category. `planned_weekly_units = ROUND(baseline_units * category_uplift, 0)`.
- Verified Summary Numbers (Do Not Recompute):
  * Stock-out incidence (`02_aggregation_joins.sql` & `cross_check.py`): Festive weeks (weeks 37–40) = 18 of 80 SKU-weeks (`22.50%`); Regular weeks = 101 of 1,680 SKU-weeks (`6.01%`).
  * Category Uplift (Clean weeks vs All weeks from `04_plan.sql` & `cross_check.py`):
    - `Dry Fruits & Gifting`: clean = `2.0771` vs all-weeks = `2.0073`
    - `Pooja & Decor`: clean = `3.0651` vs all-weeks = `2.8552`
    - `Snacks & Beverages`: clean = `1.4270` vs all-weeks = `1.3723`
    - `Sweets & Mithai`: clean = `2.4028` vs all-weeks = `2.2939`
  * Category View Totals (`Category View` pivot in `zepto_festive_risk_review.xlsx`, comparing `committed_weekly_units` vs `planned_weekly_units`):
    - `Dry Fruits & Gifting`: Planned = `5,894` | Committed = `6,090` | Gap (`committed - planned`) = `+196` (`+3.33%`)
    - `Pooja & Decor`: Planned = `7,356` | Committed = `7,030` | Gap = `-326` (`-4.43%`)
    - `Snacks & Beverages`: Planned = `10,116` | Committed = `10,250` | Gap = `+134` (`+1.32%`)
    - `Sweets & Mithai`: Planned = `10,290` | Committed = `9,800` | Gap = `-490` (`-4.76%`)
    - Grand Total (20 SKUs): Planned = `33,656` | Committed = `33,170` | Gap = `-486` (`-1.44%`)
  * Hold-Back Check (`05_holdback.sql`, weeks 85–88 all-row actuals vs weeks 73–84 clean baseline):
    - `Dry Fruits & Gifting` (5 SKUs): `avg_gap_pct = -3.37%`
    - `Pooja & Decor` (6 SKUs): `avg_gap_pct = -2.77%`
    - `Snacks & Beverages` (4 SKUs): `avg_gap_pct = -1.15%`
    - `Sweets & Mithai` (5 SKUs): `avg_gap_pct = +2.12%`
  * Focus Stats (8 Focus-List SKUs — top 2 per category by weeks 37–40 units, from `Focus Stats` in `zepto_festive_risk_review.xlsx`):
    - `sku_id 1` (`Kaju Katli 250 g`, `Sweets & Mithai`): `n_weeks = 12`, `baseline_mean = 1005.58`, `median = 1006.00`, `mean_minus_median = -0.42`, `sd = 87.19`, `planned = 2416`, `committed = 2300`, `planned_sd = 209.51`, `cover_probability = 0.2899` (`0.29`), `status = Top-up needed`, `full_cover_level = 2835.01`, `topup_units = 535`, `shape_flag = OK`.
    - `sku_id 6` (`Cashew Nuts 500 g`, `Dry Fruits & Gifting`): `n_weeks = 12`, `baseline_mean = 667.75`, `median = 666.00`, `mean_minus_median = 1.75`, `sd = 54.88`, `planned = 1387`, `committed = 1500`, `planned_sd = 113.98`, `cover_probability = 0.8393` (`0.84`), `status = Covered`, `full_cover_level = 1614.96`, `topup_units = 0`, `shape_flag = OK`.
    - `sku_id 10` (`Potato Chips Family Pack`, `Snacks & Beverages`): `n_weeks = 12`, `baseline_mean = 2385.42`, `median = 2374.50`, `mean_minus_median = 10.92`, `sd = 224.51`, `planned = 3404`, `committed = 3700`, `planned_sd = 320.38`, `cover_probability = 0.8222` (`0.82`), `status = Covered`, `full_cover_level = 4044.75`, `topup_units = 0`, `shape_flag = OK`.
    - `sku_id 11` (`Cola 2 L`, `Snacks & Beverages`): `n_weeks = 11`, `baseline_mean = 1986.18`, `median = 2026.00`, `mean_minus_median = -39.82`, `sd = 110.47`, `planned = 2834`, `committed = 2900`, `planned_sd = 157.64`, `cover_probability = 0.6623` (`0.66`), `status = Top-up needed`, `full_cover_level = 3149.28`, `topup_units = 249`, `shape_flag = OK`.
    - `sku_id 13` (`Diya Set (12 pcs)`, `Pooja & Decor`): `n_weeks = 10`, `baseline_mean = 414.20`, `median = 424.00`, `mean_minus_median = -9.80`, `sd = 30.44`, `planned = 1270`, `committed = 1330`, `planned_sd = 93.29`, `cover_probability = 0.7399` (`0.74`), `status = Top-up needed`, `full_cover_level = 1456.58`, `topup_units = 127`, `shape_flag = OK`.
    - `sku_id 17` (`Incense Sticks (6 packs)`, `Pooja & Decor`): `n_weeks = 11`, `baseline_mean = 1048.82`, `median = 1047.00`, `mean_minus_median = 1.82`, `sd = 67.45`, `planned = 3215`, `committed = 3200`, `planned_sd = 206.75`, `cover_probability = 0.4711` (`0.47`), `status = Top-up needed`, `full_cover_level = 3628.50`, `topup_units = 429`, `shape_flag = OK`.
    - `sku_id 19` (`Ghee 1 L`, `Sweets & Mithai`): `n_weeks = 12`, `baseline_mean = 1368.67`, `median = 1316.00`, `mean_minus_median = 52.67` (`0.43 * sd`), `sd = 122.27`, `planned = 3289`, `committed = 3100`, `planned_sd = 293.80`, `cover_probability = 0.2600` (`0.26`), `status = Top-up needed`, `full_cover_level = 3876.60`, `topup_units = 777`, `shape_flag = OK`.
    - `sku_id 20` (`Dates 500 g`, `Dry Fruits & Gifting`): `n_weeks = 12`, `baseline_mean = 819.92`, `median = 826.00`, `mean_minus_median = -6.08`, `sd = 61.04`, `planned = 1703`, `committed = 1900`, `planned_sd = 126.78`, `cover_probability = 0.9399` (`0.94`), `status = Covered`, `full_cover_level = 1956.57`, `topup_units = 0`, `shape_flag = OK`.
    - Summary across Focus SKUs: 3 Covered (`sku_id` 20, 6, 10), 5 Top-up needed (`sku_id` 19, 1, 17, 11, 13), total top-up units = `2,117` (`777 + 535 + 429 + 249 + 127`). All 8 SKUs have `shape_flag = OK` (0 marked `Review`).
  * New Launch SKU (`sku_id 21`): `Millet Ladoo Gift Box 300 g` (`Sweets & Mithai`, price 340 INR) has `lead_time_days = NULL`, `0` sales rows (`sku_weeks = 0`), and no row in `committed_orders`.

Constraints:
1. Keep the combined word count of `# Headline`, `## Context`, `## Insight`, and `## Recommendation` strictly at or below 250 words.
2. Name the explicit benchmark of every comparison (e.g., `committed weekly units vs planned weekly units`, `cover_probability vs the 0.80 threshold`, `festive stock-out incidence 22.50% vs regular 6.01%`, `hold-back actuals in weeks 85–88 vs clean baselines in weeks 73–84`, `mean_minus_median = 52.67 [0.43 * sd] vs the 0.50 * sd shape_flag threshold`).
3. Explicitly state in `## Insight` that NO Focus SKU is marked `Review` on `shape_flag` (all 8 read `OK`), rather than inventing a skewness story.
4. Where an underlying cause is not recorded in `zepto_festive.db`, explicitly write the exact phrase "cause unknown" rather than inventing one.
5. Never use hype words ("skyrocketing", "massive", "catastrophic", "explosive", "game-changing").
6. Every recommendation item must start with an action verb (`Increase`, `Raise`, `Add`) and include an owner role and a due date.
7. Include at least three distinct limitations in `## Limitations`.

Format:
Markdown file with these exact five section headers:
- `# Headline`
- `## Context`
- `## Insight`
- `## Recommendation`
- `## Limitations`
```

---

## 2. Concrete Problems in the AI's First Draft & Prompt Changes That Fixed Them

When we ran an initial prompt before adding the strict constraints above, the AI's first draft contained three concrete defects that we fixed by updating the prompt:

| # | Concrete Problem in AI's First Draft | Excerpt from AI's First Draft | Prompt Change That Fixed It | Final Verified Text in `docs/decision_memo.md` |
| :- | :--- | :--- | :--- | :--- |
| **1** | **Invented a Skewness Story on `Ghee 1 L` & Fabricated Stock-Out Causes** | *"Ghee 1 L shows right-skewed demand spikes caused by bulk corporate gifting orders and supplier packaging bottlenecks during Diwali, making the normal distribution questionable."* | Added **Constraint 3** (*"Explicitly state in `## Insight` that NO Focus SKU is marked `Review` on `shape_flag` (all 8 read `OK`), rather than inventing a skewness story"*) and **Constraint 4** (*"Where an underlying cause is not recorded in `zepto_festive.db`, explicitly write 'cause unknown' rather than inventing one"*). | *"No Focus SKU is marked `Review` on `shape_flag` (all eight read `OK`; max `mean_minus_median` is `52.67` on `sku_id` 19, `0.43*sd` vs `0.50*sd`), supporting `NORM.DIST`'s bell-curve assumption."* and *"...operational stock-out drivers are unrecorded (**cause unknown**)."* |
| **2** | **Vague Comparisons Without Naming the Benchmark** | *"Dry Fruits & Gifting is over-ordered at 6,090 units while Sweets & Mithai is dangerously low at 9,800 units, and Ghee 1 L has a low probability of 0.26."* | Added **Constraint 2**: *"Name the explicit benchmark of every comparison (e.g., `committed weekly units vs planned weekly units`, `cover_probability vs the 0.80 threshold`, `festive stock-out incidence 22.50% vs regular 6.01%`, `hold-back actuals in weeks 85–88 vs clean baselines in weeks 73–84`)."* | *"Comparing committed weekly units vs planned weekly units, `Dry Fruits & Gifting` (6,090 vs 5,894) and `Snacks & Beverages` (10,250 vs 10,116) beat plan, while `Sweets & Mithai` (9,800 vs 10,290) and `Pooja & Decor` (7,030 vs 7,356) trail plan... Versus the 0.80 cover-probability target..."* |
| **3** | **Hype Words & Exceeded the 250-Word Limit on the First Four Sections** | *"Festive demand is skyrocketing by massive multiples across Pooja & Decor, creating a catastrophic stock-out risk..."* (Initial draft ran 340 words across the first four sections.) | Added **Constraint 1** (*"Keep the combined word count of `# Headline`, `## Context`, `## Insight`, and `## Recommendation` strictly at or below 250 words"*) and **Constraint 5** (*"Never use hype words ('skyrocketing', 'massive', 'catastrophic', ...)"*). | Trimmed all four opening sections to **240 body words** (**247 raw whitespace tokens** including Markdown headers/bullets) with zero hype words. |

---

## 3. Validation Note

- **Title:** Validation Note — Zepto Festive Demand Plan & Stocking-Risk Decision Memo (`docs/decision_memo.md`)
- **Sources:**
  - `zepto_festive.db` (generated deterministically by `generate_data.py` with `random.Random(2026)`)
  - SQL scripts: `verify.sql`, `01_foundations.sql`, `02_aggregation_joins.sql`, `03_ranking_windows.sql`, `04_plan.sql`, `05_holdback.sql`, `06_index.sql`
  - Unmodified CSV exports: `sku_plan.csv` (20 rows), `focus_weeks.csv` (92 rows)
  - Independent Python cross-check: `cross_check.py` and `python_check_output.txt` (`ALL CHECKS PASSED`)
  - Spreadsheet workbook: `zepto_festive_risk_review.xlsx` (`Plan`, `Focus Weeks`, `Category View`, `Focus Stats`)
- **AI Usage:** Used an AI chat assistant solely to draft and tighten the text of `docs/decision_memo.md` (`Context`, `Insight`, and `Recommendation`) from a table of pre-verified SQL, Python, and spreadsheet numbers. No calculations or aggregations were delegated to the AI.
- **Manual Checks Actually Performed:**
  1. **Reconciled Part A SQL against Part B Python (`python_check_output.txt`):** Verified 0 failures across all 20 SKU clean-week baselines (weeks 77–88), both seasonal stock-out incidences (`Festive 22.5%`, `Regular 6.01%`), and all 4 clean-week category uplifts (`Dry Fruits & Gifting 2.0771`, `Pooja & Decor 3.0651`, `Snacks & Beverages 1.4270`, `Sweets & Mithai 2.4028`).
  2. **Reconciled Part C Spreadsheet (`zepto_festive_risk_review.xlsx`) against Part A (`sku_plan.csv`):** Verified that `Matches Part A?` reads `Yes` for all 8 Focus SKUs, Category View sums match (`5,894 vs 6,090`, `7,356 vs 7,030`, `10,116 vs 10,250`, `10,290 vs 9,800`), `cover_probability` matches checkpoints (`sku_id 19 = 0.2600`, `sku_id 20 = 0.9399`, `sku_id 17 = 0.4711`), `topup_units` sum to `2,117` (`777 + 535 + 429 + 249 + 127`), and `shape_flag` reads `OK` on all 8 Focus SKUs.
  3. **Audited Word Count, Benchmarks, and Causal Language:** Confirmed the first four sections of `docs/decision_memo.md` total 240 words (247 raw tokens including Markdown symbols, strictly `<= 250` words), every comparison names its benchmark, zero hype words appear, and unrecorded causes are explicitly marked `"cause unknown"`.
- **Changes Made:** Removed fabricated Diwali bulk-gifting and supplier-bottleneck explanations and replaced them with `"cause unknown"`; corrected the `shape_flag` discussion to state plainly that no SKU is marked `Review` (`max mean_minus_median = 52.67` on `sku_id 19`, `0.43 * sd < 0.50 * sd`); added explicit benchmark labels to every comparison; removed hype adjectives; and condensed the first four sections to 240 words.
- **Analysis Limits:** Clean-week filtering removes stock-out weeks (`stockout_days > 0`), leaving 9 to 12 baseline observations per SKU in weeks 77–88 without observing true uncensored demand on stock-out days (**cause unknown**); `planned_sd = sd * category_uplift` and `NORM.DIST` assume linear variance scaling and normal demand distributions; category-average uplift pools all SKUs within a category; and new launch `sku_id 21` (`Millet Ladoo Gift Box 300 g`) has zero sales history (`sku_weeks = 0`) and `NULL` lead time.
