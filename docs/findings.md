# Findings

One section per business problem: the problem, the evidence, the solution, and how sure we are. Every number comes from the dbt tables and can be reproduced with the query file named in each section. The plan is in `PROJECT_STATUS.md`.

## P1. The store cannot trust its checkout numbers. How big is the real loss?

**Answer:** the reports show 6,660 checkouts lost. About 4,018 of them (60%) are real shoppers leaving. The other 40% is automated traffic and broken order tracking.

### Evidence

Run `python analysis/run_questions.py p1_` (queries in `analysis/queries/p1_checkout_loss.sql`).

| What happened to the 11,106 checkout sessions | Sessions |
|---|---|
| Placed a valid order | 4,446 |
| Looks automated, not a shopper | 2,004 |
| Bought, but the order record is broken | 399 |
| Unknown: no purchase seen, on days when orders were not recorded properly | 239 |
| **Real loss: left before payment** | **2,157** |
| **Real loss: reached payment, no purchase** | **1,861** |

- **The two losses are similar in size.** The raw numbers made leaving before payment look almost twice as big as the payment loss (4,293 against 2,367).
- **Some shoppers come back.** A later purchase follows 24% of the losses at payment, but only 7% of those before payment. About 3,420 of the 4,018 are not followed by a purchase by 31 January.
- **Checkout did not improve as much as it seems.** In the raw data, the share reaching payment climbs from 44% in early November to 74% in mid-December. Without automated sessions it goes from 69% to 77%. Most of the "improvement" is automated traffic stopping.

### Solution

1. **Report checkout without automated sessions.** Use 75% reaching payment and 51% ordering as the baseline, not 61% and 40%.
2. **Add three daily alerts.** Tested on this period, they would have fired on:

| Alert | Days fired | First day |
|---|---|---|
| Over 10% of checkouts look automated | 44 | 1 November |
| Fewer than 5 cart adds per 100 product views | 23 | 1 November |
| Over 30% of purchases have no order ID or revenue | 7 | 30 December |

The order alert catches the 26 January failure on its first day. Between 16 December and 25 January, the three alerts fire only once, on 30 December, when 41% of purchases really were broken.

3. **Ask the web team** what the automated traffic is (for example their own site testing), and what changed on 26 January.

**Owner:** web analytics lead. **Measure:** days between a tracking failure and someone noticing it.

### How sure are we?

- **High:** the size of the correction. Fifteen versions of the automated rule all put the share reaching payment between 73% and 76%.
- **Medium:** the alert limits. They were chosen after seeing this data, so they need checking on new data.
- **Unknown:** who runs the automated traffic, and why shoppers leave. The data shows neither.
- **Later check (P3):** 85 of the 1,861 payment losses saw the order confirmation page, so the real loss is slightly smaller, about 3,930.

## P2. First-time shoppers give up before payment. What should change for them?

**Answer:** having to create an account is the strongest clue. First-time shoppers who create one just before checkout reach payment 55% of the time, against 77% for those who only see the sign-in page. Trial guest checkout first.

### Evidence

Run `python analysis/run_questions.py p2_` (queries in `analysis/queries/p2_first_time_shoppers.sql`). Clean checkouts only.

- **The gap is everywhere.** 66% of first-time checkouts reach payment, against 82% of returning ones. It is about the same on desktop and mobile, and in the United States, India and Canada, so it is not a device or country fault.
- **Creating an account goes with giving up, for both groups:**

| Before checkout, the shopper | First-time: reach payment | Returning: reach payment |
|---|---|---|
| Saw no account page | 84% | 88% |
| Saw the sign-in page only | 77% | 88% |
| Created an account | **55%** | **62%** |

- **First-time shoppers do it twice as often:** 52% of them create an account, against 23% of returning shoppers. That difference alone accounts for about 43% of the gap.
- **More are lost one step earlier.** Of 5,015 first-time visits that go from the basket to the sign-in page, 2,215 (44%) never reach checkout. For returning shoppers it is 30%.
- **Most lost first-timers do not look for help.** After the information page, 47% end the visit and 18% go back to the basket. Only 3% open a help or policy page.

### Solution

1. **Trial guest checkout for first-time shoppers:** let them buy first and offer an account on the thank-you page.
2. **If guest checkout already exists,** make it the first and clearest option on the sign-in page. The data does not show whether it exists.
3. **If an account must stay,** carry the details just typed into the information page, so new shoppers do not start with an empty form.

