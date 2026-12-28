# Dashboard build guide

Tool: Google Data Studio (formerly Looker Studio), at https://datastudio.google.com. Data: the eight files in `dashboard/data/`, uploaded with the **File Upload** connector. The dashboard therefore keeps working after the BigQuery sandbox tables expire.

To refresh the data: `python analysis/run_questions.py`, then `python dashboard/build_data.py`, then upload the files again.

**Title:** Holiday readiness: win more orders, and have the stock to fill them
**Footer on every page:** Google Merchandise Store sample data, 1 Nov 2020 to 31 Jan 2021. Automated-looking sessions, bulk orders and incomplete days are left out unless stated.

## Data sources

| File | Set these types |
|---|---|
| 1_checkout_outcomes | `share_of_checkouts`: Percent |
| 2_account_step | `reach_payment`, `buy`: Percent, default aggregation Average |
| 3_basket_value | `lost_before_payment`, `lost_at_payment`: Percent, Average |
| 4_weekly_units | `week_start_date`: Date |
| 5_buying_plan | Multiples: Number, Average |
| 6_order_dates | Both dates: Date. `share_of_peak_left`: Percent, Average |
| 7_protect_list | `peak_revenue_usd`: Currency (USD) |

## Page 1. Checkout loss
**Headline text:** First-time shoppers give up after creating an account. Test guest checkout.

| Chart | Source | Set-up |
|---|---|---|
| Scorecard "Lost before payment" | 1 | SUM sessions, filter outcome = Lost before payment. Should show 2,157 |
| Scorecard "Lost at payment" | 1 | SUM sessions, filter outcome = Lost at payment. Should show 1,861 |
| Scorecard "Not real: looks automated" | 1 | SUM sessions, same way. Should show 2,004 |
| Waterfall "From all checkouts to real losses (Total = real losses)" | 8 | Dimension step, metric change, sort by sort_order ascending, total at end |
| Column chart "Share reaching payment" | 2 | Dimension account_step, breakdown shopper, metric reach_payment, sort by sort_order. Axis from 0% to 100% |
| Column chart "% of checkouts reaching payment that did not buy, by estimated basket" | 3 | Dimension estimated basket with its number of checkouts, metric lost_at_payment / payment_sessions, sort by sort_order |

## Page 2. Holiday demand
**Headline text:** Order four weeks before Thanksgiving week. When the rise shows, it is too late.

| Chart | Source | Set-up |
|---|---|---|
| Stacked column chart "Units per week" | 4 | Dimension week_start_date, breakdown department, metric units |
| Table "How much to buy" | 5 | department, normal_week_units, average_uplift, normal_weeks_of_stock_needed |
| Table "Last useful order date" | 6 | order_placed, stock_arrives, share_of_peak_left, advice; sort by order_placed |

## Page 3. Stock plan
**Headline text:** Protect 40 products. Eight of them looked sold out during the peak.

| Chart | Source | Set-up |
|---|---|---|
| Scorecard "Units to buy" | 7 | SUM units_to_buy. Should show 3,284 (rounded by product; the notebook total is 3,283) |
| Scorecard "Looked sold out" | 7 | Record count, filter looked_sold_out = Yes. Should show 8 |
| Filter control | 7 | department |
| Table "The 40 products" | 7 | product, department, units_to_buy, units_sold_in_peak, peak_revenue_usd, looked_sold_out, peak_days_sold_out; sort by units_to_buy, highest first; 40 rows |

## Check before sharing
- Every scorecard shows the number above.
- No chart mixes raw and clean numbers without saying so. "What happened to every checkout" covers all 11,106 checkouts.
- Percent axes start at 0.

## As built (2026-12-26)
The report is called "Holiday readiness", with pages Checkout loss, Holiday demand and Stock plan. It is private. It differs from the plan above in these ways:
- Scorecards that count one group use a formula instead of a filter, for example `SUM(IF(outcome = "Lost at payment", sessions, 0))` and `SUM(IF(looked_sold_out = "Yes", 1, 0))`.
- The third scorecard on page 1 is labelled "Looks automated", because the longer label did not fit.
- "Last useful order date" shows units left instead of the share of the peak left.
- The product table leaves out the number of days sold out. It is in `7_protect_list.csv`.
- The project title is the report name and is not repeated on the pages.

## Changes after review (2026-12-27)
- **Checkout chart:** now a waterfall from file 8, titled "From all checkouts to real losses (Total = real losses)". Dimension step, metric change, sort by sort_order ascending, total at end. It should end at 4,018. Blue is the start, grey is what is taken away, orange-red is the real loss.
- **Account chart:** titled "% of checkouts that reached payment (checkouts in brackets)". The counts (974, 4,565 and 3,072) are typed into the "Account step" formula, so change them by hand if the data changes.
- **Basket chart:** titled "% of checkouts reaching payment that did not buy, by estimated basket". It is lost at payment divided by checkouts that reached payment. The label under each column shows that second number, using `CONCAT(estimated_basket, " (of ", CAST(payment_sessions AS TEXT), ")")`, so it updates with the data. The footer says that it covers 1,271 of the 1,861 payment losses, because the others have no basket estimate.
- **Buying table:** sorted by weeks to order, highest first.
- **Order date table:** Advice is green (best, good), yellow (last normal date), orange (fast sellers only) or red (too late).
- **Product table:** sorted by units to buy, highest first. Row numbers are off, so they are not confused with Rank. The title explains that Rank is the position by sales $ before the peak (2 to 22 November 2020). Red rows looked sold out, and a white-to-blue scale marks the larger orders.
- **Read the product table with care:** units to buy comes from sales before the peak. Of the 32 products that did not look sold out, 10 have a plan at least twice what they sold in the peak (915 units planned, 258 sold). The largest gap is Google Unisex Eco Tee Black: 255 planned, 26 sold. These rows show a yellow "Check first" flag. It is a calculated field in the table, so it updates with the data: `CASE WHEN looked_sold_out = "No" AND units_to_buy / units_sold_in_peak >= 2 THEN "Check first" ELSE "-" END`. It should mark 10 products. It uses peak sales, so it is a look back at one season, and the planned quantities are not changed.
- **Kept on purpose:** the stacked weekly chart. All four departments peak in the week of 7 December, and separate lines would hide the store total.
