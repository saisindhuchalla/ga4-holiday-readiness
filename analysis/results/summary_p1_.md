# Business question results

Run: 2026-12-26 19:41 UTC

## P1a_funnel_raw_vs_clean

**How many sessions reach each checkout step, before and after cleaning?**

| step_no | step | raw_sessions | raw_pct_of_checkouts | clean_sessions | clean_pct_of_checkouts |
|---|---|---|---|---|---|
| 1 | Began checkout | 11106 | 100 | 8611 | 100 |
| 2 | Reached payment | 6813 | 61.3 | 6454 | 75 |
| 3 | Placed a valid order | 4446 | 40 | 4398 | 51.1 |

## P1b_where_checkouts_end

**What happened to every checkout session, and how much of the apparent loss is not real shoppers leaving?**

| outcome | sessions | pct_of_checkouts |
|---|---|---|
| 1 Ordered | 4446 | 40 |
| 2 Not real: looks automated | 2004 | 18 |
| 3 Not lost: bought, but the order record is broken | 399 | 3.6 |
| 4 Unknown: orders were not recorded properly (from 26 Jan) | 239 | 2.2 |
| 5 Real loss: left before payment | 2157 | 19.4 |
| 6 Real loss: reached payment, no purchase | 1861 | 16.8 |

## P1c_did_lost_shoppers_return

**Of the shoppers really lost at each step, how many bought in a later visit?**

| lost_at | lost_sessions | shoppers | sessions_followed_by_purchase | pct_recovered_later | lost_for_good |
|---|---|---|---|---|---|
| Left before payment | 2157 | 2058 | 152 | 7 | 2005 |
| Reached payment, no purchase | 1861 | 1674 | 443 | 23.8 | 1418 |

## P1d_weekly_payment_rate

**Did checkout really improve over the season, or did the automated sessions stop?**

| week_start | checkout_sessions | automated_sessions | raw_reach_payment_pct | clean_reach_payment_pct |
|---|---|---|---|---|
| 2020-10-26 | 95 | 44 | 30.5 | 56.9 |
| 2020-11-02 | 884 | 325 | 43.7 | 69.1 |
| 2020-11-09 | 1042 | 316 | 50.5 | 72.5 |
| 2020-11-16 | 1046 | 290 | 53.7 | 74.3 |
| 2020-11-23 | 1278 | 311 | 56.3 | 74.4 |
| 2020-11-30 | 1419 | 333 | 58.3 | 76.2 |
| 2020-12-07 | 1582 | 332 | 63.8 | 80.8 |
| 2020-12-14 | 1015 | 40 | 74 | 77 |
| 2020-12-21 | 416 | 0 | 74 | 74 |
| 2020-12-28 | 261 | 0 | 73.2 | 73.2 |
| 2021-01-04 | 345 | 0 | 66.4 | 66.4 |
| 2021-01-11 | 459 | 0 | 71.9 | 71.9 |
| 2021-01-18 | 684 | 8 | 75.7 | 76.6 |
| 2021-01-25 | 580 | 5 | 73.6 | 74.3 |

## P1e_would_alerts_have_caught_it

**If three simple daily alerts had been running, when would each have fired?**

| alert | days_fired | first_day | last_day | fired_in_quiet_period |
|---|---|---|---|---|
| Cart: fewer than 5 cart adds per 100 product views | 23 | 2020-11-01 | 2020-11-25 |  |
| Orders: over 30% of purchases have no order ID or revenue | 7 | 2020-12-30 | 2021-01-31 | 2020-12-30 |
| Traffic: over 10% of checkouts look automated | 44 | 2020-11-01 | 2020-12-14 |  |
