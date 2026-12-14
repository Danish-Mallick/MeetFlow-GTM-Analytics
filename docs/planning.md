# How I would spend €1.5 million in 2027

[Overview](../README.md) · [Budget model in SQL](../sql/05_plan.sql) · [Channel calculations](../results/allocation.csv)

The aim is to win customers who will use the platform and renew. Subscription value gives us a common measure for the acquisition decision. Later, the team can check whether those customers booked events and stayed.

[![How the proposed €1.5 million budget compares with spending in 2025. Open the budget slides.](../presentation/slides/slide-12.jpg)](../presentation/README.md#budget-and-forecast)

## Proposed allocation

The following amounts are spending limits. They reflect a commercial decision about which channels to expand, protect or test. The model estimates what each choice might produce.

| Channel | 2025 spend | 2027 proposal | Modelled customers | New annual value | What to check before spending more |
| --- | ---: | ---: | ---: | ---: | --- |
| Trade fairs | €399,000 | €600,000 | 27 | €1,170,613 | Named buyers, booked meetings and full show costs |
| Outbound sales | €252,000 | €275,000 | 8 | €394,419 | Decision makers reached at priority accounts |
| Organic search | €84,500 | €200,000 | 10 | €247,458 | Which pages generate qualified opportunities |
| Webinars | €55,800 | €150,000 | 11 | €268,125 | Repeatable results beyond seven wins in 2025 |
| LinkedIn ads | €229,300 | €140,000 | 6 | €169,903 | Qualified conversations at named companies |
| Paid search | €305,000 | €75,000 | 2 | €30,329 | Search terms behind high-value contracts |
| Hotel partner referrals | €30,400 | €60,000 | 32 | €961,120 | How many suitable enquiries partners can actually send |
| **Total** | **€1,356,000** | **€1,500,000** | **96** | **€3,241,967** | |

The budget rises by €144,000. Reducing paid search and LinkedIn releases another €319,300. Together those two changes fund €463,300 of increases across the other five channels. All forecasts use unrounded inputs and round each channel down to whole customers.

## Why give more money to fairs than to hotels?

Hotel referrals generated €18.32 of annual contract value per euro in 2025. Trade fairs generated €2.94. Yet total annual contract value from trade fairs was €1.17 million, more than twice the €557,080 from hotels.

The two channels buy different things. A fair can give the sales team scheduled conversations with a chosen list of buyers. A hotel can only refer an enquiry it receives and is willing to pass on. Paying a higher fee for an introduction that would have happened anyway could increase cost without adding a single customer.

A suitable hotel partner has meeting space, a corporate sales team and enquiries it cannot accommodate. For example, it may have the bedrooms but lack a large enough conference room, or its event space may already be booked. In those cases the hotel could introduce the organiser to MeetFlow and help the buyer find another venue.

**I would fund a pilot first.** Ask each hotel how many group requests it turned away in the past quarter, why it declined them and how many buyers wanted help elsewhere. Deduplicate those introductions against existing leads. Track qualified introductions, wins, commission and the cost of supporting each partner. Release more funding once the partners demonstrate additional supply.

The same discipline applies to fairs. The €600,000 is a ceiling. Under the central assumptions it produces 27 customers and about €1.17 million in annual value, close to what €399,000 produced in 2025. That makes fair-by-fair approval critical.

### The event name matters

Only one fair campaign appears in each fair month in the two complete years. I assigned the month's recorded fair spend to that campaign. Before signing another contract, I would ask Finance to verify booth, travel, staffing and follow-up costs against invoices.

| Fair | Wins 2024 → 2025 | 2024 value per €1 | 2025 value per €1 | How I would use this |
| --- | ---: | ---: | ---: | --- |
| Best of Events Dortmund | 7 → 5 | €8.21 | €4.16 | Check buyer overlap and plan meetings early |
| ITB Berlin | 4 → 5 | €1.81 | €2.39 | Revisit the target list and cost per meeting |
| IMEX Frankfurt | 0 → 7 | €0.00 | €1.14 | Test pre-booked meetings before buying a large stand |
| Meetings Week Hamburg | 6 → 9 | €1.62 | €7.64 | Review the contracts that drove the improvement |

In 2025, Hamburg cost €63,000 and generated €481,030 in annual contracts. IMEX cost €157,500 and generated €179,500. Two years are a short history, so I would use these figures to ask better questions of each organiser. The campaign figures come from the fictional case. [Fair-level results](../results/fairs.csv)

## How the forecast works

For each channel, combine the 2024 and 2025 lead groups with 180 days of follow-up. Historical cost per win equals total spending divided by total wins. Historical contract size equals total annual value divided by total wins. This gives each win the same weight.

Use the average annual spend as a threshold. Up to that amount, assume historical efficiency continues. Above it, assume each extra euro works half as well. This is a planning assumption because the available history cannot tell us exactly how returns change as spending rises.

### Worked example for trade fairs

| Step | Calculation | Result |
| --- | --- | ---: |
| Historical spending | €380,000 + €399,000 | €779,000 |
| Wins | 17 + 26 | 43 |
| Historical cost per win | €779,000 ÷ 43 | €18,116.28 |
| Mean annual contract | (€692,930 + €1,171,380) ÷ 43 | €43,356.05 |
| Typical annual spend | €779,000 ÷ 2 | €389,500 |
| Extra spending | €600,000 − €389,500 | €210,500 |
| Spending adjusted for lower efficiency | €389,500 + 50% × €210,500 | €494,750 |
| Customer estimate | €494,750 ÷ €18,116.28, rounded down | 27 |
| Annual subscription value | 27 × (€1,864,310 ÷ 43) | €1,170,613.26 |

The cash budget remains €600,000. The adjusted €494,750 is a way of translating the larger budget into a customer count. Rounding down seven times makes this model conservative about fractional wins. Moving a small sum can also push a channel just over or below the next whole win.

## Would changing the mix be worth it?

Spend the same €1.5 million in proportion to the 2025 shares as a comparison. Holding the historical performance assumptions constant means the difference comes from how the money is divided.

![Two spending plans, both with and without a hotel capacity limit](../report/plan.svg)

| Comparison | Customers | New annual value | Question tested |
| --- | ---: | ---: | --- |
| Proposed plan | 96 | €3,241,967 | What if both years guide performance? |
| Keep the 2025 shares | 86 | €2,783,762 | What if we keep the old priorities? |
| Proposed plan with hotel wins capped at 18 | 82 | €2,821,477 | What if partners match 2025 volume? |
| 2025 shares with the same cap | 81 | €2,633,587 | What if both plans face that constraint? |
| Use 2024 performance | 86 | €2,752,613 | What if the weaker overall year repeats? |
| Use 2025 performance | 104 | €3,685,361 | What if the stronger overall year repeats? |
| Extra euros work at 25% | 83 | €2,839,108 | What if expansion is harder? |
| Extra euros work at 75% | 109 | €3,669,755 | What if expansion is easier? |

The proposed plan adds about €458,206 over the 2025 mix with no cap. With both plans capped, the advantage falls to €187,891. **The difference in customers shrinks from ten to one.** A stronger case for better contract value remains even if hotel supply is limited.

The cap leaves all channel budgets in place. If partnerships cannot expand, the team should price the next available investment before moving the money. The model assumes channels act independently and that customer mix, deal size and sales capacity remain comparable. It does not estimate the effect of several channels reaching the same buyer. The eight scenarios illustrate choices and risks. Their range has no statistical confidence level. [Scenario totals](../results/scenarios.csv) · [Every scenario by channel](../results/scenario_detail.csv)

## How to run the plan

Each week, Marketing and Sales should review leads, opportunities, new wins, contract value and actual spending against the approved amounts. They can identify a stalled campaign early. Each month, the commercial lead reviews progress with Customer Success. Once enough time has passed, quarterly investment decisions use comparable lead groups.

| Measure | How to calculate it | Reference | Owner and review |
| --- | --- | ---: | --- |
| Lead conversion | 94 wins by day 180 ÷ 2,376 leads | 3.96% | Marketing, monthly |
| Cost per win | €1,356,000 ÷ 94 wins | €14,425.53 | Marketing with Finance, quarterly |
| Annual contract value per euro | €3,104,870 ÷ €1,356,000 | €2.29 | Commercial lead, quarterly |
| 90-day activation | 131 customers with two or more confirmed bookings ÷ 179 eligible | 73.18% | Customer Success, monthly |
| First-year renewal | 87 customers still subscribed at first anniversary ÷ 103 eligible | 84.47% | Customer Success, monthly |

The first three measures use the 2025 lead group. The last two use all accounts with enough history by June 2026. A sensible first experiment is the [day-30 support test](timing.md#who-needs-help-by-day-30), with activation moving toward an 80% target. [Scorecard](../results/scorecard.csv)

## External research

The exercise provides the commercial figures. These outside sources help decide which questions to ask and when to prepare. Links reviewed on 14 December 2026.

- **Market activity.** The German Convention Bureau reported that attendance at in-person events rose 4.6% in 2025 while the event count stayed near 2.02 million. I would track the size and value of bookings alongside the number of events. [Meeting & EventBarometer 2025/26, 6 May 2026](https://www.gcb.de/en/media/newsroom/meba-2025-2026/)
- **Buyer access.** AUMA surveyed 404 exhibitors. Their average German fair participation was 5.4 shows over 2024–2025, with 5.1 planned over 2026–2027. Both figures cover two years. I would check expected attendance by target buyers before approving a stand. [AUMA Aussteller-Ausblick 2026/2027, pages 4–5, German PDF](https://www.auma.de/fileadmin/publikationen/auma-aussteller-ausblick-2026-2027.pdf#page=4)
- **Campaign timing.** The organiser lists IMEX Frankfurt for 11–13 May 2027. That gives the sales team a date to work back from when arranging meetings with buyers and hotel partners. [IMEX Frankfurt show information](https://frankfurt.imexevents.com/show-information)

The allocation, efficiency assumptions and activation target are proposals for this fictional business. The public sources supply market context and dates. [Review the data and assumptions](data.md)
