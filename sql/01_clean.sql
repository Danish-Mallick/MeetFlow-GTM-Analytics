-- Keep the observation date fixed. A rerun next year must give the same answer.
CREATE TABLE settings AS SELECT '2026-06-30' AS cutoff;

-- Remove only complete copies. The unique index stops the build if a repeated
-- ID has conflicting information. In that case we need a source decision.
CREATE TABLE distinct_leads AS SELECT DISTINCT * FROM leads;
CREATE UNIQUE INDEX one_lead ON distinct_leads(lead_id);

-- Keep corrections beside the original fields. There is one opportunity at most
-- per lead in this case. No booking rows belong in this join.
CREATE TABLE pipeline AS
WITH linked AS (
    SELECT l.*, substr(l.created_date, 1, 4) AS lead_year,
           coalesce(l.industry, a.industry, 'Unknown') AS industry_group,
           o.opp_id, o.opp_created_date, o.stage, o.lost_reason,
           o.account_id, o.product, o.close_date, o.acv_eur AS raw_acv_eur,
           CASE WHEN o.stage = 'Closed Won'
                THEN CASE WHEN o.acv_eur <= 0 THEN a.acv_eur ELSE o.acv_eur END
           END AS won_acv_eur,
           CASE WHEN o.close_date >= o.opp_created_date THEN o.close_date
                WHEN o.stage = 'Closed Won' AND o.close_date < o.opp_created_date
                THEN a.contract_start_date
           END AS analysis_close_date
    FROM distinct_leads l
    LEFT JOIN opportunities o ON o.lead_id = l.lead_id
    LEFT JOIN accounts a ON a.account_id = o.account_id AND o.stage = 'Closed Won'
)
SELECT *, CASE WHEN stage = 'Closed Won' THEN 1 ELSE 0 END AS won,
       CASE WHEN stage IN ('Closed Won','Closed Lost') THEN 1 ELSE 0 END AS closed,
       CAST(julianday(analysis_close_date) - julianday(created_date) AS INTEGER) AS days_to_close
FROM linked;
CREATE UNIQUE INDEX pipeline_lead ON pipeline(lead_id);

-- A missing line for a month with leads deserves a check. Only one such line
-- exists in this snapshot. The case uses the prior six months rounded to the nearest €100.
CREATE VIEW missing_spend AS
SELECT substr(l.created_date,1,7) AS month, l.channel, count(*) AS leads
FROM distinct_leads l
LEFT JOIN marketing_spend s
  ON s.month = substr(l.created_date,1,7) AND s.channel = l.channel
WHERE s.month IS NULL
GROUP BY substr(l.created_date,1,7), l.channel;

CREATE VIEW spend AS
SELECT month, channel, spend_eur, 0 AS estimated FROM marketing_spend
UNION ALL
SELECT '2025-08', 'LinkedIn Ads', 100 * round(avg(spend_eur) / 100.0), 1
FROM marketing_spend
WHERE channel = 'LinkedIn Ads' AND month BETWEEN '2025-02' AND '2025-07'
HAVING count(*) = 6 AND EXISTS (
    SELECT 1 FROM missing_spend WHERE month = '2025-08' AND channel = 'LinkedIn Ads'
);

-- A commission amount can differ from GMV times the rate by half a cent after
-- rounding. Flag a likely cents/euros error only if scaling restores agreement.
CREATE TABLE events AS
WITH checked AS (
    SELECT b.*, a.contract_start_date, a.churn_date,
           CAST(julianday(b.booking_date) - julianday(a.contract_start_date) AS INTEGER) AS days_since_start,
           CAST(julianday(b.event_date) - julianday(b.booking_date) AS INTEGER) AS notice_days,
           CASE WHEN b.status = 'Confirmed'
                     AND abs(b.commission_eur - b.gmv_eur * b.take_rate) > 0.005001
                     AND abs(b.commission_eur - b.gmv_eur * b.take_rate / 100) <= 0.005001
                THEN 1 ELSE 0 END AS suspect_units,
           CASE WHEN b.booking_date > a.churn_date THEN 'after churn'
                WHEN b.booking_date = a.churn_date THEN 'on churn date'
                ELSE 'before churn or still active' END AS booking_timing,
           CASE WHEN b.city IN ('Munich','Muenchen') THEN 'München'
                WHEN b.city IN ('Cologne','Koeln') THEN 'Köln'
                WHEN b.city IN ('Frankfurt','Frankfurt a.M.') THEN 'Frankfurt am Main'
                WHEN b.city = 'Duesseldorf' THEN 'Düsseldorf'
                ELSE b.city END AS city_standard,
           nullif(b.attendees,0) AS known_attendees
    FROM bookings b LEFT JOIN accounts a ON a.account_id = b.account_id
)
SELECT *, CASE WHEN suspect_units = 1 THEN gmv_eur / 100.0 ELSE gmv_eur END AS provisional_gmv_eur
FROM checked;
CREATE INDEX events_by_account ON events(account_id);

CREATE VIEW audit AS
SELECT 'Exact extra lead rows' AS issue, (SELECT count(*) FROM leads) - count(*) AS rows_affected,
       NULL AS impact_eur FROM distinct_leads
UNION ALL SELECT 'Missing industry before recovery', count(*), NULL FROM pipeline WHERE industry IS NULL
UNION ALL SELECT 'Missing industry after recovery', count(*), NULL FROM pipeline WHERE industry_group = 'Unknown'
UNION ALL SELECT 'Won ACV replaced from account', count(*), sum(won_acv_eur - raw_acv_eur)
          FROM pipeline WHERE won = 1 AND raw_acv_eur <= 0
UNION ALL SELECT 'Invalid close date on win', count(*), NULL FROM pipeline WHERE won = 1 AND close_date < opp_created_date
UNION ALL SELECT 'Invalid close date on loss', count(*), NULL FROM pipeline WHERE won = 0 AND close_date < opp_created_date
UNION ALL SELECT 'Possible GMV overstatement', count(*), round(sum(gmv_eur - provisional_gmv_eur),2)
          FROM events WHERE suspect_units = 1
UNION ALL SELECT 'Booked after churn', count(*), round(sum(commission_eur),2) FROM events WHERE booking_timing = 'after churn'
UNION ALL SELECT 'Booked on churn date', count(*), round(sum(commission_eur),2) FROM events WHERE booking_timing = 'on churn date'
UNION ALL SELECT 'Estimated spend row', count(*), sum(spend_eur) FROM spend WHERE estimated = 1
UNION ALL SELECT 'Open opportunities', count(*), NULL FROM pipeline WHERE stage = 'Open'
UNION ALL SELECT 'Future event dates', count(*), NULL FROM events, settings WHERE event_date > cutoff
UNION ALL SELECT 'Future confirmed events', count(*), NULL FROM events, settings WHERE event_date > cutoff AND status = 'Confirmed'
UNION ALL SELECT 'City aliases', count(*), NULL FROM events WHERE city <> city_standard
UNION ALL SELECT 'Zero attendees', count(*), NULL FROM events WHERE attendees = 0
UNION ALL SELECT 'Cancelled bookings', count(*), round(sum(commission_eur),2) FROM events WHERE status = 'Cancelled';
