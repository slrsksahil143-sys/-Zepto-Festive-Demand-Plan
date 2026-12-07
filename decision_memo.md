# Headline
Five of eight Focus SKUs fall below the 0.80 cover-probability target, needing 2,117 weekly top-up units across weeks 89–92 (`Ghee 1 L`: 777, `Kaju Katli`: 535).

## Context
Category leads must decide weekly top-ups for weeks 89–92. Comparing committed weekly units vs planned weekly units, `Dry Fruits & Gifting` (6,090 vs 5,894) and `Snacks & Beverages` (10,250 vs 10,116) beat plan, while `Sweets & Mithai` (9,800 vs 10,290) and `Pooja & Decor` (7,030 vs 7,356) trail plan. Stock-outs hit 22.50% (18/80 SKU-weeks) in festive weeks vs 6.01% (101/1,680) in regular weeks.

## Insight
Versus the 0.80 cover-probability target, three Focus SKUs are Covered (`sku_id` 20: 0.94, `sku_id` 6: 0.84, `sku_id` 10: 0.82) and five need top-ups: `sku_id` 19 (0.26, +777), `sku_id` 1 (0.29, +535), `sku_id` 17 (0.47, +429), `sku_id` 11 (0.66, +249), and `sku_id` 13 (0.74, +127). Hold-back actuals (weeks 85–88) vs clean baselines (weeks 73–84) show low gaps (`-3.37%` Dry Fruits, `-2.77%` Pooja, `-1.15%` Snacks, `+2.12%` Sweets). No Focus SKU is marked `Review` on `shape_flag` (all eight read `OK`; max `mean_minus_median` is `52.67` on `sku_id` 19, `0.43*sd` vs `0.50*sd`), supporting `NORM.DIST`'s bell-curve assumption.

## Recommendation
- **Increase** orders by 777 units/week for `Ghee 1 L` and 535 for `Kaju Katli` (Sweets Lead, due `2026-10-15`).
- **Raise** orders by 429 units/week for `Incense Sticks` and 127 for `Diya Set` (Pooja Lead, due `2026-10-15`).
- **Add** 249 units/week for `Cola 2 L` and **keep** Covered SKUs (`sku_id` 20, 6, 10) unchanged (Snacks/Dry Fruits Leads, due `2026-10-15`).

## Limitations
1. **Censored stock-out demand:** Clean weeks (`stockout_days = 0`) leave 9–12 baseline weeks per SKU in weeks 77–88, but unfulfilled demand on stock-out days and operational stock-out drivers are unrecorded (**cause unknown**).
2. **Variance scaling and normality assumptions:** Setting `planned_sd = sd * category_uplift` and using `NORM.DIST` assumes linear variance scaling and Gaussian festive demand; external competitor pricing, weather, or promotions are absent (**cause unknown**).
3. **New-launch blindness (`sku_id 21`):** `Millet Ladoo Gift Box 300 g` (`sku_id 21`) has 0 sales rows (`sku_weeks = 0`), `NULL` lead time, and no committed order, so historical uplift cannot size its demand (**cause unknown**).
4. **Category-average uplift pooling:** Applying one category uplift (`1.4270`–`3.0651`) to all SKUs in a category ignores item-level cannibalisation (**cause unknown**).
