# Which companies should Sales approach?

[Overview](../README.md) · [Customer analysis in SQL](../sql/03_customers.sql)

A large contract matters only if the team has a realistic chance of winning it. I compared the likelihood of winning, annual subscription value, first-year bookings, renewal and the number of potential customers left.

[![Large finance firms had a 56.5% win rate and an average annual contract of about €66,000. Open the customer slides.](../presentation/slides/slide-06.jpg)](../presentation/README.md#which-companies-to-approach)

## Start with finance companies employing 1,000–4,999 people

Of 144 leads in this group, 23 opportunities had reached a decision. MeetFlow won 13. That gives **56.5% of decided deals** and **9.0% of leads**. The first figure helps Sales evaluate an opportunity. The second helps Marketing estimate the work needed to find one customer. These are all-history results through June 2026.

The average new subscription was €65,961. Nine customers had been around long enough for a full first-year review. They averaged 13.8 confirmed bookings and €94,494 in recorded booking commissions. Eight renewed. The subscription average uses 13 wins and the booking average uses nine customers, so adding them would mix populations.

The market file estimates 209 German firms in this group. Twelve have an active subscription. That gives a current share of **12 ÷ 209 = 5.7%**. The remaining 197 include any former customers. Before assigning sales targets, check for group ownership, current contracts and whether each firm actually organises relevant events.

### Where did the 13 wins come from?

| Source | Leads | Decided deals | Wins | Annual subscription value |
| --- | ---: | ---: | ---: | ---: |
| Hotel partner | 11 | 6 | 4 | €307,900 |
| Trade fair | 28 | 8 | 3 | €202,120 |
| Outbound sales | 32 | 4 | 3 | €170,770 |
| Paid search | 24 | 2 | 2 | €124,820 |
| LinkedIn | 19 | 2 | 1 | €51,880 |
| Organic search and webinars combined | 30 | 1 | 0 | €0 |

Hotel referrals, fairs and outbound sales contributed ten of the 13 wins. There is also a reason to keep testing paid search. The two large contracts in 2024 both came from the priority group. Leads `L101452` and `L101816` signed for €58,920 and €65,900. I would ask Marketing which searches brought those buyers in. The file does not include search terms. [Finance wins by source](../results/finance_channels.csv)

## Which other groups deserve a test?

The table shows five candidates from the 32 combinations in the market file. A renewal of 4 out of 4 is encouraging, but a single additional non-renewal would reduce it to 80%. Keeping the counts visible makes this easier to judge.

| Industry and employees | Won / decided | Average annual contract | Bookings in year one | Renewed / eligible | Firms without an active subscription |
| --- | ---: | ---: | ---: | ---: | ---: |
| Finance, 1,000–4,999 | 13 / 23 | €65,961 | 13.8 | 8 / 9 | 197 |
| Consulting, 1,000–4,999 | 8 / 25 | €65,663 | 16.8 | 4 / 4 | 470 |
| Manufacturing, 1,000–4,999 | 8 / 17 | €53,198 | 12.5 | 4 / 4 | 789 |
| IT and software, 1,000–4,999 | 6 / 25 | €62,177 | 22.0 | 2 / 2 | 533 |
| Pharma, 250–999 | 9 / 17 | €20,131 | 9.5 | 2 / 2 | 563 |

Manufacturing has a larger potential market and a relatively high win rate. Consulting has valuable contracts and frequent bookings. IT has the most bookings among the groups shown, based on only two full first years. I would test each with a small named list of companies before expanding coverage. [All 32 groups](../results/segments.csv)

## How company size changed the picture

Use the 180-day lead comparison here to give the two years equal time.

| Employees | Leads 2024 → 2025 | Wins 2024 → 2025 | ACV in 2024 | ACV in 2025 |
| --- | ---: | ---: | ---: | ---: |
| 50–249 | 717 → 871 | 14 → 22 | €69,210 | €114,900 |
| 250–999 | 693 → 804 | 38 → 37 | €723,520 | €658,230 |
| 1,000–4,999 | 408 → 462 | 18 → 26 | €1,160,990 | €1,556,100 |
| 5,000+ | 186 → 239 | 5 → 9 | €413,340 | €775,640 |

The 250–999 group produced the most wins in both years. The 1,000–4,999 group supplied about half of 2025 subscription value from about one fifth of leads. The largest companies also added €362,300, though nine wins make the total sensitive to individual contracts. [Company-size results](../results/size_trends.csv)

## Industry trends and the consulting question

For this question I group deals by the year Sales **opened the opportunity** and use the outcome observed by 30 June 2026. All 2024 and 2025 opportunities in these groups had reached a decision. A lead that arrived in December and became a deal in January can therefore belong to different years in the two analyses.

| Industry | Wins 2024 → 2025 | Win rate 2024 → 2025 | Mean contract 2024 → 2025 |
| --- | ---: | ---: | ---: |
| Pharma and life sciences | 4 → 11 | 30.8% → 44.0% | €29.7k → €44.4k |
| IT and software | 12 → 19 | 23.1% → 38.8% | €36.7k → €23.9k |
| Associations and public sector | 3 → 9 | 20.0% → 39.1% | €40.4k → €31.8k |
| Financial services | 16 → 20 | 48.5% → 45.5% | €41.3k → €35.7k |
| Automotive | 12 → 14 | 29.3% → 21.5% | €26.6k → €31.1k |
| Consulting and professional services | 8 → 8 | 26.7% → 24.2% | €31.3k → €60.9k |
| Industrial manufacturing | 10 → 9 | 27.8% → 25.7% | €29.0k → €31.4k |
| Retail and consumer goods | 9 → 5 | 33.3% → 17.2% | €26.6k → €23.8k |
| Unknown industry | 0 → 0 | 0% → 0% | — |

Pharma and IT each added seven wins. Retail had the largest fall, down four. These three examples illustrate different changes in sales volume and value. Associations also added six customers, which makes the full comparison important.

**Consulting deserves a closer look.** Eight wins in each year conceal a rise from €250,190 to €487,200 in annual value. A single €195,730 contract provided about 40% of the 2025 total. Temporarily excluding it brings that year's mean down to €41,639. Excluding the largest win in each year gives €21,904 in 2024 versus €41,639 in 2025. The change remains substantial, though it rests on just seven deals per year. I would examine which services, company sizes and buyers those contracts covered. [Industry results including the largest contracts](../results/industries.csv)

## Where to start geographically

Across the full history, North Rhine-Westphalia had 49 wins, Bavaria 34 and Baden-Württemberg 28. Hamburg won 17 of 49 decided deals (34.7%) and Hesse won 25 of 75 (33.3%). Bremen's 50% is based on two wins out of four. I would build the first target list by industry and size, then use these regional counts to plan sales coverage. The lead's region and the city where an event takes place can differ. [All regions](../results/regions.csv)

[Next chapter · Event timing and repeat bookings](timing.md)
