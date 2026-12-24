# Senior Living Analytics Lakehouse with dbt

A dbt + DuckDB analytics lakehouse for **Sunrise Valley Senior Living**, a
fictional senior-living operator with six communities. It models occupancy,
move-ins/move-outs and staff turnover from fully synthetic data.

> All data in this repo is invented. Communities, residents and staff are
> generated locally with Python `faker` (fixed seed) — no real people,
> customers or employer data anywhere.

## Why

Senior-living operators live and die by three numbers: how full their
communities are (occupancy), how residents flow in and out, and whether
care staff stay (turnover). This project builds those KPIs the way a
production analytics team would: layered dbt models, tested at every layer,
with definitions written down.

## Architecture

```mermaid
flowchart LR
    A[scripts/generate_data.py<br/>faker, seed 42] --> B[seeds/<br/>communities, units,<br/>residents, move_events, staff]
    B --> C[staging<br/>stg_* views<br/>types + naming]
    C --> D[intermediate<br/>int_resident_stays<br/>int_staff_tenure]
    D --> E[marts<br/>dim_community, dim_date<br/>fct_occupancy_daily<br/>fct_move_events<br/>fct_staff_turnover]
    E --> F[Streamlit dashboard<br/>app/streamlit_app.py]
    E --> G[BI / ad-hoc SQL<br/>DuckDB file]
```

- **Staging** (`models/staging/`) — one view per source table: cast types,
  trim/lowercase text, empty strings to `NULL`. No business logic.
- **Intermediate** (`models/intermediate/`) — resident stays enriched with
  unit type/rate and length of stay; staff with tenure days/years/band.
- **Marts** (`models/marts/`) — BI-ready dimensions and facts, materialized
  as tables.

## Quick start

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt

python scripts/generate_data.py   # regenerate synthetic seeds + data/sample/
dbt build --profiles-dir .       # seeds + models + tests, into senior_living.duckdb
dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .
```

Optional dashboard:

```bash
pip install -r requirements-dashboard.txt
streamlit run app/streamlit_app.py
```

## Example output (synthetic data, seed 42)

| Metric | Value |
|---|---|
| Communities / units | 6 / 251 |
| Resident stays / move events | 468 / 710 (468 move-ins, 242 move-outs) |
| Staff records | 215 |
| `fct_occupancy_daily` rows | 4,386 (731 days × 6 communities) |
| Average occupancy, 2023–2024 | 93.3% |
| Occupancy 2023-01-01 → 2024-12-31 | 70.1% → 90.1% (average across communities) |
| Staff hires / terminations in window | 113 / 47 |
| Average monthly turnover rate | 1.43% |

`dbt build` result: **67 passed, 0 errors** — 5 seeds, 12 models
(7 views + 5 tables), 50 data tests.

## KPI definitions

- **Occupancy %** = occupied units ÷ total units × 100, per community per
  day. A unit is occupied on day *D* when `move_in_date <= D < move_out_date`
  (the move-out day itself is vacant), or the resident has not moved out.
- **Length of stay** = `move_out_date − move_in_date` in days; for current
  residents it is measured to the analysis end date (2024-12-31).
- **Turnover rate % (monthly)** = terminations in the month ÷ average
  headcount (mean of headcount at month start and month end) × 100.
- **Tenure band** = `under_1_year`, `1_to_3_years`, `over_3_years`, measured
  to termination date or the analysis end date.

## Tests

Generic tests (`unique`, `not_null`, `relationships`, `accepted_values`) on
keys and foreign keys in every layer, plus four singular tests in `tests/`:

- occupancy never exceeds capacity and stays within 0–100%
- move-out is always after move-in
- no two residents ever occupy the same unit at the same time
- termination is never before hire date

## Design decisions

- **DuckDB as the warehouse** — zero-cost, runs anywhere, real SQL. The same
  models port to Databricks/Snowflake with a profile change; only the date
  spine and a few functions are DuckDB-flavoured.
- **Seeds committed, raw data not** — the synthetic seed CSVs are small
  (~1,650 rows total) so `dbt build` works from a clean clone and in CI.
  `data/sample/` holds 10-row samples; anything generated to `data/raw/`
  is git-ignored.
- **Deterministic generation** — fixed seed and non-overlapping stays per
  unit by construction, so the occupancy test is meaningful rather than
  lucky.
- **Analysis window as dbt vars** — `analysis_start_date` /
  `analysis_end_date` in `dbt_project.yml` drive the date dimension,
  length-of-stay and tenure calculations from one place.

## What I'd do next

- Add a `fct_revenue_monthly` mart (occupied units × monthly rate) and a
  care-level occupancy breakdown.
- Publish `dbt docs` to GitHub Pages and add source-freshness checks.
- Add an incremental model variant for `fct_occupancy_daily` and compare
  build times as data grows.

## License

MIT — see [LICENSE](LICENSE).