**What it could be worth:** winning back 5% to 15% of first-time shoppers lost at the sign-in and information pages gives about 93 to 280 extra orders, or $6,400 to $19,300 in revenue over the 86 days. The 5% to 15% is an assumption, not a measurement.

**Owner:** checkout product manager. **Measure:** the share of first-time basket visits that reach payment.

### How sure are we?

- **High:** the gap is real and appears in every main segment.
- **Medium:** account creation matters. The link is strong, but it is not proof: people who create accounts may differ in other ways. The trial in Stage 4 is what would settle it.
- **Depends on the cleaning:** on raw data the result reverses, because about 2,000 automated-looking sessions stop after the sign-in page. A second removal rule that ignores payment gives the same answer as ours (81% against 55%). See `raw_vs_clean.md`.
- **Low:** the exact reason. An empty form, effort or lost trust are all possible.
- **Limit:** some visits to the sign-in page after the basket may have had nothing to do with buying, so 2,215 is an upper figure.

## P3. Shoppers reach the payment step and still do not buy. Is it worth fixing first?

**Answer:** no, fix the account step (P2) first. The two leaks are worth about the same, but P2 has a clearer cause, and the same change also helps shoppers lost at sign-in. At payment, the strongest clue is small baskets: under $25, 41% do not buy.

### Evidence

Run `python analysis/run_questions.py p3_` (queries in `analysis/queries/p3_payment_step.sql`). Clean sessions only.

- **29% of payment-step sessions show no purchase** (1,861 of 6,454). Of these, 85 saw the order confirmation page, so they probably bought and the purchase was not recorded. About 1,776 are really lost.
- **Most stop early:** 54% stop at the payment page and 27% go back to the basket. Only 14% stop at the final review page.
- **It does not look like a technical fault.** Every main browser loses 27% to 37%, and every main country 24% to 36%. A fault would normally show up in one place.
- **Small baskets are lost most:**

| Estimated basket | Lost before payment | Lost at payment |
|---|---|---|
| Under $25 | 38% | **41%** |
| $25 to $49 | 20% | 26% |
| $50 to $74 | 14% | 21% |
| $75 to $99 | 12% | 19% |
| $100 and over | 16% | 17% |

- **Many come back.** 24% buy later, about half of them within a day.
- **The two leaks are worth about the same,** if 5% to 15% of lost sessions were won back at each:

| Leak | Lost sessions | Extra orders | Extra revenue |
|---|---|---|---|
| Before payment | 2,157 | 71 to 214 | $4,900 to $14,800 |
| At payment | 1,776 | 67 to 202 | $4,700 to $14,000 |

These allow for shoppers who would have come back and bought anyway.

### Solution

1. **Fix the account step first** (P2). Then work on payment.
2. **Show the full cost, including shipping, in the basket.** If a shipping fee is what puts small baskets off, shoppers would see it before payment. Test it on baskets under $50.
3. **Send one reminder a day after an unfinished payment,** to shoppers who are signed in. Waiting a day avoids chasing those who come back on their own.
4. **Record payment errors.** Nothing in this data shows a declined card or a failed page, so a payment fault cannot be fully ruled out.

**Owner:** checkout product manager, with the payments team. **Measure:** the share of payment-step sessions that buy, by basket size.

### How sure are we?

- **High:** no single browser or country explains the loss.
- **Medium:** small baskets are lost more. Basket values are estimated from median selling prices and cover 24 November to 25 January only.
- **Low:** the reason. A shipping fee weighs more on a small basket, but small baskets may also just be less serious.
- **Assumption:** 5% to 15% won back, the same at both steps. If one step is easier to win back, it should go first.

## P4. Free shipping could win orders but lose money. What threshold is safe?

**Answer:** none of the thresholds tested pays for itself by winning back lost checkouts. Do not launch free shipping. If the store still wants to try it, trial it at $100 with a clear stopping rule.

### Evidence

Run `python analysis/run_questions.py p4_` (queries in `analysis/queries/p4_free_shipping.sql`). Period: 24 November to 25 January. Bulk baskets and orders are left out. Assumptions: 40% margin, $7 shipping per order, and customers pay for shipping today.

| Free shipping from | Existing orders that would get it | Cost on those orders | Lost baskets that qualify | Win-back needed |
|---|---|---|---|---|
| $50 | 1,781 (48%) | $12,467 | 493 | 72% |
| $75 | 1,123 (30%) | $7,861 | 285 | 58% |
| $100 | 627 (17%) | $4,389 | 153 | 44% |
| $150 | 311 (8%) | $2,177 | 66 | 34% |

