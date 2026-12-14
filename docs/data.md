# From the workbook to trustworthy numbers

[Overview](../README.md) · [Schema](../sql/00_schema.sql) · [Cleaning SQL](../sql/01_clean.sql) · [Audit results](../results/audit.csv)

The case supplies a fictional platform, a synthetic workbook and a planning question. The observation date is fixed at **30 June 2026**. Running the code later gives the same follow-up periods.

## What each file contains

The six files are tab-separated text exports of the workbook. The first line holds column names. Dates use `YYYY-MM-DD`, monthly spend uses `YYYY-MM`, and empty cells become SQL `NULL`. A blank means the source has no value for that field. Flags use 1 for yes and 0 for no. The export leaves out the company name and sales owner labels. The original identifiers let us follow records across files.

| File | Source rows | One row means | How it connects |
| --- | ---: | --- | --- |
| [Leads](../data/leads.tsv) | 6,044 | A recorded contact, including exact copies | `lead_id` after removing copies |
| [Opportunities](../data/opportunities.tsv) | 765 | A potential sale | `opp_id` identifies a deal, `lead_id` identifies its source |
| [Accounts](../data/accounts.tsv) | 203 | A company that subscribed | `account_id` on a won opportunity |
| [Bookings](../data/bookings.tsv) | 2,263 | A confirmed or cancelled reservation | `booking_id` identifies the reservation, `account_id` identifies its customer |
| [Marketing spend](../data/marketing_spend.tsv) | 187 | Spending for one channel in one month | `month` and `channel` together |
| [Market estimates](../data/market_universe.tsv) | 32 | An estimate for one German industry and company-size group | `industry` and `employee_band` together |

### Field guide

- **Leads.** `created_date` starts the lead clock. `channel` records the acquisition source and `campaign` gives the specific activity. `industry`, `employee_band`, `segment` and `region` describe the buyer. `is_mql` and `is_sql` indicate marketing and sales qualification. `mql_date` and `sql_date` record when those steps occurred.
- **Opportunities.** `opp_created_date` and `close_date` describe deal timing. `stage` is Open, Closed Won or Closed Lost. `product` identifies the offer. `acv_eur` is its annual subscription value in euros. `lost_reason` records the stated reason for losing a deal.
- **Accounts.** `acquisition_channel` records the origin. Industry, employee band, segment and region describe the customer. `contract_start_date` begins the subscription. `churn_date` is treated as the first day without the subscription. `status` describes the account at the cutoff. `acv_eur` is the account's annual contract amount.
- **Bookings.** `booking_date` is the reservation date and `event_date` is the planned event date. `event_type`, `city`, `attendees` and `room_nights` describe the event. `gmv_eur` is gross merchandise value, the full booking amount. `take_rate` is the platform's share written as a decimal. `commission_eur` is the recorded commission. `status` distinguishes confirmed and cancelled bookings.
- **Marketing spend.** `spend_eur` includes marketing and outbound sales development costs for the given month and channel. SDR stands for sales development representative, someone who approaches potential buyers.
- **Market estimates.** `companies_in_germany` estimates the firm count. `avg_annual_mice_spend_eur` estimates yearly spending per company on meetings, incentives, conferences and exhibitions. This is the buyer's event budget. MeetFlow receives only part of the spending that flows through its platform.

## How to avoid counting the same money twice

A lead can link to at most one opportunity in this exercise. Each won opportunity links to one account. Each account can make many bookings.

