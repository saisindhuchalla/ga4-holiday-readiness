# Project plan and status

Last updated: 2026-12-27

This file is the single source of truth. If another file describes a different plan, this one wins. Decisions and their reasons are in `docs/decision_log.md`.

## The question

> **How should the store prepare for its next holiday peak, so it wins more orders and has the stock to fill them?**

The project finds problems in the store's data, proves each one with queries, and gives the store a solution. The reader is an ecommerce manager; the checkout and inventory managers own the actions.

Author: Sai Sindhu Challa, Senior Data Analyst. A personal project on public data, not work done for an employer.

**Data:** `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, 1 Nov 2020 to 31 Jan 2021 (Google Merchandise Store, 92 days).

## The eight business problems

Every problem follows the same path: **problem, queries that prove it, solution**. The numbers are first looks from 2026-12-26 and will be confirmed in Stage 3. The solutions are what we expect to recommend; if the queries disagree, the solution changes.

### Winning more orders

**P1. The store cannot trust its own checkout numbers. How big is the real loss?**
- *Problem:* 2,004 of the 4,293 sessions lost before payment look automated, cart events are missing or patchy on the first 25 days, and most purchases from 26 January have no order ID or revenue.
- *Queries:* sessions sharing an identical page path; events per day; checkout rates with and without the flagged sessions.
- *Solution:* filter automated traffic out of reports, and set a daily alert for when an event stops arriving.
- *Answered (2026-12-26):* of 6,660 checkouts that look lost, about 4,018 are real. See `findings.md`.

**P2. First-time shoppers give up before payment. What should change for them?**
- *Problem:* 66% of first-time checkout sessions reach payment, against 82% of returning ones (automated sessions removed).
- *Queries:* the gap by device, country and channel; what lost shoppers do next (back to the basket, keep browsing, leave); whether they return and buy.
- *Solution:* trial a shorter information page or guest checkout for new shoppers, whichever the evidence supports. The data shows where they leave, not why.
- *Answered (2026-12-26):* creating an account before checkout is the strongest clue (55% reach payment, against 77% who only see the sign-in page). Trial guest checkout. See `findings.md`.

**P3. Shoppers reach the payment step and still do not buy. Is it worth fixing first?**
- *Problem:* up to 25 January, 1,863 of 6,456 payment-step sessions (29%) show no purchase.
- *Queries:* the loss by device, browser, country and week; repeated payment attempts in one session; orders lost here against orders lost in P2.
- *Solution:* rank the two leaks by money and name the one to fix first. If one browser or country stands out, check payment errors there.
- *Answered (2026-12-26):* both leaks are worth about the same, so fix the account step (P2) first. No browser or country stands out; baskets under $25 are lost most (41%). See `findings.md`.

**P4. Free shipping could win orders but lose money. What threshold is safe?**
- *Problem:* free shipping is paid on every order above the threshold, including those the store would win anyway.
- *Queries:* orders at and just below each threshold; cost of free shipping on orders that already qualify; estimated value of abandoned carts.
- *Solution:* a threshold to trial, or advice not to offer free shipping.
- *Answered (2026-12-26):* do not launch it. It would need to win back 44% of qualifying lost baskets at $100 and 58% at $75, against an assumed 5% to 15%. The earlier first look (13% and 23%) wrongly assumed that every lost session would qualify. See `findings.md`.

### Having the right stock

**P5. Demand almost triples before the holidays. How early and how much should the store buy?**
- *Problem:* weekly units (without bulk lines) went from 1,237 in the week of 2 November to 3,383 in the week of 7 December.
- *Queries:* weekly units by department; week-on-week growth; peak week against a normal week.
- *Solution:* a buying calendar with an order date and an uplift for each department.
- *Answered (2026-12-26):* order four weeks before Thanksgiving week and buy 6 to 9 normal weeks of stock, depending on the department. Weekly counts in `findings.md` are slightly lower than above because gift cards are left out.

**P6. Demand collapses after the peak. When should the store stop reordering?**
- *Problem:* weekly units fell from 3,383 to 895 within two weeks.
- *Queries:* the last strong week for each department; products that kept selling in January against products that stopped.
- *Solution:* a last-order date, and a short list of products to clear early.
- *Answered (2026-12-26):* last order by 9 November, 16 November at the latest. Also found 47 products that look sold out during the peak. See `findings.md`.

**P7. A few products carry most of the revenue. Which ones must never run out?**
- *Problem:* about 122 of 394 products bring 80% of revenue.
- *Queries:* products ranked by revenue and by how steady their sales are; days when a steady seller suddenly shows no sales.
- *Solution:* a three-group list: protect, normal, and do not restock. Sales gaps are only possible stock-outs, because there is no stock data.
- *Answered (2026-12-26):* protect about 40 products, chosen before the peak; 8 of them looked sold out during it. In the peak alone, 105 of 360 products brought 80% of revenue. See `findings.md`.

**P8. Clothing sells unevenly by size. What size mix should each order use?**
- *Problem:* on clean orders, M and L make up 51% of adult-size units, while 3XL is 2%.
- *Queries:* size share by product type, on clean orders; whether the mix changes at the peak.
- *Solution:* a size split to use for each clothing order.

## Stages

### Stage 1. Define the project and dataset (done 2026-12-26)
- **Done:** `docs/stage1_framing.md` holds the question, who decides, what a wrong choice costs, what the dataset can and cannot show, and the approved assumptions.

### Stage 2. Clean the data and build the tables in dbt (done 2026-12-26)
- **Starting point:** star schema with 16 tables and 66 passing tests. Totals reconcile to 360,129 sessions, 4,918 orders and $340,145.
- **Step 1 done (2026-12-26):** `is_automated` is in `fct_sessions`. It marks 2,004 sessions, and none of them reached payment or ordered. Without them, 74.9% of checkout sessions reach payment instead of 61.3%.
- **Step 2 done (2026-12-26):** `dim_date` has two flags. `has_reliable_cart_data` is true from 26 November (67 days); use it for every cart metric. `has_complete_orders` is true until 25 January (86 days, 4,870 orders, $337,994); use it for orders, demand and the payment leak.
- **Step 3 done (2026-12-26):** `add_to_carts` in `fct_product_daily` now counts only the product that was added, without automated sessions (35,790). About 36% of cart events mark no product, so use these counts to compare products, not weeks. `is_bulk_line` in `fct_order_items` and `has_bulk_line` in `fct_orders` mark lines of 20 or more units (55 lines, 1,880 units, 33 orders).
- **Step 4 done (2026-12-26):** shipping labels and item variants are trimmed. `fct_order_items` now has `item_variant` and `size_type` (adult, kids, color, one option).
- **Step 5 done (2026-12-26):** the full build passed, 17 tables and 85 tests, and the totals are unchanged. Stage 3 later added product departments: 18 tables and 90 tests, then sold-out periods: 19 tables and 93 tests, all passing.
- **Rule:** flag rows, do not delete them, so totals still reconcile. Add a dbt test for each new flag.
- **Rule for "automated":** the same full page path in 5 or more checkout sessions, with 6 or more pages. Other limits (2 to 20 sessions, 4 to 8 pages) flag 1,806 to 2,120 sessions and give 73.3% to 75.8%, so the conclusion does not depend on the exact rule. The limits are variables in `dbt_project.yml`.
- **Done when:** the build passes and the first-look numbers above are reproduced from the tables.

### Stage 3. Answer the business problems with SQL (P1 to P7 done; P8 left out for now)
- **Do:** write one query file per problem, P1 to P8. For each, record the problem, the evidence, the solution, and how sure we are.
- **Order:** P1 first, because it changes the numbers behind P2 to P4. Then P2 to P4, then P5 to P8.
- **Done when:** every problem has a solution a manager could act on, or an honest "the data cannot support one".

### Stage 4. Forecast and test in Python (done 2026-12-26)
- **Result:** buy the plan for the 40 protected products with no extra on top, and test guest checkout on 4,150 first-time visitors before launching it. See `findings.md`. The figures in the two plan lines below were first looks and are replaced by the notebooks.
Two notebooks, each picking up a problem that SQL alone cannot finish.
- **Notebook A, demand forecast (P5, P6):** compare "same as last week", a recent average and exponential smoothing, always predicting from the past only. Report WAPE (total error as a share of sales) and bias. First look: the best misses by 108% per product and 57% for the whole store, because there are only 12 usable weeks and one peak. So the notebook also compares low, middle and high holiday buys by profit lost from running out plus the cost of leftovers.
- **Notebook B, A/B test case (P2 to P4):** test whether the gaps found are larger than chance, then design the trial for the chosen fix: who sees it, how many sessions, how long, and when to stop. Moving 74.9% to 77.9% needs about 3,140 sessions per group, roughly 64 days. A real test cannot be run on past data, so simulate it and label it a simulation.
- **Done when:** each notebook has run on the real data and ends with a decision.

### Stage 5. Visualise and report (done 2026-12-26)
- **Done 2026-12-26:** the memo (`docs/memo.md`), the dashboard data (`dashboard/data/`), the layout (`dashboard/BUILD_GUIDE.md`) and the three-page dashboard "Holiday readiness" in Google Data Studio (the new name for Looker Studio). Its figures were checked against the data files. The report is private. Charts were revised after a review on 2026-12-27; the README shows pictures of it.
- **Do:** build a Looker Studio dashboard with three pages: checkout loss, holiday demand, and stock plan. Write a one-page memo: problem, solution, value, risks, trial plan.
- **Done when:** a manager can find each problem and its solution without help.

### Stage 6. Publish on GitHub and document (done 2026-12-27)
- **Do:** write the README, whose first screen holds the question, the recommendation, one chart and the main limit. Finish the decision log and data dictionary, add "How I used AI, and how I checked it", remove old drafts, and check for the project ID and credentials.
- **Done when:** someone else can follow the README and rebuild the project.

## Assumptions to state

These are made up and not Google figures: 40% margin; $7 shipping per order; 5% to 15% of lost sessions can be won back; stock arrives 4 weeks after ordering; leftovers sell at 50% off in January.

At 5% to 15%, winning back shoppers lost before payment gives about 82 to 247 orders, or $5,700 to $17,100 in revenue over the 92 days.

## Limits to state

- One holiday season, from 2020, in an obfuscated sample. It shows how demand behaved, not what next year will bring.
- No stock levels, delivery times, costs or shipping charges.
- It shows where shoppers leave, not why. Call causes "possible" and say what internal data would confirm them.
- The automated-traffic flag is a judgment from identical page paths; the source is unknown.
- Neither trial can be run on public data.

## Required outputs

- [x] One-page memo: problem, solution, value, risks, trial plan
- [x] Looker Studio dashboard (Power BI Desktop needs Windows): checkout loss, holiday demand, stock plan
- [x] GitHub repository: code, dbt models and tests, README, decision log. The first screen of the README holds the question, recommendation, one chart and the main limit
- [x] Forecast comparison table with WAPE and bias
- [x] Sensitivity note: which assumption flips each answer
- [x] "How I used AI, and how I checked it" section

## Tools

Used: SQL, BigQuery, dbt, Python (pandas, statsmodels), Looker Studio, Git. Left out on purpose: Airflow, Spark, Snowflake, XGBoost and Prophet. The project does not need them.

## Where things live

- `docs/`: this plan, the Stage 1 page, decision log, data quality log and data dictionaries.
- `sql/`: first cleaning, builds the hand-made tables in `ga4_project`. `ga4_dbt/`: models and tests, builds `ga4_dataset`.
- `analysis/queries/`: one file per problem (Stage 3), run by `analysis/run_questions.py`. `notebooks/`: Stage 4.
- BigQuery sandbox tables expire after 60 days; rebuild them from this code.
- Python 3.9, packages in `requirements.txt`. Mac only.
- The earlier 30-question version is in the separate folder `ga4-ecommerce-analytics`. It writes to the same BigQuery datasets, so do not run dbt there any more.

## Safety

Never commit Google credentials, `profiles.yml` or `*.json` key files. The project ID is not in this repo; keep it that way.
