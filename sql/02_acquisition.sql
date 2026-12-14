-- First question: how far has each lead progressed by the extract date?
-- The last two ratios below answer different questions. Open opportunities
-- stay in the funnel, but a win rate among closed deals leaves them out.
CREATE VIEW funnel AS
WITH counts AS (
    SELECT channel, count(*) AS leads, sum(is_mql) AS mqls, sum(is_sql) AS sqls,
           count(opp_id) AS opportunities, sum(closed) AS closed_deals, sum(won) AS wins
    FROM pipeline GROUP BY channel
    UNION ALL
    SELECT 'All channels', count(*), sum(is_mql), sum(is_sql), count(opp_id), sum(closed), sum(won)
    FROM pipeline
)
SELECT *, round(100.0*mqls/leads,2) AS lead_to_mql_pct,
       round(100.0*sqls/mqls,2) AS mql_to_sql_pct,
       round(100.0*opportunities/sqls,2) AS sql_to_opportunity_pct,
       round(100.0*wins/opportunities,2) AS opportunity_to_win_pct,
       round(100.0*wins/closed_deals,2) AS closed_win_pct,
       round(100.0*wins/leads,2) AS lead_to_win_pct
FROM counts ORDER BY leads DESC;

-- Second question: what happened in the same amount of time?
-- Start each clock on the day the lead arrived. Give every stage a deadline.
CREATE TABLE mature_leads AS
WITH cohort AS (
    SELECT p.*, date(created_date,'+180 days') AS deadline
    FROM pipeline p CROSS JOIN settings
    WHERE date(lead_year || '-12-31','+180 days') <= cutoff
)
SELECT *,
       CASE WHEN mql_date BETWEEN created_date AND deadline THEN 1 ELSE 0 END AS mql180,
       CASE WHEN sql_date BETWEEN created_date AND deadline THEN 1 ELSE 0 END AS sql180,
       CASE WHEN opp_created_date BETWEEN created_date AND deadline THEN 1 ELSE 0 END AS opp180,
       CASE WHEN won = 1 AND days_to_close BETWEEN 0 AND 180 THEN 1 ELSE 0 END AS win180,
       CASE WHEN won = 1 AND days_to_close BETWEEN 0 AND 180 THEN won_acv_eur ELSE 0 END AS acv180
FROM cohort;

-- Summarise spend before joining. Otherwise every lead can repeat a monthly bill.
CREATE VIEW acquisition AS
WITH counts AS (
    SELECT lead_year, channel, count(*) AS leads, sum(mql180) AS mqls,
           sum(sql180) AS sqls, sum(opp180) AS opportunities, sum(win180) AS wins,
           sum(acv180) AS acv_eur
    FROM mature_leads GROUP BY lead_year, channel
), costs AS (
    SELECT substr(month,1,4) AS lead_year, channel, sum(spend_eur) AS spend_eur
    FROM spend GROUP BY substr(month,1,4), channel
), joined AS (
    SELECT c.*, s.spend_eur FROM counts c LEFT JOIN costs s USING (lead_year,channel)
), totals AS (
    SELECT * FROM joined
    UNION ALL
    SELECT lead_year, 'All channels', sum(leads), sum(mqls), sum(sqls),
           sum(opportunities), sum(wins), sum(acv_eur), sum(spend_eur)
    FROM joined GROUP BY lead_year
)
SELECT *, round(100.0*wins/leads,2) AS conversion_pct,
       round(1.0*spend_eur/nullif(wins,0),2) AS cost_per_win_eur,
       round(1.0*acv_eur/nullif(spend_eur,0),2) AS value_per_euro,
       round(1.0*acv_eur/nullif(wins,0),2) AS mean_acv_eur
FROM totals ORDER BY lead_year, channel;

CREATE VIEW size_trends AS
SELECT lead_year, employee_band, count(*) AS leads, sum(mql180) AS mqls, sum(sql180) AS sqls,
       sum(opp180) AS opportunities, sum(win180) AS wins, sum(acv180) AS acv_eur,
       round(100.0*sum(win180)/count(*),2) AS conversion_pct
FROM mature_leads GROUP BY lead_year, employee_band
ORDER BY lead_year, CAST(employee_band AS INTEGER);

-- A channel can win more customers while losing its largest contracts.
-- Show the counts behind that change, even where nothing was won.
CREATE VIEW channel_size AS
SELECT channel, lead_year, employee_band, count(*) AS leads, sum(mql180) AS mqls,
       sum(sql180) AS sqls, sum(opp180) AS opportunities, sum(win180) AS wins,
       sum(acv180) AS acv_eur, round(100.0*sum(win180)/count(*),2) AS conversion_pct
FROM mature_leads GROUP BY channel, lead_year, employee_band
ORDER BY channel, lead_year, CAST(employee_band AS INTEGER);

-- Each opportunity has a single recorded reason. These are sales team labels.
CREATE VIEW losses AS
WITH reasons AS (
    SELECT channel, lost_reason, count(*) AS lost FROM pipeline
    WHERE stage = 'Closed Lost' GROUP BY channel, lost_reason
    UNION ALL
    SELECT 'All channels', lost_reason, count(*) FROM pipeline
    WHERE stage = 'Closed Lost' GROUP BY lost_reason
)
SELECT *, round(100.0*lost/sum(lost) OVER (PARTITION BY channel),2) AS share_of_losses_pct
FROM reasons ORDER BY channel, lost DESC, lost_reason;

-- One fair campaign per fair month in these two years. No invoice-level
-- breakdown exists, so check the one-to-one mapping before using monthly cost.
CREATE VIEW fairs AS
WITH campaigns AS (
    SELECT substr(created_date,1,7) AS month, campaign, count(*) AS leads,
           sum(opp180) AS opportunities, sum(win180) AS wins, sum(acv180) AS acv_eur
    FROM mature_leads WHERE channel = 'Trade Fair'
    GROUP BY substr(created_date,1,7), campaign
)
SELECT c.*, s.spend_eur, round(1.0*c.acv_eur/nullif(s.spend_eur,0),2) AS value_per_euro
FROM campaigns c LEFT JOIN spend s ON s.month = c.month AND s.channel = 'Trade Fair'
ORDER BY c.month;

-- Bring 2026 into view without comparing a half year to two full years.
-- Q1 leads have at least 90 days of history. H1 counts describe volume only.
CREATE VIEW early_signals AS
WITH pool AS (
    SELECT lead_year, channel, created_date, days_to_close, won,
           substr(created_date,6,2) <= '03' AS in_q1
    FROM pipeline WHERE substr(created_date,6,2) <= '06'
), counts AS (
    SELECT lead_year, channel, count(*) AS h1_leads, sum(in_q1) AS q1_leads,
           sum(CASE WHEN in_q1 AND won AND days_to_close BETWEEN 0 AND 90 THEN 1 ELSE 0 END) AS q1_wins_by_day90
    FROM pool GROUP BY lead_year, channel
), totals AS (
    SELECT * FROM counts
    UNION ALL SELECT lead_year, 'All channels', sum(h1_leads), sum(q1_leads), sum(q1_wins_by_day90)
    FROM counts GROUP BY lead_year
)
SELECT *, round(100.0*q1_wins_by_day90/nullif(q1_leads,0),2) AS q1_conversion_pct
FROM totals ORDER BY lead_year, channel;
