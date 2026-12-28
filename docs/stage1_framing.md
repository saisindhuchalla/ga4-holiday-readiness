# Stage 1: The project and the dataset

*Approved by the author on 2026-12-26.*

## The business question

How should the store prepare for its next holiday peak, so it wins more orders and has the stock to fill them?

## Who decides, and what

- **Ecommerce manager:** approves the overall plan.
- **Checkout product manager:** which one checkout fix to trial first (problems P1 to P4).
- **Inventory manager:** what to buy before the peak, how much, and when to stop (problems P5 to P8).

## What a wrong choice costs

- **Fixing the wrong checkout step:** weeks of work, while shoppers keep leaving somewhere else.
- **Free shipping set too low:** the store pays shipping on orders it would have won anyway.
- **Buying too little:** lost sales in the busiest weeks, which cannot be recovered later.
- **Buying too much:** leftovers sold at a discount in January.

## The dataset

- **Source:** `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, published by Google.
- **Store:** Google Merchandise Store, an online shop for Google-branded goods.
- **Period:** 1 November 2020 to 31 January 2021 (92 days, one holiday season).
- **Size:** 4,295,584 events, 360,129 sessions, 270,154 users, 4,918 valid orders, $340,145 revenue.
- **One raw row:** one event, such as a page view, an add to cart or a purchase, with its details nested inside.

**It can show:** what visitors did, in what order, on which device, and what they bought.

**It cannot show:** why they left, stock levels, delivery times, costs, profit or shipping charges.

**Known problems:** automated-looking sessions, cart events missing or patchy before 26 November, incomplete orders from 26 January, and some values hidden by Google. Details are in `data_quality_log.md`.

## Assumptions

None of these are in the data. They are working values, and Stage 4 will test whether changing them changes the answer.

| Assumption | Working value |
|---|---|
| Profit margin | 40% of the selling price |
| Shipping cost per order | $7 |
| Lost checkout sessions that a fix could win back | 5% to 15% |
| Time from ordering stock to receiving it | 4 weeks |
| Price of leftover stock in January | 50% off |

## What success looks like

- **Checkout:** a larger share of real shoppers go from the information page to payment, without lowering profit per visitor.
- **Stocking:** fewer lost sales at the peak, without more leftover stock in January.
- **Do nothing if:** the likely gain is smaller than the cost under most reasonable assumptions.
