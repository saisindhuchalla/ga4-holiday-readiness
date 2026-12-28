# Business question results

Run: 2026-12-26 19:53 UTC

## P5a_weekly_units_by_department

**How do weekly units move through the season in each department?**

| week_start_date | all_units | apparel | lifestyle | campus_collection | stationery |
|---|---|---|---|---|---|
| 2020-11-02 | 1233 | 403 | 464 | 105 | 261 |
| 2020-11-09 | 1376 | 505 | 371 | 114 | 386 |
| 2020-11-16 | 1618 | 612 | 393 | 213 | 400 |
| 2020-11-23 | 2399 | 894 | 698 | 278 | 529 |
| 2020-11-30 | 2384 | 943 | 758 | 260 | 423 |
| 2020-12-07 | 3353 | 1160 | 1129 | 419 | 645 |
| 2020-12-14 | 2542 | 812 | 851 | 350 | 529 |
| 2020-12-21 | 893 | 236 | 254 | 155 | 248 |
| 2020-12-28 | 609 | 149 | 212 | 35 | 213 |
| 2021-01-04 | 515 | 161 | 172 | 79 | 103 |
| 2021-01-11 | 715 | 241 | 196 | 91 | 187 |
| 2021-01-18 | 1480 | 492 | 522 | 161 | 305 |

## P5b_uplift_and_units_to_buy

**How much more does each department sell in the four peak weeks than in a normal week?**

| department | normal_week_units | average_peak_week_units | average_uplift | busiest_week_start | busiest_week_uplift | units_sold_in_peak | normal_weeks_of_stock_needed | extra_units_above_normal | peak_revenue_usd |
|---|---|---|---|---|---|---|---|---|---|
| Apparel | 507 | 952 | 1.9 | 2020-12-07 | 2.3 | 3809 | 7.5 | 1782 | 109176 |
| Lifestyle | 409 | 859 | 2.1 | 2020-12-07 | 2.8 | 3436 | 8.4 | 1799 | 50565 |
| Campus Collection | 144 | 327 | 2.3 | 2020-12-07 | 2.9 | 1307 | 9.1 | 731 | 14963 |
| Stationery | 349 | 532 | 1.5 | 2020-12-07 | 1.8 | 2126 | 6.1 | 730 | 8478 |

## P5c_when_does_it_start

**On which date does demand first rise clearly above normal and stay there?**

| week_ending | last_7_days | times_normal |
|---|---|---|
| 2020-11-15 | 1376 | 0.98 |
| 2020-11-20 | 1575 | 1.12 |
| 2020-11-22 | 1618 | 1.15 |
| 2020-11-24 | 1618 | 1.15 |
| 2020-11-26 | 1855 | 1.32 |
| 2020-11-29 | 2399 | 1.7 |
| 2020-12-06 | 2384 | 1.69 |
| 2020-12-13 | 3353 | 2.38 |
| 2020-12-17 | 3155 | 2.24 |
| 2020-12-20 | 2542 | 1.8 |
| 2020-12-23 | 1626 | 1.15 |
| 2020-12-27 | 893 | 0.63 |

## P5d_does_the_baseline_matter

**Does the uplift change much if a different "normal" period is used?**

| department | vs_week_of_2_nov | vs_three_week_average | vs_week_of_16_nov |
|---|---|---|---|
| Apparel | 2.4 | 1.9 | 1.6 |
| Campus Collection | 3.1 | 2.3 | 1.5 |
| Lifestyle | 1.9 | 2.1 | 2.2 |
| Stationery | 2 | 1.5 | 1.3 |

## P5e_buying_calendar

**How many units should arrive for each peak week, and when must they be ordered (4 weeks ahead)?**

| department | needed_for_week_of | order_by | units_sold |
|---|---|---|---|
| Apparel | 2020-11-23 | 2020-10-26 | 894 |
| Apparel | 2020-11-30 | 2020-11-02 | 943 |
| Apparel | 2020-12-07 | 2020-11-09 | 1160 |
| Apparel | 2020-12-14 | 2020-11-16 | 812 |
| Campus Collection | 2020-11-23 | 2020-10-26 | 278 |
| Campus Collection | 2020-11-30 | 2020-11-02 | 260 |
| Campus Collection | 2020-12-07 | 2020-11-09 | 419 |
| Campus Collection | 2020-12-14 | 2020-11-16 | 350 |
| Lifestyle | 2020-11-23 | 2020-10-26 | 698 |
| Lifestyle | 2020-11-30 | 2020-11-02 | 758 |
| Lifestyle | 2020-12-07 | 2020-11-09 | 1129 |
| Lifestyle | 2020-12-14 | 2020-11-16 | 851 |
| Stationery | 2020-11-23 | 2020-10-26 | 529 |
| Stationery | 2020-11-30 | 2020-11-02 | 423 |
| Stationery | 2020-12-07 | 2020-11-09 | 645 |
| Stationery | 2020-12-14 | 2020-11-16 | 529 |