- **It mostly pays for orders the store already wins.** At $75, 1,123 existing orders would stop paying for shipping, to reach only 285 lost baskets.
- **It misses the shoppers who leave most.** About 55% of lost baskets are under $25, below every sensible threshold.
- **At the assumed 5% to 15% win-back, every threshold loses money.** At $75 the loss is about $5,800 to $7,200; at $100, about $2,900 to $3,900.
- **Adding items to reach the threshold does not rescue it.** At a 40% margin, a shopper must add $17.50 to pay for $7 of shipping. Those within $25 of a threshold need only about $13 to $14, so each one loses the store about $1.50.
- **Other assumptions do not change this.** Across 48 combinations of margin (30% to 60%), shipping ($5 to $10) and threshold, the win-back needed is never below 16%.

### Solution

1. **Do not launch free shipping to fix checkout.** Fix the account step first (P2).
2. **Show the shipping cost in the basket instead** (P3). It costs nothing per order and reaches small baskets too.
3. **If the store wants a trial, use $100.** It needs about 67 extra orders of $100 or more in nine weeks, which is 11% more than today. Stop if large orders do not rise by at least that much.

**Owner:** ecommerce manager. **Measure:** profit per visitor after shipping, not number of orders.

### How sure are we?

- **High:** free shipping costs more than winning back lost checkouts would return, under every assumption tested.
- **Medium:** basket values. Estimates match real orders closely (96% of actual revenue, correlation 0.99), but lost baskets cannot be checked the same way.
- **Not covered:** advertising free shipping could bring in shoppers who never start checkout today. This data cannot measure that, which is the only good reason to run the trial.
- **Key assumption:** the store charges for shipping today. If it already ships some orders free, the cost is lower.
- **A trap avoided:** the first version included 19 bulk baskets, one worth an estimated $26,016. It made $100 look almost affordable (13% needed instead of 44%).

## P5. Demand almost triples before the holidays. How early and how much should the store buy?

**Answer:** have the stock in the warehouse by the Monday of Thanksgiving week, which means ordering four weeks earlier (26 October in 2020). Buy about 7.6 normal weeks of stock to cover the four peak weeks, with a different amount for each department.

### Evidence

Run `python analysis/run_questions.py p5_` (queries in `analysis/queries/p5_holiday_buy.sql`). Bulk lines and gift cards are left out. Normal weeks are 2 to 22 November; peak weeks are 23 November to 20 December.

- **The rise starts in Thanksgiving week.** Weekly units were 1.15 times normal on 22 November, 1.7 times by 29 November and 2.4 times in the week of 7 December.
- **It then drops fast.** The week of 21 December sold 893 units, below a normal week.
- **Departments rise by different amounts:**

| Department | Normal week | Average peak week | Busiest week | Units sold in the four peak weeks | Normal weeks of stock |
|---|---|---|---|---|---|
| Apparel | 507 | 1.9 times | 2.3 times | 3,809 | 7.5 |
| Lifestyle | 409 | 2.1 times | 2.8 times | 3,436 | 8.4 |
| Campus Collection | 144 | 2.3 times | 2.9 times | 1,307 | 9.1 |
| Stationery | 349 | 1.5 times | 1.8 times | 2,126 | 6.1 |

- **Price cuts do not explain it.** The average price per unit stayed between $16 and $18 throughout.

### Solution

1. **Order four weeks before Thanksgiving week,** so everything needed for the first peak week has arrived when the rise starts.
2. **Buy by department, not one flat uplift.** Multiply each department's normal weekly units by the last column. In 2020 that was 10,678 units, about $110,000 at cost (60% of the $183,000 they sold for).
3. **Split the delivery if the supplier allows it.** `P5e` gives the units for each week. Stock for the busiest week had to be ordered by 9 November.
4. **If unsure, buy slightly more, not less.** With the approved assumptions, a missed sale loses 40% of the price, while a leftover sold at half price loses only 10%. This ignores storage costs and assumes every leftover sells.
5. **Quote bulk orders separately.** In the peak weeks they added 758 units, 365 of them stationery.

**Owner:** inventory planner. **Measure:** share of peak days on which top products are in stock, and units left on 21 December.

### How sure are we?

