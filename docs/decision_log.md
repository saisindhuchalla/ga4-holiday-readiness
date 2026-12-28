# Decision log

One line per choice: what was chosen, why, and what was rejected.

| Date | Stage | Chosen | Why | Rejected |
|---|---|---|---|---|
| 2026-12-24 | Plan | One business decision instead of 30 broad questions | The 30 describe the store but do not end in an action | Extending the 30-question plan |
| 2026-12-26 | Plan | Two linked decisions, checkout and stocking | Winning orders only helps if there is stock to fill them | Checkout only; adding promotions and customer offers in depth |
| 2026-12-26 | 2 | Flag automated-looking sessions, keep the rows. Rule: same page path in 5+ checkout sessions, 6+ pages | 2,004 of 4,293 sessions lost before payment follow repeated page paths and none reach payment | Leaving them in; deleting them; a limit of 2 or 3 sessions, which also catches real buyers |
| 2026-12-26 | 2 | Treat orders from 26 January as incomplete, flagged by day in `dim_date` | 232 of the 450 rejected purchases fall in the last six days | Reading the late-January drop as falling demand |
| 2026-12-26 | 4 | No XGBoost or Prophet | 12 usable weeks and one peak; even the best simple method misses by 108% per product | Copying the method of a project with five years of data |
| 2026-12-26 | 4 | Treat holiday stock as a one-time buy | Weekly forecasts are too weak to drive a weekly reorder rule | Weekly safety-stock formula |
| 2026-12-26 | Plan | Six stages, and eight problems that each run problem, queries, solution | Set by the author: questions should uncover a problem and give the business a solution, not only describe the data | Seven stages with ten questions |
| 2026-12-26 | 1 | Assumptions: 40% margin, $7 shipping, 5% to 15% of lost checkouts won back, 4 weeks to receive stock, leftovers at 50% off (approved) | None are in the data, and the money answers need them; Stage 4 tests whether changing them changes the answer | Leaving money out of the recommendation |
| 2026-12-26 | 1 | Start a new project folder (approved) | Keeps old questions, results and the project ID out of the published history | Cleaning up the old folder |
| 2026-12-26 | 2 | Trust cart data only from 26 November | Cart events are missing on 18 earlier days and patchy on 7 more | Dropping only the 18 empty days; filling the gaps with estimates |
| 2026-12-26 | 2 | Count a cart add only when the event marks the product added | The event lists about 12 products from the page; counting all of them gave 667,426 instead of about 36,000 | Counting every listed product; guessing the product in the 36% of events that mark none |
| 2026-12-26 | 2 | Bulk means 20 or more units of one product on one order line | These 55 lines are 9% of units and would distort demand for single products | Judging by the whole order, which also catches shoppers buying many different items |
| 2026-12-26 | 2 | Send unknown item variants to `other` | The first version sent anything unknown to `kids`; a test caught 17 placeholders such as "Choose Size" | A catch-all that hides new values |
| 2026-12-26 | 3 | Count a session as really lost only if it is not automated, shows no purchase event, and falls on a day with complete orders | A broken order record is a tracking fault, not a lost shopper | Counting every checkout without a valid order as lost |
| 2026-12-26 | 3 | Recommend trialling guest checkout before a shorter form | Giving up goes with creating an account, on every device and in both shopper groups | A mobile fix (no device gap); a shorter form first (no direct evidence for it) |
| 2026-12-26 | 3 | Fix the account step before the payment step | Similar value ($4,900 to $14,800 against $4,700 to $14,000), but the account step has a clearer cause and also helps shoppers lost at sign-in | Starting at payment; choosing by number of lost sessions alone |
| 2026-12-26 | 3 | Advise against free shipping as a checkout fix | It loses money at every threshold at a 5% to 15% win-back, under all 48 assumption sets | Launching at $75 or $100; counting on shoppers adding items to reach the threshold |
| 2026-12-26 | 3 | Leave bulk baskets out of the free shipping sums | 19 bulk baskets, one estimated at $26,016, cut the win-back needed at $100 from 44% to 13% | Using plain averages that a few baskets dominate |
| 2026-12-26 | 3 | Plan the holiday buy by department, against the average of the three weeks before Thanksgiving week | Uplift differs from 1.5 to 2.3 times, and one week alone is too noisy as a baseline | One flat uplift; buying by product, because the best simple forecast misses by 108% per product |
| 2026-12-26 | 3 | Set the last holiday order at 9 November | 55% of peak units are still to come when it arrives; an order on 23 November arrives after the peak | Waiting for sales to rise first; 16 November as the normal date, with only 24% left |
| 2026-12-26 | 3 | Infer sold-out periods from cart adds without checkouts | GA4 has no stock levels, and 5 to 10 day rules give a similar list | Reading zero sales as zero demand |
| 2026-12-26 | 3 | Protect about 40 products, ranked by sales before the peak | They cover 47% of peak revenue and can be named before ordering; 8 of them looked sold out | Ranking by peak sales, which hides products that ran out; protecting every product |
| 2026-12-26 | 4 | Buy the plan for the 40 protected products, with no extra on top | 1.2 times the plan saves only about $750 but needs $12,700 more cash and leaves 9.5 weeks of leftovers | The model's cheapest size (1.2); a weekly forecast, which misses by 91% four weeks ahead |
| 2026-12-26 | 4 | Test guest checkout on first-time visitors from the sign-in page onwards, measured on orders | It includes the people the sign-in page stops, and orders are what the store wants | Counting only those who reach checkout; measuring payment reach only |
| 2026-12-26 | 4 | Look at the test once, at 4,150 visitors | Daily checks raise false alarms from 5% to 26% in the simulation | Stopping at the first good result |
| 2026-12-26 | 3 | Answer business questions on the clean tables, and publish the raw answers beside them | Raw counts $22,020 twice and reverses P2 because of automated-looking sessions; a payment-blind rule confirms the clean result | Raw data as the main source; showing only the clean numbers |
| 2026-12-26 | 5 | Feed the dashboard from saved CSV files | BigQuery sandbox tables expire on 24 February 2027 and would break a live link | Connecting the dashboard to BigQuery |
| 2026-12-27 | 5 | Show checkout outcomes as a waterfall that ends at 4,018 real losses | It shows how much of the apparent loss is not real, which the bar chart hid | Bar chart; stacked bar |
| 2026-12-27 | 5 | Keep the weekly units chart as stacked columns | All departments peak in the same week, and the store total supports the advice | One line per department |
| 2026-12-27 | 5 | Sort the product table by units to buy, and explain Rank in its title | The page is for the person placing orders; Rank is sales before the peak, not a risk score | Sorting by rank |
| 2026-12-27 | 5 | Flag 10 products "Check first" and leave their planned quantities unchanged | Each plan is at least twice peak sales with no sign of a sell-out; cutting the plan with peak sales would use information the store did not have when ordering | Lowering the quantities; no flag |
| 2026-12-27 | 6 | Show pictures of the dashboard and keep the live report private | Readers see it without the report or the Google account behind it being opened up | A public link |
