# Business question results

Run: 2026-12-26 19:51 UTC

## P4a_basket_estimate_check

**Can the estimated basket value be trusted? Compare it with real revenue on completed orders.**

| orders_compared | median_estimate | median_actual | total_estimate_vs_actual | correlation |
|---|---|---|---|---|
| 3145 | 47 | 50 | 0.96 | 0.99 |

## P4b_break_even

**At each threshold, what share of the lost baskets that qualify must be won back to break even?**

| threshold_usd | orders_already_qualifying | pct_of_orders | cost_on_existing_orders_usd | lost_baskets_that_qualify | avg_lost_basket_usd | profit_per_order_won_usd | orders_needed | win_back_needed_pct |
|---|---|---|---|---|---|---|---|---|
| 0 | 3729 | 100 | 26103 | 2386 | 37.73 | 8.09 | 3226 | 135.2 |
| 25 | 2886 | 77.4 | 20202 | 1077 | 68.43 | 20.37 | 992 | 92.1 |
| 50 | 1781 | 47.8 | 12467 | 493 | 105.07 | 35.03 | 356 | 72.2 |
| 75 | 1123 | 30.1 | 7861 | 285 | 137.29 | 47.91 | 164 | 57.5 |
| 100 | 627 | 16.8 | 4389 | 153 | 180.24 | 65.1 | 67 | 44 |
| 150 | 311 | 8.3 | 2177 | 66 | 259.28 | 96.71 | 23 | 34.2 |

## P4c_result_at_5_10_15_pct

**What would the store gain or lose if 5%, 10% or 15% of qualifying lost baskets were won back?**

| threshold_usd | profit_at_5_pct | profit_at_10_pct | profit_at_15_pct |
|---|---|---|---|
| 0 | -25138 | -24173 | -23207 |
| 25 | -19105 | -18009 | -16912 |
| 50 | -11604 | -10740 | -9877 |
| 75 | -7178 | -6495 | -5812 |
| 100 | -3890 | -3391 | -2891 |
| 150 | -1858 | -1540 | -1221 |

## P4d_topping_up

**If shoppers just below a threshold add items to reach it, does that pay for their free shipping?**

| threshold_usd | orders_within_25_below | avg_extra_spend_to_reach | profit_per_top_up_usd |
|---|---|---|---|
| 50 | 1105 | 12.91 | -1.84 |
| 75 | 658 | 13.98 | -1.41 |
| 100 | 496 | 13.52 | -1.59 |
| 150 | 143 | 14.15 | -1.34 |

## P4e_sensitivity

**Do other margins or shipping costs change the answer? (win-back needed, in percent)**

| assumption | need_at_50 | need_at_75 | need_at_100 | need_at_150 |
|---|---|---|---|---|
| 30% margin, $5 shipping | 68 | 54 | 42 | 32 |
| 30% margin, $7 shipping | 103 | 81 | 61 | 47 |
| 30% margin, $10 shipping | 168 | 126 | 93 | 70 |
| 40% margin, $5 shipping | 49 | 39 | 30 | 24 |
| 40% margin, $7 shipping | 72 | 58 | 44 | 34 |
| 40% margin, $10 shipping | 113 | 88 | 66 | 50 |
| 50% margin, $5 shipping | 38 | 31 | 24 | 19 |
| 50% margin, $7 shipping | 56 | 45 | 34 | 27 |
| 50% margin, $10 shipping | 85 | 67 | 51 | 39 |
| 60% margin, $5 shipping | 31 | 25 | 20 | 16 |
| 60% margin, $7 shipping | 45 | 37 | 28 | 22 |
| 60% margin, $10 shipping | 68 | 54 | 42 | 32 |
