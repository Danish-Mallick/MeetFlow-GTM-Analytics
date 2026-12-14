-- Start with every account, even one that never booked. Restrict confirmed
-- bookings in the JOIN to keep the zero-booking accounts in both denominators.
CREATE TABLE customer_usage AS
WITH windows AS (
    SELECT a.*, date(a.contract_start_date,'+1 year') AS anniversary,
           date(a.contract_start_date,'+89 days') <= cutoff AS eligible90,
           date(a.contract_start_date,'+1 year') <= cutoff AS eligible_year
    FROM accounts a CROSS JOIN settings
), usage AS (
    SELECT a.account_id,
           count(e.booking_id) FILTER (WHERE e.days_since_start BETWEEN 0 AND 29) AS bookings30,
           count(e.booking_id) FILTER (WHERE e.days_since_start BETWEEN 0 AND 89) AS bookings90,
           count(e.booking_id) AS year_bookings,
           round(coalesce(sum(e.commission_eur),0),2) AS year_commission
    FROM windows a
    LEFT JOIN events e ON e.account_id = a.account_id AND e.status = 'Confirmed'
                       AND e.booking_date >= a.contract_start_date AND e.booking_date < a.anniversary
    GROUP BY a.account_id
)
SELECT a.*, u.bookings30, u.bookings90,
       CASE WHEN a.eligible90 THEN u.bookings90 >= 2 END AS activated,
       CASE WHEN a.eligible_year THEN u.year_bookings END AS year_bookings,
       CASE WHEN a.eligible_year THEN u.year_commission END AS year_commission,
       CASE WHEN a.eligible_year THEN a.churn_date IS NULL OR a.churn_date > a.anniversary END AS renewed
FROM windows a JOIN usage u USING (account_id);

-- Bring both sides to one row per industry and size before joining to market
-- estimates. This keeps accounts with many bookings from dominating mean ACV.
CREATE VIEW segments AS
WITH sales AS (
    SELECT industry_group AS industry, employee_band, count(*) AS leads,
           sum(closed) AS closed_deals, sum(won) AS wins,
           round(avg(won_acv_eur),2) AS mean_acv_eur
    FROM pipeline GROUP BY industry_group, employee_band
), customers AS (
    SELECT industry, employee_band, sum(status = 'Active') AS active,
           sum(eligible_year) AS eligible, sum(renewed) AS renewals,
           round(avg(year_bookings),2) AS mean_first_year_bookings,
           round(avg(year_commission),2) AS mean_first_year_commission_eur
    FROM customer_usage GROUP BY industry, employee_band
)
SELECT m.industry, m.employee_band, s.leads, s.closed_deals, s.wins,
       round(100.0*s.wins/nullif(s.closed_deals,0),2) AS closed_win_pct, s.mean_acv_eur,
       c.mean_first_year_bookings, c.mean_first_year_commission_eur,
       coalesce(c.eligible,0) AS eligible, coalesce(c.renewals,0) AS renewals,
       round(100.0*c.renewals/nullif(c.eligible,0),2) AS renewal_pct,
       coalesce(c.active,0) AS active, m.companies_in_germany AS estimated_firms,
       round(100.0*coalesce(c.active,0)/m.companies_in_germany,2) AS penetration_pct,
       m.companies_in_germany - coalesce(c.active,0) AS firms_without_subscription
FROM market_universe m
LEFT JOIN sales s USING (industry,employee_band)
LEFT JOIN customers c USING (industry,employee_band)
ORDER BY wins DESC, industry, employee_band;

CREATE VIEW finance_channels AS
SELECT channel, count(*) AS leads, count(opp_id) AS opportunities, sum(closed) AS closed_deals,
       sum(won) AS wins, sum(coalesce(won_acv_eur,0)) AS acv_eur
FROM pipeline WHERE industry_group = 'Financial Services' AND employee_band = '1000-4999'
GROUP BY channel ORDER BY wins DESC, channel;

-- Use the opportunity creation year here. A deal can close in a later year.
-- Removing the largest win temporarily is a sensitivity check on the mean.
CREATE VIEW industries AS
SELECT substr(opp_created_date,1,4) AS opportunity_year, industry_group AS industry,
       count(*) AS opportunities, sum(closed) AS closed_deals, sum(won) AS wins,
       round(100.0*sum(won)/nullif(sum(closed),0),2) AS closed_win_pct,
       sum(won_acv_eur) AS acv_eur, round(avg(won_acv_eur),2) AS mean_acv_eur,
       max(won_acv_eur) AS largest_acv_eur,
       round(1.0*(sum(won_acv_eur)-max(won_acv_eur))/nullif(sum(won)-1,0),2) AS mean_without_largest_eur
FROM pipeline WHERE opp_created_date BETWEEN '2024-01-01' AND '2025-12-31'
GROUP BY opportunity_year, industry_group ORDER BY industry_group, opportunity_year;

CREATE VIEW regions AS
SELECT region, count(*) AS leads, count(opp_id) AS opportunities, sum(closed) AS closed_deals,
       sum(won) AS wins, round(100.0*sum(won)/nullif(sum(closed),0),2) AS closed_win_pct
FROM pipeline GROUP BY region ORDER BY wins DESC, region;

-- The first comparison uses 179 accounts. The second needs a full year and
-- uses 103. NULL for an unknown renewal keeps a new customer out of the rate.
CREATE VIEW day30 AS
SELECT CASE WHEN bookings30 = 0 THEN 'No bookings' ELSE 'At least one' END AS first_month,
       count(*) AS eligible, sum(activated) AS activated, sum(1-activated) AS missed_target,
       round(100.0*avg(activated),2) AS activation_pct,
       count(renewed) AS renewal_eligible, sum(renewed) AS renewals,
       round(100.0*avg(renewed),2) AS renewal_pct
FROM customer_usage WHERE eligible90 GROUP BY first_month ORDER BY first_month DESC;

CREATE VIEW renewal AS
WITH groups AS (
    SELECT CASE WHEN bookings90 = 0 THEN '0' WHEN bookings90 = 1 THEN '1' ELSE '2+' END AS bookings,
           renewed FROM customer_usage WHERE eligible_year
    UNION ALL SELECT '0-1', renewed FROM customer_usage WHERE eligible_year AND bookings90 < 2
    UNION ALL SELECT 'All', renewed FROM customer_usage WHERE eligible_year
)
SELECT bookings AS bookings_in_first_90_days, count(*) AS eligible, sum(renewed) AS renewed,
       count(*)-sum(renewed) AS did_not_renew, round(100.0*avg(renewed),2) AS renewal_pct
FROM groups GROUP BY bookings ORDER BY bookings;
