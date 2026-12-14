-- These seven amounts are proposed spending limits, entered by the analyst.
-- The queries estimate their consequences. They do not optimise an allocation.
CREATE TABLE budget (channel TEXT PRIMARY KEY, allocation_eur INTEGER CHECK(allocation_eur >= 0)) STRICT;
INSERT INTO budget VALUES
    ('Trade Fair',600000), ('Outbound SDR',275000), ('Organic / SEO',200000),
    ('Webinar',150000), ('LinkedIn Ads',140000), ('Paid Search',75000),
    ('Hotel Partner Referral',60000);

CREATE TABLE assumptions (scenario TEXT PRIMARY KEY, mix TEXT, first_year TEXT, last_year TEXT,
                          extra_efficiency REAL, max_referral_wins INTEGER) STRICT;
INSERT INTO assumptions VALUES
    ('Central','Proposed','2024','2025',0.50,NULL),
    ('2024 baseline','Proposed','2024','2024',0.50,NULL),
    ('2025 baseline','Proposed','2025','2025',0.50,NULL),
    ('25% efficiency','Proposed','2024','2025',0.25,NULL),
    ('75% efficiency','Proposed','2024','2025',0.75,NULL),
    ('18 referral wins','Proposed','2024','2025',0.50,18),
    ('2025 mix','2025 shares','2024','2025',0.50,NULL),
    ('2025 mix with cap','2025 shares','2024','2025',0.50,18);

-- What if we kept the old spending shares? Assign any spare whole euros to
-- the channels with the largest fractional remainders so the total is exact.
CREATE VIEW plans AS
WITH shares AS (
    SELECT channel, 1500000.0*spend_eur/sum(spend_eur) OVER () AS proposed
    FROM acquisition WHERE lead_year = '2025' AND channel <> 'All channels'
), ranked AS (
    SELECT channel, CAST(proposed AS INTEGER) AS euros,
           row_number() OVER (ORDER BY proposed-CAST(proposed AS INTEGER) DESC,channel) AS priority
    FROM shares
)
SELECT 'Proposed' AS mix, channel, allocation_eur FROM budget
UNION ALL
SELECT '2025 shares', channel, euros + (priority <= 1500000-sum(euros) OVER ()) FROM ranked;

-- Sum ACV and wins before dividing. This gives each win equal weight.
-- Forecast whole customers per channel, and round money only for display.
CREATE TABLE forecasts AS
WITH history AS (
    SELECT s.scenario, b.channel, b.allocation_eur, s.extra_efficiency, s.max_referral_wins,
           avg(h.spend_eur) AS annual_limit,
           sum(h.spend_eur)*1.0 / sum(h.wins) AS cost_per_win,
           sum(h.acv_eur)*1.0 / sum(h.wins) AS value_per_win
    FROM assumptions s JOIN plans b ON b.mix = s.mix
    JOIN acquisition h ON h.channel = b.channel AND h.lead_year BETWEEN s.first_year AND s.last_year
    GROUP BY s.scenario, b.channel
), effective AS (
    SELECT *, min(allocation_eur,annual_limit)
             + extra_efficiency*max(0,allocation_eur-annual_limit) AS effective_spend
    FROM history
), unbounded AS (
    SELECT *, CAST(effective_spend/cost_per_win AS INTEGER) AS model_wins FROM effective
), capped AS (
    SELECT *, CASE WHEN channel = 'Hotel Partner Referral' AND max_referral_wins IS NOT NULL
                   THEN min(model_wins,max_referral_wins) ELSE model_wins END AS expected_wins
    FROM unbounded
)
SELECT *, expected_wins*value_per_win AS expected_acv FROM capped;

CREATE VIEW allocation AS
SELECT f.channel, h.spend_eur AS spend_2025_eur, f.allocation_eur,
       round(100.0*f.allocation_eur/sum(f.allocation_eur) OVER (),2) AS budget_pct,
       round(f.annual_limit,2) AS historical_annual_spend_eur, f.effective_spend AS effective_spend_eur,
       round(f.cost_per_win,2) AS cost_per_win_eur, round(f.value_per_win,2) AS mean_acv_eur,
       f.expected_wins, round(f.expected_acv,2) AS expected_acv_eur
FROM forecasts f JOIN acquisition h ON h.channel = f.channel AND h.lead_year = '2025'
WHERE f.scenario = 'Central' ORDER BY f.allocation_eur DESC;

CREATE VIEW scenarios AS
SELECT scenario, mix, sum(allocation_eur) AS total_budget_eur, f.extra_efficiency, f.max_referral_wins,
       sum(expected_wins) AS expected_wins, round(sum(expected_acv),2) AS expected_acv_eur
FROM forecasts f JOIN assumptions USING (scenario) GROUP BY scenario ORDER BY expected_wins, scenario;

CREATE VIEW scenario_detail AS
SELECT scenario, channel, allocation_eur, expected_wins, round(expected_acv,2) AS expected_acv_eur
FROM forecasts ORDER BY scenario, allocation_eur DESC, channel;

CREATE VIEW scorecard AS
SELECT 'Lead conversion' AS metric, conversion_pct AS value, '%' AS unit,
       'Head of Marketing' AS owner, 'Monthly' AS review FROM acquisition
WHERE lead_year = '2025' AND channel = 'All channels'
UNION ALL SELECT 'Acquisition cost', cost_per_win_eur, 'EUR per win', 'Head of Marketing', 'Quarterly'
FROM acquisition WHERE lead_year = '2025' AND channel = 'All channels'
UNION ALL SELECT 'Annual subscription value per euro', value_per_euro, 'EUR per EUR', 'Commercial lead', 'Quarterly'
FROM acquisition WHERE lead_year = '2025' AND channel = 'All channels'
UNION ALL SELECT '90-day activation', round(100.0*avg(activated),2), '%', 'Head of Customer Success','Monthly'
FROM customer_usage
UNION ALL SELECT 'First renewal', round(100.0*avg(renewed),2), '%', 'Head of Customer Success','Monthly'
FROM customer_usage;
