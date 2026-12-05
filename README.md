# ev-sql-analysis
# EV Market Analysis in SQL (Washington State)

## Goal
Answer 10 business questions about electric vehicle adoption in Washington
State using SQL, working from the raw data with all cleaning done in the queries.

## Data
Washington State Electric Vehicle Population dataset (data.wa.gov),
304,258 registrations. Imported unchanged into SQLite as table `ev_data`.
The dataset is not included here because of its size; download it from
the source and import it with DB Browser for SQLite.

## Tools
SQLite, DB Browser for SQLite

## SQL Skills Used
Aggregation (`GROUP BY`, `HAVING`), subqueries, CTEs, window functions
(`LAG`, `ROW_NUMBER`), `CASE WHEN`, `NULLIF`

## Questions Answered
All queries are in [queries.sql](queries.sql).

1. BEV vs PHEV split
2. Top 10 makes by registrations
3. Market share of each top make
4. Registrations per model year
5. Average range by make (zeros treated as missing)
6. Top 10 counties and their share of the total
7. Year-over-year growth in registrations
8. Range data coverage by model year
9. Best-selling model within each top-5 make
10. Top cities within King County

## Key Findings
## Sample Results

**Q2: Top 10 makes by registrations**
![Q2 top makes](images/q2_top_makes.png)

**Q7: Year-over-year growth in registrations**
![Q7 year-over-year growth](images/q7_yoy_growth.png)

**Q9: Best-selling model within each top-5 make**
![Q9 top models](images/q9_top_models.png)

- Tesla holds 40.76% of all registrations (124,009 vehicles); its Model Y
  alone accounts for 68,034.
- King County holds 47.85% of vehicles with a known county (145,585).
  Seattle (45,912) and Bellevue (14,520) lead within it.
- Registrations by model year peaked in 2023 (61,745, up 105.4% on 2022)
  and fell 19.8% in 2024 and 25.7% in 2025.
- Electric range is recorded for 99.4% of 2020 vehicles but only 24.8% of
  2021 vehicles, so range comparisons apply to older models.

## Data Notes
- Zero values in `Electric Range` mean "not recorded", so queries convert
  them to NULL with `NULLIF`.
- 31 rows have no county and are excluded from the county queries.
- Model years 2026 and 2027 are incomplete, so the growth query stops at 2025.
