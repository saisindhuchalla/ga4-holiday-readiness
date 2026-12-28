# Business question results

Run: 2026-12-26 21:44 UTC

## SRC1_totals

**Do the clean tables hold the same data as the raw dataset?**

| n | total | raw_dataset | clean_tables |
|---|---|---|---|
| 1 | Events | 4295584 | 4295584 |
| 2 | Users | 270154 | 270154 |
| 3 | Sessions | 360129 | 360129 |
| 4 | Orders (raw: purchase events) | 5692 | 4918 |
| 5 | Revenue, USD | 362165 | 340145 |

## SRC2_checkout_answers

**Do the checkout answers (P1 to P3) change on raw data?**

| n | answer | raw_dataset | clean_tables |
|---|---|---|---|
| 1 | P1 Checkouts that reach payment, % | 61.3 | 75 |
| 2 | P1 Checkouts lost before payment | 4293 | 2157 |
| 3 | P2 First-time shoppers reaching payment, % | 43.9 | 66.3 |
| 4 | P2 Returning shoppers reaching payment, % | 81.6 | 81.7 |
| 5 | P2 First-time, sign-in page only, reaching payment, % | 33.7 | 77.4 |
| 6 | P2 First-time, created an account, reaching payment, % | 54.2 | 54.7 |
| 7 | P3 Payment sessions with no purchase, % | 28.9 | 28.8 |

## SRC3_order_and_stock_answers

**Do the order and stock answers (P4 to P7) change on raw data?**

| n | answer | raw_dataset | clean_tables |
|---|---|---|---|
| 1 | P4 Orders of $100 or more, % | 16.4 | 16.8 |
| 2 | P5 Average peak week against a normal week, times | 1.64 | 1.89 |
| 3 | P5 Units sold in the four peak weeks | 11988 | 10678 |
| 4 | P6 Units in the week after the peak (21 December) | 1024 | 893 |
| 5 | P7 Products bringing 80% of peak revenue | 108 | 105 |
| 6 | P6 Cart adds counted | 667426 | 37257 |

## SRC4_does_p2_depend_on_our_rule

**Does the account finding (P2) survive a removal rule that ignores whether anyone paid?**

| rule | sign_in_only | sign_in_only_reach_payment_pct | created_account | created_account_reach_payment_pct |
|---|---|---|---|---|
| 1 Remove nothing | 3453 | 32.6 | 1947 | 54.7 |
| 2 Our rule: repeated page routes | 1454 | 77.4 | 1947 | 54.7 |
| 3 Remove every session that saw the cap, paid or not | 1371 | 81.3 | 1909 | 54.8 |
