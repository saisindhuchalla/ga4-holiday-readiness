#!/usr/bin/env python3
"""Draw docs/images/readme_main_chart.png from the saved results (no BigQuery needed).

Run from the repo root: python docs/make_readme_chart.py
"""
import pathlib
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "notebooks"))
from helpers import AXIS, BLUE, GRID, INK, INK_2, MUTED  # noqa: E402

plt.rcParams["font.family"] = ["Arial", "Helvetica", "DejaVu Sans"]
fig, (left, right) = plt.subplots(1, 2, figsize=(12, 4.6), gridspec_kw={"width_ratios": [1, 1.6]})

# Left: first-time shoppers reaching payment, by account step
steps = pd.read_csv(ROOT / "analysis/results/P2b_account_step.csv")
steps = steps[steps.shopper == "First-time"].sort_values("account_step")
names = ["Saw no\naccount page", "Only saw\nsign-in page", "Created\nan account"]
bars = left.bar(names, steps.reach_payment_pct, width=0.55, color=[MUTED, MUTED, BLUE])
for bar, value in zip(bars, steps.reach_payment_pct):
    left.text(bar.get_x() + bar.get_width() / 2, value + 2, f"{value:.0f}%", ha="center", color=INK, fontsize=12)
left.set_ylim(0, 100)
left.set_yticks([])
left.set_title("First-time shoppers who create an\naccount give up most", loc="left", color=INK, fontsize=13, weight="bold")
left.set_xlabel("% of first-time checkouts that reached payment", color=INK_2, fontsize=10, labelpad=10)

# Right: units per week, the four peak weeks highlighted
weeks = pd.read_csv(ROOT / "dashboard/data/4_weekly_units.csv", parse_dates=["week_start_date"])
weeks = weeks.groupby("week_start_date").units.sum()
peak = (weeks.index >= "2020-11-23") & (weeks.index <= "2020-12-14")
x = range(len(weeks))
right.bar(x, weeks, width=0.7, color=[BLUE if p else MUTED for p in peak])
top = list(weeks.index).index(pd.Timestamp("2020-12-07"))
right.text(top, weeks.max() + 70, f"{weeks.max():,}", ha="center", color=INK, fontsize=12)
last = list(weeks.index).index(pd.Timestamp("2020-11-09"))
right.annotate("Last normal order date:\n9 November", (last, weeks.iloc[last] + 30), (last, 2650), ha="center",
               color=INK, fontsize=11, arrowprops={"arrowstyle": "-", "color": INK_2, "linewidth": 1})
right.set_xticks(list(x), [d.strftime("%-d %b") for d in weeks.index], fontsize=9)
right.set_ylim(0, 3900)
right.set_yticks([0, 1000, 2000, 3000], ["0", "1,000", "2,000", "3,000"])
right.grid(axis="y", color=GRID, linewidth=0.8)
right.set_axisbelow(True)
right.set_title("Once the holiday rise shows (blue),\nit is too late to order", loc="left", color=INK, fontsize=13, weight="bold")
right.set_xlabel("Units sold per week, by week start (2020 to 2021)", color=INK_2, fontsize=10, labelpad=10)

for ax in (left, right):
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color(AXIS)
    ax.tick_params(length=0, colors=INK_2)
fig.tight_layout(w_pad=4)
fig.savefig(ROOT / "docs/images/readme_main_chart.png", dpi=150, facecolor="white")
