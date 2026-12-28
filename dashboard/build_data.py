"""Turn the saved query results into small, tidy CSV files for the dashboard.

Run after `python analysis/run_questions.py`. It only reads analysis/results, so it also works
after the BigQuery sandbox tables expire.
"""
import pathlib

import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES, OUT = ROOT / "analysis" / "results", ROOT / "dashboard" / "data"
OUT.mkdir(parents=True, exist_ok=True)


def read(name):
    return pd.read_csv(RES / f"{name}.csv")


def save(df, name):
    df.to_csv(OUT / f"{name}.csv", index=False)
    print(f"{name}.csv: {len(df)} rows")


# Page 1: checkout. Percentages are stored as fractions (0.75) so the dashboard can format them as %.
outcome = read("P1b_where_checkouts_end")
labels = ["Ordered", "Not real: looks automated", "Bought, record broken", "Unknown: from 26 January",
          "Lost before payment", "Lost at payment"]
outcome.insert(0, "sort_order", range(1, 7))
outcome["outcome"] = labels
outcome["share_of_checkouts"] = (outcome.sessions / outcome.sessions.sum()).round(4)
save(outcome[["sort_order", "outcome", "sessions", "share_of_checkouts"]], "1_checkout_outcomes")

# Waterfall: start at every checkout, take away what is not a real loss, end at the real losses.
n = outcome.set_index("outcome").sessions
steps = [("All checkouts", n.sum()), ("Ordered", -n["Ordered"]), ("Looks automated", -n["Not real: looks automated"]),
         ("Record broken", -n["Bought, record broken"]), ("Unknown", -n["Unknown: from 26 January"])]
waterfall = pd.DataFrame(steps, columns=["step", "change"])
waterfall.insert(0, "sort_order", range(1, 6))
assert waterfall.change.sum() == n["Lost before payment"] + n["Lost at payment"]
save(waterfall, "8_checkout_waterfall")

step = read("P2b_account_step")
step["sort_order"] = step.account_step.str[0].astype(int)
step["account_step"] = step.account_step.str[2:].replace({"Neither": "Saw no account page", "Saw the sign-in page only": "Only saw sign-in page"})
step["reach_payment"], step["buy"] = step.reach_payment_pct / 100, step.purchase_pct / 100
save(step[["sort_order", "shopper", "account_step", "checkouts", "reach_payment", "buy"]].round(4), "2_account_step")

basket = read("P3c_loss_by_basket_value")
basket["sort_order"] = basket.estimated_basket.str[0].astype(int)
basket["estimated_basket"] = basket.estimated_basket.str[2:].str.capitalize()
basket["lost_before_payment"], basket["lost_at_payment"] = basket.lost_before_payment_pct / 100, basket.lost_at_payment_pct / 100
save(basket[["sort_order", "estimated_basket", "checkouts", "payment_sessions", "lost_before_payment", "lost_at_payment"]].round(4), "3_basket_value")

# Page 2: demand
names = {"apparel": "Apparel", "lifestyle": "Lifestyle", "campus_collection": "Campus Collection", "stationery": "Stationery"}
weekly = read("P5a_weekly_units_by_department").melt("week_start_date", list(names), "department", "units")
weekly["department"] = weekly.department.map(names)
weekly["period"] = pd.cut(pd.to_datetime(weekly.week_start_date), pd.to_datetime(["2020-11-01", "2020-11-22", "2020-12-20", "2021-01-31"]),
                          labels=["Normal weeks", "Peak weeks", "After the peak"])
save(weekly.sort_values(["week_start_date", "department"]), "4_weekly_units")

plan = read("P5b_uplift_and_units_to_buy")
save(plan[["department", "normal_week_units", "average_uplift", "busiest_week_uplift", "normal_weeks_of_stock_needed", "units_sold_in_peak"]], "5_buying_plan")

dates = read("P6b_last_useful_order_date")
dates["share_of_peak_left"] = dates.pct_of_peak_left / 100
advice = {"2020-10-26": "Best: full peak covered", "2020-11-09": "Last normal order date", "2020-11-16": "Fast sellers only"}
dates["advice"] = [advice.get(d, "Too late" if left == 0 else "Good") for d, left in zip(dates.order_placed, dates.share_of_peak_left)]
save(dates[["order_placed", "stock_arrives", "peak_units_still_to_sell", "share_of_peak_left", "advice"]].round(4), "6_order_dates")

# Page 3: stock
save(read("DASH_protect_list"), "7_protect_list")
