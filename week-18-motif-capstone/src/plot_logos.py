#!/usr/bin/env python3

"""
Generate comparative sequence logos for three DdrO ChIP-Seq
replicates and the reconstructed published RDRM motif.

Read nucleotide probability matrices directly from MEME output,
align motifs by probability-matrix similarity, calculate information
content, and generate a comparative PNG figure.
"""

from pathlib import Path
import re

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import logomaker


# ============================================================
# PARAMETERS
# ============================================================

# Input MEME files
MOTIF_FILES = {
    "DdrO replicate 1":
        "results/memechip_rep1_top100/meme_out/meme.txt",
    "DdrO replicate 2":
        "results/memechip_rep2_top100/meme_out/meme.txt",
    "DdrO replicate 3":
        "results/memechip_rep3_top100/meme_out/meme.txt",
    "Published RDRM":
        "results/meme_published_rdrm/meme.txt",
}

# Reference motif for alignment
REFERENCE = "Published RDRM"

# Output figure
OUTPUT = "results/motif_logos.png"

# Minimum number of overlapping positions during alignment
MIN_OVERLAP = 14

# Figure dimensions
FIG_WIDTH = 12
FIG_HEIGHT = 9

# Output resolution
DPI = 300

# Nucleotide colors
COLORS = {
    "A": "#008000",
    "C": "#0000FF",
    "G": "#FFA500",
    "T": "#FF0000",
}

# DNA alphabet
BASES = ["A", "C", "G", "T"]


# ============================================================
# READ FIRST MEME MOTIF
# ============================================================

def read_motif(filename):

    print(f"# Reading motif from: {filename}")

    lines = Path(filename).read_text().splitlines()

    motif = None

    for i, line in enumerate(lines):

        if line.startswith("MOTIF "):

            motif = line.split()[1]

        if line.strip().startswith("letter-probability matrix:"):

            width = int(
                re.search(r"\bw\s*=\s*(\d+)", line).group(1)
            )

            sites = int(
                re.search(r"\bnsites\s*=\s*(\d+)", line).group(1)
            )

            evalue = float(
                re.search(r"\bE\s*=\s*(\S+)", line).group(1)
            )

            matrix = []

            for row in lines[i + 1:i + 1 + width]:
                matrix.append([float(x) for x in row.split()])

            matrix = np.asarray(matrix)

            if matrix.shape != (width, 4):
                raise ValueError(f"Invalid matrix in {filename}")

            if np.any(matrix < 0) or np.any(matrix.sum(axis=1) <= 0):
                raise ValueError(f"Invalid probabilities in {filename}")

            # Normalize probabilities to correct rounding differences
            matrix /= matrix.sum(axis=1, keepdims=True)

            print(f"# Motif: {motif}")
            print(f"# Width: {width}")
            print(f"# Sites: {sites}")
            print(f"# E-value: {evalue:.2e}")

            return {
                "motif": motif,
                "width": width,
                "sites": sites,
                "evalue": evalue,
                "matrix": matrix,
            }

    raise ValueError(f"No probability matrix found in {filename}")


# ============================================================
# ALIGN MOTIFS
# ============================================================

def align_motif(query, reference):

    best_score = -np.inf
    best_offset = 0

    nq = len(query)
    nr = len(reference)

    for offset in range(-nq + MIN_OVERLAP,
                        nr - MIN_OVERLAP + 1):

        start = max(0, offset)
        end = min(nr, offset + nq)

        overlap = end - start

        if overlap < MIN_OVERLAP:
            continue

        q = query[start - offset:end - offset]
        r = reference[start:end]

        # Calculate centered probability-matrix similarity
        score = np.sum((q - 0.25) * (r - 0.25))

        if score > best_score:
            best_score = score
            best_offset = offset

    return best_offset, best_score


# ============================================================
# CALCULATE INFORMATION CONTENT
# ============================================================

def information_matrix(probabilities):

    # Shannon entropy
    with np.errstate(divide="ignore", invalid="ignore"):

        log_probabilities = np.zeros_like(probabilities)

        np.log2(
            probabilities,
            out=log_probabilities,
            where=probabilities > 0
        )

        entropy = -np.sum(
            probabilities * log_probabilities,
            axis=1
        )

    # Maximum information for the four-letter DNA alphabet
    information = np.maximum(0, 2.0 - entropy)

    heights = probabilities * information[:, None]

    return pd.DataFrame(heights, columns=BASES)


# ============================================================
# LOAD ALL MOTIFS
# ============================================================

print("# Loading MEME probability matrices")

motifs = {
    name: read_motif(filename)
    for name, filename in MOTIF_FILES.items()
}

reference = motifs[REFERENCE]["matrix"]


# ============================================================
# ALIGN ALL MOTIFS TO PUBLISHED RDRM
# ============================================================

print("# Aligning motifs to published RDRM")

for name, data in motifs.items():

    if name == REFERENCE:
        offset = 0
    else:
        offset, score = align_motif(
            data["matrix"],
            reference
        )

        print(f"# {name}: similarity score = {score:.4f}")

    data["offset"] = offset

    print(f"# {name}: offset = {offset}")


# ============================================================
# DETERMINE COMMON PLOT COORDINATES
# ============================================================

left = min(
    data["offset"]
    for data in motifs.values()
)

right = max(
    data["offset"] + data["width"]
    for data in motifs.values()
)


# ============================================================
# GENERATE COMPARATIVE SEQUENCE LOGOS
# ============================================================

print("# Generating comparative sequence logos")

fig, axes = plt.subplots(
    nrows=len(motifs),
    ncols=1,
    figsize=(FIG_WIDTH, FIG_HEIGHT),
    sharex=True,
    sharey=True
)

for ax, (name, data) in zip(axes, motifs.items()):

    matrix = information_matrix(data["matrix"])

    matrix.index = np.arange(
        data["offset"],
        data["offset"] + data["width"]
    )

    logomaker.Logo(
        matrix,
        ax=ax,
        color_scheme=COLORS
    )

    title = (
        f"{name} | "
        f"Width: {data['width']} bp | "
        f"Sites: {data['sites']} | "
        f"E-value: {data['evalue']:.2e}"
    )

    ax.set_title(
        title,
        loc="left",
        fontsize=11,
        fontweight="bold"
    )

    ax.set_ylabel("Bits")
    ax.set_ylim(0, 2.0)
    ax.set_xlim(left - 0.5, right - 0.5)
    ax.set_yticks([0, 1, 2])

    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

# Reference-relative nucleotide positions
positions = np.arange(left, right)

axes[-1].set_xticks(positions)
axes[-1].set_xticklabels(positions + 1)

axes[-1].set_xlabel(
    "Position relative to published RDRM motif"
)

fig.suptitle(
    "Comparative DdrO Binding Motifs\n"
    r"$\it{Deinococcus\ radiodurans}$",
    fontsize=16,
    fontweight="bold"
)

fig.tight_layout(rect=[0, 0, 1, 0.93])


# ============================================================
# SAVE FIGURE
# ============================================================

Path(OUTPUT).parent.mkdir(parents=True, exist_ok=True)

print(f"# Saving comparative sequence logos to: {OUTPUT}")

fig.savefig(
    OUTPUT,
    dpi=DPI,
    bbox_inches="tight",
    facecolor="white"
)

plt.close(fig)

print("# Comparative sequence logos completed successfully")