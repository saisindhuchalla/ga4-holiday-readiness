"""Shared helpers for the Stage 4 notebooks: BigQuery access, chart style and figure saving.

Authentication is the same Google login that dbt and analysis/run_questions.py use
(gcloud auth application-default login). The project comes from the GCP_PROJECT
environment variable, or from the dbt profile in ~/.dbt/profiles.yml.
"""
import os
import pathlib

import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIG_DIR = ROOT / "docs" / "images"
RESULTS_DIR = ROOT / "analysis" / "results"
MAX_BYTES_BILLED = 10 * 1024**3   # BigQuery refuses any query that would scan more than 10 GB

# Chart colors: the first slots of a validated categorical palette (colorblind-safe in this order),
# a one-hue blue ramp for magnitude, and neutral inks.
BLUE, ORANGE, AQUA, YELLOW, MAGENTA, GREEN = "#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#008a17"
SERIES = [BLUE, ORANGE, AQUA, YELLOW, MAGENTA, GREEN]
BLUE_RAMP = ["#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac", "#0e3d7e"]
INK, INK_2, GRID, AXIS, MUTED = "#191919", "#666666", "#e7e7e7", "#c2c2c2", "#d6d6d6"


def find_project():
    """Project ID from GCP_PROJECT, else from the dbt profile used by this repo."""
    if os.environ.get("GCP_PROJECT"):
        return os.environ["GCP_PROJECT"]
    try:
        import yaml
        profile = yaml.safe_load((pathlib.Path.home() / ".dbt" / "profiles.yml").read_text())["ga4_dbt"]
        return profile["outputs"][profile["target"]]["project"]
    except Exception:
        return None


def query_df(sql):
    """Run a BigQuery query and return a pandas DataFrame with plain numpy number types."""
    from google.cloud import bigquery

    client = bigquery.Client(project=find_project())
    config = bigquery.QueryJobConfig(maximum_bytes_billed=MAX_BYTES_BILLED)
    df = client.query(sql, job_config=config).result().to_dataframe(create_bqstorage_client=False)
    for col in df.columns:   # BigQuery numbers can arrive as pandas nullable types
        series = df[col]
        if pd.api.types.is_extension_array_dtype(series) and pd.api.types.is_numeric_dtype(series):
            if pd.api.types.is_integer_dtype(series) and not series.isna().any():
                df[col] = series.astype("int64")
            else:
                df[col] = series.astype("float64")
    return df


def set_style():
    """One consistent look for every figure: white surface, quiet grid, thin marks."""
    import matplotlib.pyplot as plt

    plt.rcParams.update({
        "figure.facecolor": "white", "axes.facecolor": "white", "savefig.facecolor": "white",
        "figure.dpi": 110, "font.size": 10,
        "text.color": INK, "axes.labelcolor": INK_2, "xtick.color": INK_2, "ytick.color": INK_2,
        "axes.edgecolor": AXIS, "axes.spines.top": False, "axes.spines.right": False,
        "axes.grid": True, "axes.grid.axis": "y", "grid.color": GRID, "grid.linewidth": 0.8,
        "axes.axisbelow": True, "axes.titlesize": 11, "axes.titleweight": "bold",
        "axes.titlelocation": "left", "legend.frameon": False,
        "lines.linewidth": 2,
    })


def save_fig(fig, name):
    """Save a figure to docs/images/<name>.png (used later by the README)."""
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    path = FIG_DIR / f"{name}.png"
    fig.savefig(path, dpi=150, bbox_inches="tight")
    return path
