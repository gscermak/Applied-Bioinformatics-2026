#!/usr/bin/env python3

"""
Generate a bar chart showing the fold enrichment of predicted
RDRM motif occurrences within DdrO ChIP-Seq binding regions.

Read the existing FIMO genome evaluation results and plot
fold enrichment for each biological replicate relative to
the expectation under uniform genomic distribution.
"""

from pathlib import Path

import pandas as pd
import matplotlib.pyplot as plt


# ============================================================
# PARAMETERS
# ============================================================

# Input FIMO evaluation results
INPUT = "results/fimo_genome_evaluation.tsv"

# Output figure
OUTPUT = "results/motif_enrichment.png"

# Figure dimensions
FIG_WIDTH = 10
FIG_HEIGHT = 6

# Output resolution
DPI = 300

# Bar appearance
BAR_COLOR = "#306998"
BAR_WIDTH = 0.55

# Expected fold enrichment under uniform distribution
BASELINE = 1.0


# ============================================================
# LOAD RESULTS
# ============================================================

print(f"# Loading FIMO evaluation results from: {INPUT}")

data = pd.read_csv(INPUT, sep="\t")

required = ["Replicate", "Fold_enrichment"]

if not all(column in data.columns for column in required):
    raise ValueError("Required columns missing from input file")

data = data.sort_values("Replicate")

data["Fold_enrichment"] = pd.to_numeric(
    data["Fold_enrichment"],
    errors="raise"
)

if data.empty or data["Fold_enrichment"].isna().any():
    raise ValueError("Missing fold enrichment results")

if (data["Fold_enrichment"] < 0).any():
    raise ValueError("Invalid negative fold enrichment")

labels = [
    f"DdrO replicate {rep}"
    for rep in data["Replicate"]
]

values = data["Fold_enrichment"].to_numpy()

print(f"# Biological replicates: {len(data)}")

for label, value in zip(labels, values):
    print(f"# {label}: {value:.2f}-fold enrichment")


# ============================================================
# GENERATE BAR CHART
# ============================================================

print("# Generating motif enrichment bar chart")

fig, ax = plt.subplots(
    figsize=(FIG_WIDTH, FIG_HEIGHT)
)

bars = ax.bar(
    labels,
    values,
    width=BAR_WIDTH,
    color=BAR_COLOR,
    edgecolor="black",
    linewidth=0.8
)

# Expected enrichment under uniform genomic distribution
ax.axhline(
    y=BASELINE,
    color="gray",
    linestyle="--",
    linewidth=1.5,
    label="Expected under uniform distribution (1×)"
)

# Display enrichment values above bars
for bar, value in zip(bars, values):

    ax.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + 0.12,
        f"{value:.2f}×",
        ha="center",
        va="bottom",
        fontsize=14,
        fontweight="bold"
    )

# Axis labels
ax.set_ylabel("Fold enrichment", fontsize=12)
ax.set_xlabel("Biological replicate", fontsize=12)

# Axis limits
ax.set_ylim(
    0,
    max(values.max(), BASELINE) * 1.25
)

# Figure title
ax.set_title(
    "RDRM Motif Enrichment Within DdrO Binding Regions\n"
    r"$\it{Deinococcus\ radiodurans}$",
    fontsize=16,
    fontweight="bold",
    pad=20
)

# Grid and appearance
ax.set_axisbelow(True)

ax.grid(
    axis="y",
    linestyle=":",
    alpha=0.4
)

ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

ax.legend(
    loc="upper right",
    frameon=False,
    fontsize=10
)

fig.tight_layout()


# ============================================================
# SAVE FIGURE
# ============================================================

Path(OUTPUT).parent.mkdir(
    parents=True,
    exist_ok=True
)

print(f"# Saving motif enrichment figure to: {OUTPUT}")

fig.savefig(
    OUTPUT,
    dpi=DPI,
    bbox_inches="tight",
    facecolor="white"
)

plt.close(fig)

print("# Motif enrichment figure completed successfully")