- **High:** when the rise started and ended in 2020, and that departments differ.
- **Medium:** the size of the uplift. It depends on which weeks count as normal: apparel ranges from 1.6 to 2.4 times, Campus Collection from 1.5 to 3.1.
- **Low:** that next year will look the same. This is one season, in an unusual year (2020).
- **Limit:** the data shows sales, not demand. P6 found 47 products that look sold out during the peak, so the units above are too low, by up to about 1,100 units (10%).
- **Limit:** the order date falls before the data begins, so the normal week must come from the store's own October sales.
- **Settled in Stage 4:** buy the plan, with no extra on top. This replaces point 4 above; see the Stage 4 section.

## P6. Demand collapses after the peak. When should the store stop reordering?

**Answer:** place the last holiday order by 9 November, or 16 November at the very latest. Anything ordered from 23 November arrives after the peak. A second problem showed up on the way: 47 products look sold out during the peak while shoppers were still adding them to carts.

### Evidence

Run `python analysis/run_questions.py p6_` (queries in `analysis/queries/p6_stop_reordering.sql`). Bulk lines and gift cards are left out. Orders are assumed to take four weeks to arrive.

- **Demand falls off a cliff on Saturday 19 December.** Friday 18 December sold 396 units, Saturday 139 and Sunday 75.
- **When the rise becomes visible, it is already too late to reorder:**

| Order placed | Stock arrives | Sales in the week before ordering | Peak units left to sell |
|---|---|---|---|
| 9 November | 7 December | 0.9 times normal | 5,895 (55%) |
| 16 November | 14 December | 1.0 times normal | 2,542 (24%) |
| 23 November | 21 December | 1.15 times normal | 0 |

- **47 products look sold out during the peak.** They kept getting cart adds but almost never reached checkout and never sold. Example: Google Clear Pen 4-Pack sold 444 units, then none from 17 December, despite 109 more cart adds. Over all 55 products found from 26 November to 25 January, 4,038 cart adds led to only 22 checkouts.
- **The peak sales missed are worth up to about $13,600** (1,115 units, about 10% of peak units).
- **Some low January sales are a stock problem, not a demand problem.** Of the popular products, 12 looked sold out for part of January.
- **Leftovers clear quickly at department level.** Selling an extra 10% of the peak buy would take 1 to 1.5 weeks at January's pace, and an extra 25% about 2.5 to 4 weeks.

### Solution

1. **Set 9 November as the normal last-order date** (two weeks before Thanksgiving week). Allow 16 November only for fast sellers. For other years, count back five weeks from the Monday of the last strong week (14 December in 2020).
2. **Do not wait for the rise before ordering.** The holiday buy must be decided on a plan, not on current sales.
3. **Add a sold-out alert:** a product with 20 or more cart adds and no sale in 7 days. It needs only data the store already collects.
4. **Do not clear a slow product before checking its stock.** Google Decal and YouTube Play Mug sold nothing in January but look sold out, not unwanted.
5. **Clear early, from 19 December,** products that slowed with few cart adds: Google Land & Sea Cotton Cap, Google Crew Combed Cotton Sock, Google Crew Striped Athletic Sock and Google Camp Mug Gray.
6. **Keep reordering** the products that held up in January, such as Google Pen White, Google Metallic Notebook Set and Google Laptop and Cell Phone Stickers.

**Owner:** inventory planner. **Measure:** days sold out for the top products during the peak, and units left in January.

### How sure are we?

- **High:** when demand fell, and the last-order date for a four-week lead time.
- **Medium:** that these products were sold out. GA4 holds no stock levels, so this is inferred. Several started selling again in January, which fits a restock. Stricter or looser rules still flag 37 to 54 products.
- **Low:** the value of missed sales. It is an upper figure, because some shoppers bought something else.
- **Limit:** a product can be sold out in one size only. Google Crewneck Sweatshirt Navy had 146 cart adds in January and about 13 sales, so check its sizes before clearing it.
- **Assumption:** four weeks to receive stock. With two weeks, the last-order date moves to 23 November.

## P7. A small group of products brings in most of the money. Which ones must never run out?

**Answer:** protect about 40 products. In the peak, 31 products (9%) brought in half the revenue. A list of 40 chosen from November sales would have covered 47% of peak revenue, against 57% for a perfect list. Of those 40, 8 looked sold out during the peak.

### Evidence

Run `python analysis/run_questions.py p7_` (queries in `analysis/queries/p7_never_run_out.sql`). Bulk lines and gift cards are left out.

