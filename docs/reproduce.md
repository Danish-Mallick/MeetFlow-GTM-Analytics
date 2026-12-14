# How to run the project and check the answers

[Overview](../README.md) · [Data dictionary](data.md)

## Read it without installing software

1. Download the project as a ZIP and extract it. Open the folder containing `README.md`.
2. Open `dashboard.html` in a browser. The report carries its own data. You can disconnect from the internet.
3. Choose 2024 or 2025 in the acquisition section. This changes the channel comparison. The renewal and timing sections always show all eligible history.
4. In the budget section, compare the proposed plan with the 2025 spending shares. Then choose each option capped at 18 referral wins. Notice how the customer counts converge.
5. For exact figures, open the [CSV tables](../results/). If a spreadsheet puts a whole row in one cell, import it as UTF-8 with a comma separator and a period for decimals. The six [source files](../data/) use tabs.

[![The original dashboard shows 2025 lead conversion and costs alongside customer activation and renewal. Open the performance slides.](../presentation/slides/slide-15.jpg)](../presentation/README.md#tracking-performance)

## Rebuild the database

Use [Node.js](https://nodejs.org/) 24. This project uses its built-in SQLite engine. Open a terminal in the folder containing `run.mjs`. On Windows, right-click the extracted folder and choose **Open in Terminal** if available.

```sh
node --version
node run.mjs
```

The first line prints the installed version. The second runs the project. A successful run on the supplied data reports the following.

```text
50 data and model checks passed.
Central plan: 96 customers, EUR 3241967.44 in annual contracts.
Open build/meetflow.sqlite to explore the tables and results.
```

The database is created locally. You can open it in a SQLite viewer, select the SQL editor, paste a query from this page and run it. The saved results and dashboard are also regenerated. The JavaScript in [run.mjs](../run.mjs) handles files and execution. SQL defines the measures, cleaning rules and forecast calculations.

### Verify the supplied results

```sh
node run.mjs --verify
```

Verification creates a separate temporary database and compares the rebuilt CSV files, budget chart and dashboard with the saved versions. It removes the temporary database afterwards. Run this command **before** rebuilding if you want to check the original download. A successful comparison ends with `The saved reports match this run.`

If the command reports a changed file, check which input or SQL rule moved the number. If it reports an unexpected column, compare the header with [the schema](../sql/00_schema.sql). A failed check displays the observed and expected values. The checks are tied to the June 2026 case snapshot.

## How to read the SQL

Start at the top. Each file uses objects created by the previous steps. A table holds rows. A view is a saved SQL query that returns a table when you ask for it.

| File | What to look for |
| --- | --- |
| [00_schema.sql](../sql/00_schema.sql) | The six source tables, column types and unique IDs |
| [01_clean.sql](../sql/01_clean.sql) | One row per lead in `pipeline`, booking checks in `events` and the missing spend estimate |
| [02_acquisition.sql](../sql/02_acquisition.sql) | Funnel counts, 180-day comparisons, losses, fair campaigns and early results for 2026 |
| [03_customers.sql](../sql/03_customers.sql) | Customer groups, market coverage, first-year bookings, activation and renewal |
| [04_timing.sql](../sql/04_timing.sql) | Every day of the calendar, active subscriptions, event mix and median booking gaps |
| [05_plan.sql](../sql/05_plan.sql) | Budget inputs, assumptions, the comparison plan, eight scenarios and five performance measures |
| [06_checks.sql](../sql/06_checks.sql) | Checks against known totals and business rules |

## Follow the customer in the README

The first query joins two tables that each contain at most one row for this account. It returns one outbound lead, a €53,930 contract, seven early bookings and a renewal flag of 1.

```sql
SELECT p.lead_id, p.channel, p.created_date, p.mql_date, p.sql_date,
       p.opp_id, p.opp_created_date, p.analysis_close_date,
       p.won_acv_eur, c.account_id, c.bookings90, c.renewed
FROM pipeline AS p
JOIN customer_usage AS c ON c.account_id = p.account_id
WHERE p.lead_id = 'L100291';
```

Now open the first two confirmed bookings for the same account. Booking `B300010` came first, but the event attached to `B300011` was scheduled sooner.

```sql
SELECT booking_id, booking_date, event_date, days_since_start, notice_days
FROM events
WHERE account_id = 'A20045' AND status = 'Confirmed'
ORDER BY booking_date, booking_id
LIMIT 2;
```

## Recreate a result from scratch

This query shows how the 180-day rule changes the count of hotel wins from 19 to 18. The customers who signed later still appear in the full funnel.

```sql
SELECT count(*) AS leads,
       sum(won) AS wins_seen_by_cutoff,
       sum(win180) AS wins_by_day_180,
       sum(acv180) AS annual_value_by_day_180
FROM mature_leads
WHERE lead_year = '2025' AND channel = 'Hotel Partner Referral';
```

To see how a single contract can change a trend, inspect the consulting rows with and without the largest deal in each year.

```sql
SELECT opportunity_year, wins, mean_acv_eur, largest_acv_eur,
       mean_without_largest_eur
FROM industries
WHERE industry = 'Consulting & Professional Services'
ORDER BY opportunity_year;
```

To check the two finance contracts behind the paid search result, use the individual lead records.

```sql
SELECT lead_id, industry_group, employee_band, won_acv_eur
FROM mature_leads
WHERE lead_year = '2024' AND channel = 'Paid Search'
  AND employee_band = '1000-4999' AND win180 = 1
ORDER BY lead_id;
```

## Test another budget

Make a working copy first. In [05_plan.sql](../sql/05_plan.sql), move €25,000 from Trade Fair to Webinar by changing 600000 to 575000 and 150000 to 175000 in the seven budget rows. Leave the overall budget at €1,500,000, then run `node run.mjs`. Compare the new CSV outputs or reopen the dashboard.

```sql
SELECT channel, allocation_eur, expected_wins, expected_acv_eur
FROM allocation
ORDER BY allocation_eur DESC;
```

The historical spending shares in the comparison plan are calculated from the source data. They let you compare each proposal with the same alternative. The written chapters describe the original amounts. Changing the SQL updates the calculation files, chart and dashboard.

## Where each answer is saved

| Topic | Tables |
| --- | --- |
| Quality | [Audit](../results/audit.csv) · [Checks](../results/checks.csv) |
| Acquisition | [Funnel](../results/funnel.csv) · [Channels](../results/acquisition.csv) · [Losses](../results/losses.csv) · [Fairs](../results/fairs.csv) · [2026 comparison](../results/early_signals.csv) |
| Buyers | [Company size](../results/size_trends.csv) · [Channel by size](../results/channel_size.csv) · [Segments](../results/segments.csv) · [Finance](../results/finance_channels.csv) · [Industries](../results/industries.csv) · [Regions](../results/regions.csv) |
| Events | [Activity by month](../results/seasonality.csv) · [Booking windows](../results/lead_times.csv) · [Commission mix](../results/event_mix.csv) |
| Customer success | [Day 30](../results/day30.csv) · [Renewal](../results/renewal.csv) |
| Plan | [Budget](../results/allocation.csv) · [Scenarios](../results/scenarios.csv) · [Scenario details](../results/scenario_detail.csv) · [Scorecard](../results/scorecard.csv) |

An “All channels” row already includes every channel. In the renewal file, the “0-1” row combines zero and one booking. Exclude these subtotal rows when adding the individual groups yourself.
