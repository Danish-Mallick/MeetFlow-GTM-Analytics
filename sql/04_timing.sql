-- A customer active for half a month contributes about half a customer-month.
-- Start is inclusive. Churn is the first day without the subscription.
CREATE VIEW seasonality AS
WITH RECURSIVE calendar(day) AS (
    SELECT '2024-01-01'
    UNION ALL SELECT date(day,'+1 day') FROM calendar, settings WHERE day < cutoff
), exposure AS (
    SELECT substr(day,1,7) AS month, count(a.account_id) AS active_days,
           count(DISTINCT day) AS calendar_days
    FROM calendar LEFT JOIN accounts a ON a.contract_start_date <= day
               AND (a.churn_date IS NULL OR day < a.churn_date)
    GROUP BY substr(day,1,7)
), activity AS (
    SELECT substr(event_date,1,7) AS month, count(*) AS confirmed_events
    FROM events, settings
    WHERE status = 'Confirmed' AND event_date <= cutoff AND event_date >= contract_start_date
      AND (churn_date IS NULL OR event_date < churn_date)
    GROUP BY substr(event_date,1,7)
)
SELECT e.month, e.active_days, e.calendar_days,
       round(1.0*e.active_days/e.calendar_days,3) AS average_active_accounts,
       coalesce(a.confirmed_events,0) AS confirmed_events,
       round(100.0*coalesce(a.confirmed_events,0)*e.calendar_days/nullif(e.active_days,0),2)
           AS events_per_100
FROM exposure e LEFT JOIN activity a USING (month) ORDER BY month;

-- The gap is already known when a booking is placed, even for a future event.
-- For an even number of bookings the median averages both middle rows.
CREATE VIEW lead_times AS
WITH ranked AS (
    SELECT substr(booking_date,1,4) AS booking_year, event_type, notice_days,
           row_number() OVER (PARTITION BY substr(booking_date,1,4),event_type ORDER BY notice_days) AS position,
           count(*) OVER (PARTITION BY substr(booking_date,1,4),event_type) AS n
    FROM events, settings WHERE status = 'Confirmed' AND booking_date <= cutoff
)
SELECT booking_year, event_type, n AS bookings, avg(notice_days) AS median_days
FROM ranked WHERE position IN ((n+1)/2,(n+2)/2)
GROUP BY booking_year, event_type, n ORDER BY event_type, booking_year;

-- This measure includes all confirmed bookings with a past or current event
-- date, even if an account has since churned. Use recorded commission as sent.
CREATE VIEW event_mix AS
WITH totals AS (
    SELECT event_type, count(*) AS events, sum(commission_eur) AS commission
    FROM events, settings WHERE status = 'Confirmed' AND event_date <= cutoff GROUP BY event_type
)
SELECT event_type, events, round(100.0*events/sum(events) OVER (),2) AS event_share_pct,
       round(commission,2) AS commission_eur,
       round(100.0*commission/sum(commission) OVER (),2) AS commission_share_pct,
       round(commission/events,2) AS commission_per_event_eur
FROM totals ORDER BY events DESC;
