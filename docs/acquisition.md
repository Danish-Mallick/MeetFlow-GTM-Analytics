# How leads become paying customers

[Back to the overview](../README.md) · [SQL for this chapter](../sql/02_acquisition.sql)

A lead is a recorded contact with a potential buyer. A customer is a company that signed a subscription. The sales funnel follows the steps between the two.

[![The sales funnel from 5,934 leads to 203 customers. Open the acquisition slides.](../presentation/slides/slide-04.jpg)](../presentation/README.md#how-leads-become-customers)

## Where the funnel narrows

This first view includes every unique lead from January 2024 through June 2026. A lead appears once in each stage it reached.

| Stage | What it means | Count | Share reaching this step from the previous one |
| --- | --- | ---: | ---: |
| Lead | A contact enters the system | 5,934 | — |
| Marketing-qualified lead (MQL) | Marketing considers it worth following up | 3,297 | 55.56% |
| Sales-qualified lead (SQL) | Sales accepts it for further work | 1,270 | 38.52% |
| Opportunity | Sales creates a potential deal | 765 | 60.24% |
| Customer | The deal is won | 203 | 26.54% |

For example, 1,270 ÷ 3,297 = 38.52%. **2,027 marketing-qualified leads had yet to qualify for sales** at the cutoff. I would sample those leads with both teams. Did they fit the target company size? Did they need an event soon? Was anyone able to reach them? The data contains stage dates but little evidence about those conversations.

Three percentages describe different decisions.

- **3.42% of all leads became customers.** Divide 203 by 5,934 to estimate the full journey so far.
- **26.54% of opportunities became customers.** Divide 203 by 765 when showing how far opportunities have progressed.
- **29.12% of decided deals were won.** Divide 203 by 697 when comparing sales outcomes. The other 68 opportunities are still open.

Of the 494 recorded losses, the most common explanations were a competitor winning the deal (145), a price or budget issue (126), and no decision (94). I would ask Sales to review a sample of the first two groups before changing prices. The recorded reason comes from the seller and may leave out what mattered to the buyer. [Funnel by channel](../results/funnel.csv) · [All loss reasons](../results/losses.csv)

## Why compare the same 180 days?

A contact from January 2024 has much more time to sign than one from June 2026. This makes the all-history funnel useful for describing the business today and less suitable for comparing years.

For the comparison, group leads by the year they arrived. Give each lead until day 180 to reach each stage. A December lead can count as a win the following June. A deal signed on day 181 remains a real customer in the overall funnel but falls outside this comparison.

**One actual example** is hotel lead `L103431`. It arrived on 22 July 2025 and signed for €97,000 on 28 January 2026, 190 days later. That explains why the 2025 hotel group has 19 wins when using all available time and 18 inside the common window.

| Lead year | Leads | MQLs | SQLs | Opportunities | Wins by day 180 | Lead conversion | Annual contract value | Spend |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2024 | 2,004 | 1,119 | 435 | 260 | 75 | 3.74% | €2,367,060 | €1,287,100 |
| 2025 | 2,376 | 1,333 | 523 | 318 | 94 | 3.96% | €3,104,870 | €1,356,000 |

Annual contract value, or **ACV**, is the subscription price for a year. A €30,000 contract contributes €30,000 even if the customer signs in December. Cash collection, event commissions and future renewals are separate questions.

The costs here cover marketing and outbound sales development. Account executive salaries and the cost of serving customers sit outside the supplied figures. The channel recorded on the lead receives the credit. If a buyer attended a webinar before reaching out through search, we cannot split credit between the two.

## Which sources delivered value?

Within each year and channel, divide spending by wins for acquisition cost. Reverse the perspective and divide annual subscription value by spending to see what each euro brought in.

| Channel | Leads 2024 → 2025 | Wins 2024 → 2025 | Cost per win in 2025 | ACV per €1 in 2024 | ACV per €1 in 2025 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Hotel partner referral | 135 → 114 | 26 → 18 | €1,689 | €24.82 | €18.32 |
| Webinar | 271 → 290 | 5 → 7 | €7,971 | €1.65 | €3.62 |
| Trade fair | 278 → 319 | 17 → 26 | €15,346 | €1.82 | €2.94 |
| Organic search | 266 → 301 | 3 → 9 | €9,389 | €0.84 | €2.70 |
| Outbound sales | 204 → 222 | 6 → 11 | €22,909 | €1.21 | €2.11 |
| LinkedIn ads | 236 → 388 | 7 → 11 | €20,845 | €1.28 | €1.28 |
| Paid search | 614 → 742 | 11 → 12 | €25,417 | €0.72 | €0.39 |

For hotel referrals in 2025, €557,080 ÷ €30,400 = **€18.32 of annual contract value per euro spent**. For the entire business, €3,104,870 ÷ €1,356,000 = **€2.29**. This tells us about subscription sales relative to acquisition spending. To calculate profit we would need margins and a complete cost base. [Full annual channel results](../results/acquisition.csv)

### Paid search brought in more leads. Why did value fall?

Paid search added 128 leads, yet reached exactly 52 opportunities in both years. It won one more customer in 2025 while its annual contract value fell by €107,940.

| Employee count | 2024 wins | 2024 ACV | 2025 wins | 2025 ACV |
| --- | ---: | ---: | ---: | ---: |
| 50–249 | 5 | €26,900 | 8 | €37,450 |
| 250–999 | 4 | €76,640 | 4 | €82,970 |
| 1,000–4,999 | 2 | €124,820 | 0 | €0 |
| 5,000+ | 0 | €0 | 0 | €0 |

The whole decline can be traced to two large contracts in 2024. The smaller groups together gained €16,880. In the 1,000–4,999 band, paid search generated 71 leads and four opportunities **in each year**. Four deals per year tell us very little about a lasting change in buyer quality.

I would keep a limited search test, review the queries that attracted larger buyers and check what happened to the four 2025 opportunities. The company-size breakdown changes the decision from a blanket cut to a specific test. [Channels by company size](../results/channel_size.csv)

## What about 2026?

The extract ends on 30 June. Comparing January through June in each year gives a fair view of how many leads arrived. For a measure of conversion, even the latest March lead has had 90 days by the cutoff. A late June lead has had almost none.

| Year | Leads in January–June | Leads in January–March | Of those, wins by day 90 | 90-day conversion |
| --- | ---: | ---: | ---: | ---: |
| 2024 | 1,082 | 578 | 11 | 1.90% |
| 2025 | 1,348 | 787 | 14 | 1.78% |
| 2026 | 1,554 | 936 | 19 | 2.03% |

The first-half lead count grew by 206 between 2025 and 2026, about 15%. Early conversion moved from 1.78% to 2.03%. The comparison uses just 14 and 19 wins, so I would wait for more deals to mature before raising the forecast.

Hotel referrals illustrate why that caution matters. First-half volume rose from 66 to 92, yet first-quarter leads won within 90 days fell from 6 of 40 to 4 of 49. More referrals can coincide with fewer early wins. Check eventual conversion and the types of leads each partner sends. [Early results for all three years](../results/early_signals.csv)

## What to check next

Ask Marketing and Sales to agree on a qualified buyer, then record the first contact time, rejection reason and the buyer's event date. Those fields would help distinguish delays, poor fit and customers who are simply planning far ahead.

[Next chapter · Which customers to pursue](customers.md)
