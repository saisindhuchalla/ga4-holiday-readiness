# Business question results

Run: 2026-12-26 19:49 UTC

## P3a_where_they_stop

**How far did payment-step shoppers without a purchase get?**

| furthest_point | sessions | pct |
|---|---|---|
| 1 Saw the order confirmation: probably bought, purchase not recorded | 85 | 4.6 |
| 2 Reached the review page, then stopped | 267 | 14.3 |
| 3 Went back from payment to the basket | 502 | 27 |
| 4 Stopped at the payment page | 1007 | 54.1 |

## P3b_is_it_a_technical_fault

**Is the loss concentrated in one browser or country, as a technical fault would be?**

| grouping_name | segment | payment_sessions | no_purchase_pct |
|---|---|---|---|
| All | All | 6454 | 28.8 |
| Browser | Chrome on desktop | 3168 | 28.3 |
| Browser | Safari on mobile | 1282 | 29.1 |
| Browser | Chrome on mobile | 1100 | 26.9 |
| Browser | Safari on desktop | 280 | 31.1 |
| Browser | <Other> on mobile | 119 | 26.1 |
| Browser | Edge on desktop | 114 | 36.8 |
| Browser | Android Webview on mobile | 106 | 36.8 |
| Browser | Firefox on desktop | 102 | 33.3 |
| Country | United States | 2811 | 28.4 |
| Country | India | 598 | 28.1 |
| Country | Canada | 521 | 29 |
| Country | United Kingdom | 191 | 23.6 |
| Country | France | 135 | 25.2 |
| Country | Spain | 124 | 26.6 |
| Country | Germany | 117 | 31.6 |
| Country | Taiwan | 115 | 35.7 |

## P3c_loss_by_basket_value

**Do smaller baskets give up more, and does that happen before payment or at payment?**

| estimated_basket | checkouts | lost_before_payment_pct | payment_sessions | lost_at_payment_pct |
|---|---|---|---|---|
| 1 under $25 | 2191 | 37.8 | 1363 | 40.9 |
| 2 $25-49 | 1672 | 20.3 | 1333 | 25.8 |
| 3 $50-74 | 846 | 13.7 | 730 | 20.5 |
| 4 $75-99 | 624 | 11.9 | 550 | 19.1 |
| 5 $100 and over | 799 | 15.9 | 672 | 17.1 |

## P3d_how_soon_do_they_return

**Of the shoppers lost at payment, how many buy later, and how soon?**

| lost_sessions | bought_within_a_day | bought_within_a_week | bought_later | bought_later_pct |
|---|---|---|---|---|
| 1861 | 209 | 342 | 443 | 23.8 |

## P3e_which_leak_first

**Which leak is worth more, if the same share of lost sessions were won back at each?**

| leak | lost_sessions | buys_later_anyway_pct | extra_orders_low | extra_orders_high | revenue_low_usd | revenue_high_usd |
|---|---|---|---|---|---|---|
| Before payment | 2157 | 7 | 71 | 214 | 4934 | 14803 |
| At payment | 1776 | 24.3 | 67 | 202 | 4651 | 13954 |