Consider the [customer from the overview](../README.md#follow-one-customer-through-the-analysis). It signed a €53,930 subscription and made 15 confirmed bookings during year one. Joining each booking onto the deal and adding up the subscription amount would report **€808,950** for one contract.

The code solves this by counting contracts in `pipeline`, summarising booking history once per account in `customer_usage` and joining those totals only at the level being compared. Marketing costs are summed by year and channel before joining to the matching lead totals. The market file joins after the customer and deal data are grouped by industry and size.

## Decisions made during cleaning

[![The four checks cover leads, contract values, booking records and missing data. Open the detailed checks in the appendix.](../presentation/slides/slide-03.jpg)](../presentation/README.md#appendix)

The original values stay in the source tables. Derived columns sit beside them so a reviewer can check every rule. The issue counts below can overlap.

| Finding | What the analysis does | Why it matters |
| --- | --- | --- |
| 110 extra copies of lead rows | Keep one copy of each identical row. A unique index rejects conflicting records with the same ID. | The funnel starts with 5,934 actual leads. |
| 178 missing lead industries | Recover five through linked accounts. Keep 173 as Unknown. | Unknown leads remain in company totals and channel comparisons. |
| Six zero or negative values on won deals | Use the linked account amount. | Annual value rises by €192,800 across all wins. |
| 14 deals closed before opening | Use the contract start as a substitute for two wins. Leave the 12 invalid loss dates empty and keep the losses. | The 12 still count as decided deals. A duration calculation needs a valid date. |
| 68 open opportunities | Include them in the funnel and leave them out of the decided win rate. | The choice of denominator changes the answer. |
| One missing monthly cost | Estimate August 2025 LinkedIn spend at €19,000. | There were 27 leads that month. Assuming free acquisition would flatter the channel. |
| Eight likely booking unit errors | Keep the raw amount, flag it and calculate a provisional amount in euros. | Using raw booking amounts could overstate gross value by €37,597,906.17. |
| Five bookings after churn and one on the churn date | Retain and flag them. Apply the active subscription rule only where the question requires it. | Their recorded commissions are €9,360.06 and €7,547.10 respectively. |
| 490 future event dates | Include bookings already placed in planning and usage measures. Exclude future events from historic activity. | 456 of those future events were confirmed. |
| 145 cancelled reservations | Exclude from confirmed activity. Verify each has zero commission. | Cancelled reservations would inflate use. |
| 141 spelling variants and four zero attendance entries | Standardise city spellings and treat zero headcounts as unknown in the derived fields. | This avoids splitting cities and distorting event sizes. |

### Three checks you can do by hand

**Contract amount.** Opportunity `O50003` lists zero. Its account `A20003` lists €12,810. The joined record retains `raw_acv_eur = 0` and sets `won_acv_eur = 12810`. After the six repairs, annual value across all 203 wins matches €6,523,630 in the account table.

**Booking units.** Booking `B300169` lists a gross value of 1,203,475, a 10% rate and €1,203.48 in commission. Dividing the gross figure by 100 gives €12,034.75. Its 10% commission rounds to €1,203.48. The SQL flags a row only when the original calculation fails and dividing by 100 restores agreement within half a cent. The recorded commission stays intact. The next check would be the invoice and currency unit.

**Missing spend.** The average LinkedIn cost from February through July 2025 is €19,016.67. Rounding to the nearest €100 gives €19,000. That brings LinkedIn's yearly cost to €229,300 and total 2025 spending to €1,356,000. A three-month average gives €19,733.33. Both approaches yield about €1.28 of annual contract value per euro for LinkedIn. Finance should replace the estimate with the invoice when available.

### Limits of the data

Industry recovery is easier for customers who signed, since only those leads have an account. There are 17 closed deals still missing an industry. That can affect industry win rates. The employee band and industry recorded in the source are treated as comparable across dates. Channel attribution gives all credit to a single source, even if several campaigns helped.

The renewal calculation assumes churn records are complete. A blank churn date means the account remains active through the cutoff. A customer needs an observed first anniversary to enter the renewal calculation.

## Review notes

AI assisted with the SQL, source searches and documentation. The analysis was checked against the case workbook and the original presentation, then extended with company-size comparisons by channel, equal-time 2026 results, fair-level costs, day-30 outreach and a comparison with the old budget shares.

An early version excluded bookings placed after churn. That removed recorded activity before the reason for the date conflict was known. The revised approach retains all six boundary and post-churn records, flags them for investigation and applies the active-contract condition to the monthly usage rate. None of the six falls inside the first contract year.

The [50 automated checks](../sql/06_checks.sql) cover the links between records, ordering of dates, stage counts, spending totals, commissions, eligibility windows and budget calculations. Some checks use fixed totals from this particular dataset. They detect changes to the supplied case. They cannot establish that a cost estimate, a future customer count or a causal explanation is correct.

[See all check results](../results/checks.csv) · [Rebuild the analysis](reproduce.md)
