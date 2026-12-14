# When customers book, hold events and renew

[Overview](../README.md) · [Event timing SQL](../sql/04_timing.sql) · [Customer activity SQL](../sql/03_customers.sql)

A customer can reserve a venue in May and hold the event in October. May tells us when the customer used the platform. October tells us when the venue needs capacity. The contract start date tells us how quickly the customer started using the service.

[![The monthly event rate peaks in autumn in both 2024 and 2025. The 2026 series runs through June. Open the timing slides.](../presentation/slides/slide-09.jpg)](../presentation/README.md#event-timing-and-renewal)

## Why show events per 100 active customers?

Consider January and August 2025. The event count rose from 26 to 37. The active customer base grew from about 67 to 116. Each customer was actually holding fewer events on average in August.

| Month | Confirmed events during a subscription | Average active customers | Events per 100 active customers |
| --- | ---: | ---: | ---: |
| January 2025 | 26 | 67.1 | 38.75 |
| May 2025 | 68 | 89.7 | 75.83 |
| August 2025 | 37 | 115.9 | 31.91 |
| September 2025 | 113 | 123.3 | 91.62 |
| October 2025 | 121 | 127.2 | 95.15 |
| November 2025 | 108 | 132.0 | 81.84 |
| June 2026 | 166 | 181.4 | 91.49 |

Use the **count** for operational workload. Use the **rate** to compare busy periods as the business grows. The rate measures events, so one customer can contribute several.

### October 2025 by hand

1. Count the customers active on each calendar day. A subscription counts from its first day until the day before churn.
2. Add up the daily counts. October had 3,942 active customer-days.
3. Divide by the 31 days in October. That gives the equivalent of 127.16 customers active all month.
4. Divide 121 confirmed events by 127.16 and multiply by 100. The result is **95.15 events per 100 active customer-months**.

A customer active for 15 days in a 30-day month contributes half a customer-month. If nobody was active, the rate is left blank. In March 2024 customers were active but held no events, so the rate is zero.

Autumn stands out in both 2024 and 2025. June 2026 also looks busy. Only 2025 has a full year with customers active every month. The mix of customer ages and industries can change with growth, and February is shorter than March. Treat these patterns as a guide for planning and check them again as more months arrive. [Every monthly count and rate](../results/seasonality.csv)

## When should outreach begin?

The gap between a booking and its event is the time to plan around. The median is the middle gap after sorting the bookings from shortest to longest. A handful of unusually early bookings has less influence on this measure than on the average.

| Event type | Confirmed bookings made in 2025 | Median time before the event |
| --- | ---: | ---: |
| Meeting | 493 | 66 days |
| Conference | 280 | 129.5 days |
| Incentive trip | 148 | 126.5 days |
| Exhibition or trade show | 132 | 137.5 days |

For a meeting on 15 October, a typical 66-day gap points to a booking around 10 August. A conference on the same day could be booked in early June. This suggests two different outreach schedules.

| Event period | For conferences, incentives and exhibitions | For meetings |
| --- | --- | --- |
| April–June 2027 | December 2026–February 2027 | February–April 2027 |
| September–November 2027 | May–July 2027 | July–September 2027 |

These are approximate booking windows. Existing customers should receive reminders before the expected booking date. New buyers also need time to evaluate and sign a subscription, so prospecting should begin earlier. [Booking lead times for 2024–2026](../results/lead_times.csv)

## Which events bring in commission?

There were 2,118 confirmed bookings. At the cutoff, 456 had future event dates. They help measure advance planning, but their events had yet to take place. The other 1,662 confirmed records have event dates on or before the cutoff.

| Type | Events | Share of events | Share of recorded commission | Commission per event |
| --- | ---: | ---: | ---: | ---: |
| Meeting | 852 | 51.26% | 26.69% | €2,470 |
| Conference | 414 | 24.91% | 38.82% | €7,395 |
| Incentive | 222 | 13.36% | 13.85% | €4,920 |
| Exhibition or trade show | 174 | 10.47% | 20.64% | €9,356 |

Conferences and exhibitions account for about **35% of events and 59% of commission**. I would make it easy to repeat routine meetings and give buyers planning complex events access to a specialist.

The commission table includes 29 events dated on or after the customer's churn date. Customers can reserve an event while subscribed and hold it later. The seasonality calculation uses 1,633 events that fall inside active contracts so the event count matches the customer population. A confirmed record with a past date is the best available indicator of delivery. The dataset has no attendance confirmation or payment ledger. [Event mix](../results/event_mix.csv) · [Treatment of unusual dates](data.md)

## Who needs help by day 30?

A customer **activates** when it makes at least two confirmed bookings in its first 90 days. The contract start is day 0 and the final day is day 89. Include only accounts with the whole window observed.

Of 203 accounts, 179 had reached day 89. Of those, 131 activated, or **73.18%**. The proposed goal is 80%. With the same 179 accounts, reaching that goal would take 144 activations, 13 more than observed.

| First 30 days | Eligible | Activated by day 90 | Missed activation | Activation rate |
| --- | ---: | ---: | ---: | ---: |
| No bookings | 68 | 27 | 41 | 39.71% |
| At least one booking | 111 | 104 | 7 | 93.69% |

A day-30 check would have identified **41 of the 48** eventual misses. The team would also have contacted 27 customers who went on to activate anyway. That trade-off matters when deciding how much staff time to spend per customer. [Day-30 analysis](../results/day30.csv)

## What happened at renewal?

Only 103 accounts reached their first contract anniversary by the cutoff. The available renewal measure is whether the contract remained active through that anniversary. This treats churn on the anniversary itself as a non-renewal.

| Confirmed bookings in the first 90 days | Reached first anniversary | Renewed | Renewal rate |
| --- | ---: | ---: | ---: |
| 0 | 17 | 6 | 35.29% |
| 1 | 12 | 10 | 83.33% |
| 2 or more | 74 | 71 | 95.95% |
| All | 103 | 87 | 84.47% |

Combining zero and one booking gives 16 renewals out of 29, or 55.17%. The original comparison with two or more bookings showed a gap of about 41 percentage points. Splitting the lower group reveals that customers with one booking already renewed quite often. The biggest observed gap falls between zero and one. That gives the team a reason to prioritise help with the first booking. [Renewal groups](../results/renewal.csv)

### How to test whether the help works

Customers with frequent event needs may book early and renew anyway. To measure what support adds, randomly assign customers who have no booking by day 30 to two groups. Give one group the usual onboarding. Offer the other group a short planning call and a shortlist of venues for their next event.

Compare the proportion that activates in each group once everyone reaches day 90. Keep each customer in the group they were assigned to, including people who declined the call. Track staff time, cancellation rates and first-year renewal. Decide in advance how large an improvement would justify the extra work and how many eligible accounts are needed to measure it.

[Next chapter · Budget, scenarios and evidence](planning.md)