| Group | Products | Share of products | Share of peak revenue | Revenue per product |
|---|---|---|---|---|
| A: first half of revenue | 31 | 9% | 50% | $2,963 |
| B: next 30% | 74 | 21% | 30% | $743 |
| C: the rest | 255 | 71% | 20% | $143 |

- **Clothing leads.** The top four are Google Crewneck Sweatshirt Navy, Google Zip Hoodie F/C, Super G Unisex Joggers and Google Badge Heavyweight Pullover Black.
- **Most of the list can be known in advance.** Of the 40 best sellers by revenue in November, 28 (70%) were also in the peak top 40. Two halves of the same peak agree on 33 (83%), so some movement is just chance.
- **Some winners cannot be seen coming.** Google Incognito Techpack V2 ranked 78th in November and 12th in the peak. Google Flat Front Bag Grey went from 110th to 31st.
- **Important products did run out.** 8 of the November top 40 looked sold out during the peak, for 102 product-days in total. The sales missed are worth up to about $6,900, more than half of the total for all products.
- **Single products are harder to plan than groups.** A typical top product's busiest peak week was 1.7 times its average peak week; for group A as a whole it was 1.27 times.

### Solution

1. **Set three service levels.** A: never run out, check stock every day in the peak. B: check weekly. C: buy once and let it sell out.
2. **Build the list from two sources:** last year's peak top sellers (`P7d` lists the 31) and the best 40 from the latest three weeks. The first catches holiday-only winners, the second catches new products.
3. **Hold extra stock on the top 40 only, and keep it moderate.** An extra 25% costs about $12,900 to buy. If none of it sold at full price, the loss would be about $2,100; the profit missed by running out was up to about $2,750. That is close. **Stage 4 settled it: buy the plan, with no extra on top.**
4. **Start with the 8 that ran out,** such as Google Crewneck Sweatshirt Green, Google Camp Mug Ivory and Google Leather Strap Hat Blue.
5. **Do not spend planning time on group C.** 255 products bring in only 20% of revenue.

**Owner:** inventory planner. **Measure:** days sold out for the top 40 during the peak; the target is zero.

### How sure are we?

- **High:** revenue is concentrated in a few products. No single order line makes up more than 23% of any group A product's revenue.
- **Medium:** which products ran out. This is inferred (see P6).
- **Low:** that the same names will lead next year. Products change, so reuse the method, not the list.
- **Limit:** the combined list in step 2 is not tested, because the data holds only one peak.
- **Limit:** the list uses November sales, but the holiday order is placed in late October. The store would use its October sales.
- **A trap avoided:** ranking by peak sales showed only 2 of 31 top products sold out (6%). Products that run out earn less and fall down that list. Ranking by sales before the peak gave 20%.

## Stage 4. Forecast and test plan (Python)

### Holiday buy (`notebooks/01_holiday_buy_forecast.ipynb`)

**Decision:** buy the P5 plan for the 40 protected products, with no extra on top.

- **A weekly forecast cannot do this job.** Four weeks ahead, the best simple method misses by 91% of sales. One week ahead it misses by 36%.
- **The plan is far from exact.** It was 26% too high for the 40 in total, because products picked for a good November tend to fall back towards average. Still, 15 of the 40 sold more than planned.
- **On paper, 1.2 times the plan costs least.** It saves only about $750, needs $12,700 more cash and leaves 9.5 weeks of leftovers instead of 7.
- **The leftover price matters most.** If leftovers go at 70% off instead of 50%, the best size falls to 0.85 times the plan.
- **Limit:** one season. The department multiples come from the same peak they are tested on, so a new year would be less accurate.

### Guest checkout test (`notebooks/02_guest_checkout_test.ipynb`)

**Decision:** test guest checkout on first-time visitors before launching it.

- **The gap is not chance.** First-time shoppers who create an account are 23 points less likely to reach payment (95% range 19 to 26). Comparing like with like on device, country, channel and week leaves 22 points. This is still a link, not proof.
- **The test:** 4,150 first-time visitors, split 50/50, measured on orders (28.4% today). That is about 9 weeks at average traffic and up to 18 in quiet periods.
- **What it can show:** a gain of 4 points or more. P2 suggests 1.6 to 4.7 points, so a small gain could be missed.
- **Look once, at the end.** In a simulation, checking daily raised false alarms from 5% to 26%.
- **No real test was run.** The simulation checks the plan, not whether guest checkout works.
