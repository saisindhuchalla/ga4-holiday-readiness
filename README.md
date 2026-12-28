# Holiday readiness for an online store

**How should an online store prepare for its next holiday peak, so it wins more orders and has the stock to fill them?**

**Recommendation**

1. **Test guest checkout for first-time shoppers.** Those who create an account during checkout reach payment 55% of the time, against 77% of those who only see the sign-in page.
2. **Order holiday stock four weeks before Thanksgiving week.** By the time the rise shows in sales, new stock arrives too late.
3. **Protect 40 products from running out.** Eight of them looked sold out during the peak.
4. **Do not use free shipping to fix checkout.** At $75 it would need to win back 58% of the lost baskets that qualify.

![Two charts: first-time shoppers who create an account reach payment least often, and weekly units peak in December, after the last useful order date](docs/images/readme_main_chart.png)

**Main limit:** this is one holiday season (November 2020 to January 2021) in a sample that Google has altered to protect privacy. Reuse the method, not the exact numbers. The data shows where shoppers leave, not why, so the checkout advice is a test, not a launch.

Read next: the [one-page memo](docs/memo.md), or the [full findings](docs/findings.md).

By Sai Sindhu Challa, Senior Data Analyst. A personal project on public data, not work done for an employer or for Google.

## What the data showed

| Problem | Answer |
|---|---|
| P1. How big is the real checkout loss? | About 4,018 checkouts, not the 6,660 that reports show. The rest is automated-looking traffic, broken order records and unknowns |
| P2. Why do first-time shoppers give up before payment? | Creating an account is the strongest clue, on every device. A link, not proof |
| P3. Is the payment step worth fixing first? | No. It is worth about the same as the account step, which has a clearer cause |
| P4. What free-shipping threshold is safe? | None as a checkout fix, under all 48 sets of assumptions tested |
| P5. How early and how much to buy? | Four weeks before Thanksgiving week; 6 to 9 normal weeks of stock, by department |
| P6. When to stop reordering? | 9 November is the last normal date; 16 November for fast sellers only |
| P7. Which products must never run out? | About 40, chosen by sales before the peak |

An eighth problem, the size mix for clothing, was left out.

**Cleaning changed the answer.** On raw data, shoppers who only saw the sign-in page look *worse* than those who created an account (34% against 54%). That reverses once 2,004 automated-looking sessions are set aside. See [raw against clean](docs/raw_vs_clean.md).

## Dashboard

Built in Google Data Studio (formerly Looker Studio) from the CSV files in [dashboard/data](dashboard/data). The live report is private.

![Dashboard page on checkout loss, with a waterfall from all checkouts to real losses](docs/images/dashboard_checkout_loss.png)

![Dashboard page on holiday demand, with weekly units by department](docs/images/dashboard_holiday_demand.png)

![Dashboard page on the stock plan, with the units to buy for each protected product](docs/images/dashboard_stock_plan.png)

## Forecast comparison

Units sold per week, always predicting from the past only. WAPE is the total error as a share of sales; positive bias means the forecast was too high.

| Method | 1 week ahead: WAPE | Bias | 4 weeks ahead: WAPE | Bias |
|---|---|---|---|---|
| Same as last week | **36%** | -1% | 101% | 26% |
| Average of last 3 weeks | 51% | 2% | 94% | 25% |
| Exponential smoothing | 45% | 1% | **91%** | 22% |

Stock takes four weeks to arrive, and at that distance every method misses by at least 91% of sales. So the holiday stock is planned as one purchase, not a weekly reorder.

**The plan itself is not exact.** For the 40 products it was 26% above actual sales in total. Ten products that did not look sold out had a plan at least twice their peak sales; the dashboard marks them "Check first".

## Which assumptions change the answer?

The data holds no costs, margins or delivery times. These are stated assumptions: 40% margin, $7 shipping per order, 5% to 15% of lost checkouts won back, four weeks to receive stock, and leftovers sold at 50% off.

