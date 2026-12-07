import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")


def clean_values(rows, sku_id, first_week, last_week):
    values = []
    for r in rows:
        if (
            r["sku_id"] == sku_id
            and first_week <= r["week_no"] <= last_week
            and r["stockout_days"] == 0
        ):
            values.append(r["units_sold"])
    return values


def mean_of(values):
    return sum(values) / len(values)


sku_ids = []
sku_to_category = {}
for r in rows:
    sid = r["sku_id"]
    if sid not in sku_to_category:
        sku_ids.append(sid)
        sku_to_category[sid] = r["category"]
sku_ids.sort()

sql_baseline_rows = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0 GROUP BY sku_id
""")
sql_baselines = {}
for r in sql_baseline_rows:
    sql_baselines[r["sku_id"]] = r["b"]

failures = 0
lines = []

for sid in sku_ids:
    clean_77_88 = clean_values(rows, sid, 77, 88)
    n_clean = len(clean_77_88)
    py_base = round(mean_of(clean_77_88), 2)
    sql_base = sql_baselines[sid]
    if py_base == sql_base:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(
        f"SKU {sid} | clean weeks {n_clean} | baseline {py_base} | SQL {sql_base} | {status}"
    )

season_totals = {}
season_stockouts = {}
for r in rows:
    s = r["season"]
    season_totals[s] = season_totals.get(s, 0) + 1
    if r["stockout_days"] > 0:
        season_stockouts[s] = season_stockouts.get(s, 0) + 1
    else:
        season_stockouts[s] = season_stockouts.get(s, 0)

task_4c_expected = {"Festive": 22.5, "Regular": 6.01}
for s in sorted(season_totals.keys()):
    inc_pct = round(season_stockouts[s] * 100.0 / season_totals[s], 2)
    if inc_pct == task_4c_expected[s]:
        pass
    else:
        failures += 1
    lines.append(f"{s} | stock-out incidence {inc_pct}%")

category_uplift_lists = {}
for sid in sku_ids:
    clean_pre = clean_values(rows, sid, 25, 36)
    clean_fest = clean_values(rows, sid, 37, 40)
    if len(clean_pre) >= 1 and len(clean_fest) >= 1:
        sku_u = mean_of(clean_fest) / mean_of(clean_pre)
        cat = sku_to_category[sid]
        if cat not in category_uplift_lists:
            category_uplift_lists[cat] = []
        category_uplift_lists[cat].append(sku_u)

sql_uplift_rows = fetch_rows("""
WITH bp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0 GROUP BY sku_id),
fp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0 GROUP BY sku_id)
SELECT s.category, AVG(fp.a / bp.a) AS u FROM skus s JOIN bp ON s.sku_id = bp.sku_id JOIN fp ON s.sku_id = fp.sku_id GROUP BY s.category
""")
sql_uplifts = {}
for r in sql_uplift_rows:
    sql_uplifts[r["category"]] = r["u"]

for cat in sorted(category_uplift_lists.keys()):
    py_u_raw = mean_of(category_uplift_lists[cat])
    sql_u_raw = sql_uplifts[cat]
    py_u_disp = round(py_u_raw, 4)
    sql_u_disp = round(sql_u_raw, 4)
    if abs(py_u_raw - sql_u_raw) >= 0.0001:
        status = "MISMATCH"
        failures += 1
    else:
        status = "OK"
    lines.append(f"{cat} | uplift {py_u_disp} | SQL {sql_u_disp} | {status}")

if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))
