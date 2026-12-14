-- Each source keeps its original row size. The leads table deliberately allows
-- repeated IDs so we can measure the duplicates before we remove them.
CREATE TABLE leads (
    lead_id TEXT NOT NULL, created_date TEXT NOT NULL, channel TEXT NOT NULL,
    campaign TEXT, industry TEXT, employee_band TEXT NOT NULL, segment TEXT,
    region TEXT, is_mql INTEGER, mql_date TEXT, is_sql INTEGER, sql_date TEXT
) STRICT;

CREATE TABLE opportunities (
    opp_id TEXT PRIMARY KEY, lead_id TEXT UNIQUE NOT NULL,
    account_id TEXT UNIQUE, opp_created_date TEXT, close_date TEXT,
    stage TEXT, product TEXT, acv_eur INTEGER, lost_reason TEXT
) STRICT;

CREATE TABLE accounts (
    account_id TEXT PRIMARY KEY, industry TEXT, employee_band TEXT,
    segment TEXT, region TEXT, acquisition_channel TEXT,
    contract_start_date TEXT, acv_eur INTEGER, churn_date TEXT, status TEXT
) STRICT;

CREATE TABLE bookings (
    booking_id TEXT PRIMARY KEY, account_id TEXT NOT NULL, booking_date TEXT,
    event_date TEXT, event_type TEXT, city TEXT, attendees INTEGER,
    room_nights INTEGER, gmv_eur REAL, take_rate REAL, commission_eur REAL, status TEXT
) STRICT;

CREATE TABLE marketing_spend (
    month TEXT, channel TEXT, spend_eur INTEGER, PRIMARY KEY (month, channel)
) STRICT;

CREATE TABLE market_universe (
    industry TEXT, employee_band TEXT, companies_in_germany INTEGER,
    avg_annual_mice_spend_eur INTEGER, PRIMARY KEY (industry, employee_band)
) STRICT;