| Answer | What would change it |
|---|---|
| Test guest checkout | Not removing the automated-looking sessions: the finding reverses. Fifteen versions of the removal rule keep the share of checkouts reaching payment between 73% and 76% |
| Guest checkout is worth $6,400 to $19,300 over 86 days | The win-back rate. The value moves in line with it |
| No free shipping | A win-back above 15%. Even at 60% margin and $5 shipping, a $150 threshold needs 16% |
| Buy the plan with no extra | Leftovers at 70% off, or a season 30% weaker: buy 0.85 times the plan. A season 30% stronger: 1.55 times |
| Last order on 9 November | Delivery time. With two weeks instead of four, it moves to 23 November |

## How it works

```
Google's public GA4 data (BigQuery)
  -> dbt: 19 tables, 93 data tests          ga4_dbt/
  -> SQL: one file per business problem     analysis/queries/
  -> Python: forecast and A/B test plan     notebooks/
  -> CSV files -> dashboard and memo        dashboard/, docs/memo.md
```

- **Data:** `bigquery-public-data.ga4_obfuscated_sample_ecommerce` (Google Merchandise Store): 4.3 million events, 360,129 sessions, 4,918 valid orders.
- **Suspicious rows are flagged, not deleted,** so totals still reconcile to the source.
- **Tools:** SQL, BigQuery, dbt, Python (pandas, statsmodels), Data Studio, Git.

## Rebuild it

You need Python 3.9, the [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) and a Google Cloud project. The free BigQuery sandbox is enough, but it deletes tables after 60 days.

1. Install the packages.

   ```bash
   python3 -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt
   ```

2. Sign in to Google, and set your project ID.

   ```bash
   gcloud auth application-default login
   export GCP_PROJECT=your-gcp-project-id
   ```

3. Copy `ga4_dbt/profiles.example.yml` to `~/.dbt/profiles.yml` and put in your project ID.

4. Create the first cleaned tables. dbt uses them as an independent check on its own.

   ```bash
   bq --location=US mk --dataset $GCP_PROJECT:ga4_project
   for f in sql/0[1-4]*.sql; do bq query --project_id=$GCP_PROJECT --use_legacy_sql=false < $f; done
   ```

5. Build and test the tables, then answer the questions.

   ```bash
   (cd ga4_dbt && dbt build)
   python analysis/run_questions.py
   python dashboard/build_data.py
   ```

6. Open the two notebooks in `notebooks/`.

**Without Google Cloud:** every query result is saved in `analysis/results/`, so the dashboard data and the chart above still build. Run `python dashboard/build_data.py` and `python docs/make_readme_chart.py`.

## How I used AI, and how I checked it

I built this project with Claude, Anthropic's AI assistant, in Claude Code. Claude wrote most of the code and the first drafts of the documents. I set the direction: the holiday question, the rule that every problem must run from problem to queries to solution, the scope, and the approval of each assumption. I worked through it one step at a time and reviewed the dashboard chart by chart.

How the work was checked:

- **93 dbt tests,** including totals that must match Google's raw data.
- **Raw against clean:** the main questions were answered twice, once with no cleaning, to see what cleaning changes and why.
- **A second rule for automated traffic** that ignores whether anyone paid, so it could not favor the finding. It gave the same result.
- **Dashboard figures** compared with the saved query results.

Mistakes these checks caught:

- An early free-shipping estimate assumed every lost shopper would qualify. The win-back needed at $100 went from 13% to 44%.
- Unknown product sizes were being counted as kids' sizes. A test found them.
- Ranking products by peak sales hid the ones that had run out. Ranking by sales before the peak showed them.
- Sorting the dashboard table by order size exposed ten products the plan may over-order.

## Where things are

| Folder | What it holds |
|---|---|
| [docs](docs) | Memo, findings, [decision log](docs/decision_log.md), [data quality log](docs/data_quality_log.md), data dictionaries, [plan and status](docs/PROJECT_STATUS.md) |
| [ga4_dbt](ga4_dbt) | dbt models and tests |
| [sql](sql) | First cleaning, used as an independent check |
| [analysis](analysis) | One query file per problem, and every saved result |
| [notebooks](notebooks) | [Holiday buy forecast](notebooks/01_holiday_buy_forecast.ipynb) and [guest checkout test plan](notebooks/02_guest_checkout_test.ipynb) |
| [dashboard](dashboard) | Dashboard data and [build guide](dashboard/BUILD_GUIDE.md) |
