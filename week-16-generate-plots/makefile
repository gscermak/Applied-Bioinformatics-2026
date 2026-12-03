# ============================================================
# MRSA RNA-Seq Differential Expression and Visualization
# ============================================================
#
# Purpose:
#   1. Download experimental design and gene count matrix.
#   2. Perform edgeR differential expression analysis.
#   3. Perform DESeq2 differential expression analysis.
#   4. Evaluate agreement between the two methods.
#   5. Generate five PCA plots.
#   6. Generate a heatmap using the selected DE method.
#
# All generated results are stored in results/.
# All plots are generated directly in PNG format.
#
# ------------------------------------------------------------
# Environment Prerequisites
# ------------------------------------------------------------
#
# The Applied Bioinformatics course uses two Pixi workspaces
# activated through previously configured shell aliases:
#
#   bioinfo   General bioinformatics analysis
#   stats     R and statistical analysis
#
# Activate the appropriate environment before running make.
# For statistical analysis, invoke stats.
#
# Required R packages include:
#   DESeq2, edgeR, ggplot2, optparse, dplyr, tibble,
#   ComplexHeatmap
#
# All commands inherit the active shell environment.
# Environment activation is the responsibility of the user.
#
# ============================================================

.DEFAULT_GOAL := help

SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DELETE_ON_ERROR:

MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

# ------------------------------------------------------------
# Parameters
# ------------------------------------------------------------

# Programs inherited from the active environment.
RSCRIPT := Rscript
CURL := curl -fsSL

# Directories.
SRC := src
DATA := data
RESULTS := results

# Data download location.
BASE_URL := https://data.biostarhandbook.com/data

# Experimental input files.
DESIGN := $(DATA)/design.csv
COUNTS := $(DATA)/counts_matrix.csv

# Existing R scripts.
EDGER_SCRIPT := $(SRC)/edger.r
DESEQ_SCRIPT := $(SRC)/deseq2.r
EVAL_SCRIPT := $(SRC)/evaluate_de.r
PCA_SCRIPT := $(SRC)/pca.r
HEATMAP_SCRIPT := $(SRC)/heatmap.r

# Differential expression output files.
EDGER := $(RESULTS)/edger.csv
DESEQ := $(RESULTS)/deseq2.csv

# Evaluation report.
SUMMARY := $(RESULTS)/de_evaluation.csv

# False discovery rate threshold for visualization.
FDR := 0.05

# PCA output files.
PCA_BASELINE := $(RESULTS)/pca_baseline.png
PCA_EDGER_DE := $(RESULTS)/pca_edger_de.png
PCA_DESEQ_DE := $(RESULTS)/pca_deseq2_de.png
PCA_EDGER_NONDE := $(RESULTS)/pca_edger_nonde.png
PCA_DESEQ_NONDE := $(RESULTS)/pca_deseq2_nonde.png

# Complete collection of PCA plots.
PCA_PLOTS := $(PCA_BASELINE) \
             $(PCA_EDGER_DE) \
             $(PCA_DESEQ_DE) \
             $(PCA_EDGER_NONDE) \
             $(PCA_DESEQ_NONDE)

# Analyst-selected DE method for subsequent analysis.
# Valid choices: edger or deseq2.
SELECTED_METHOD := edger

# Analyst-selected count matrix.
SELECTED_COUNTS := $(RESULTS)/$(SELECTED_METHOD).csv

# Heatmap output file.
HEATMAP := $(RESULTS)/heatmap_$(SELECTED_METHOD)_de.png

# ------------------------------------------------------------
# Help
# ------------------------------------------------------------

.PHONY: help

help:
	@echo ""
	@echo "MRSA Differential Expression and Visualization"
	@echo "=============================================="
	@echo ""
	@echo "Pixi Environment Prerequisites"
	@echo "----------------------------------------------"
	@echo "bioinfo         General bioinformatics analysis"
	@echo "stats           R and statistical analysis"
	@echo ""
	@echo "Activate the appropriate environment before"
	@echo "running make. For statistical analysis, invoke stats."
	@echo ""
	@echo "Available Targets"
	@echo "----------------------------------------------"
	@echo "make download   Download experimental data"
	@echo "make edger      Perform edgeR analysis"
	@echo "make deseq2     Perform DESeq2 analysis"
	@echo "make evaluate   Evaluate both DE methods"
	@echo "make results    Display evaluation report"
	@echo "make pca        Generate five PCA plots (PNG)"
	@echo "make heatmap    Generate selected DE heatmap (PNG)"
	@echo "make all        Run the complete workflow"
	@echo "make clean      Remove generated results"
	@echo ""
	@echo "All generated results are stored in results/"
	@echo "Selected DE method: $(SELECTED_METHOD)"
	@echo ""

# ------------------------------------------------------------
# Create Directories
# ------------------------------------------------------------

.PHONY: directories

directories:
	@mkdir -p $(DATA) $(RESULTS)

# ------------------------------------------------------------
# Download Experimental Data
# ------------------------------------------------------------

.PHONY: download

download: $(DESIGN) $(COUNTS)
	@echo ""
	@echo "# Experimental input files:"
	@ls -lh $(DESIGN) $(COUNTS)

$(DESIGN): | directories
	@echo "# Downloading experimental design: $@"
	$(CURL) $(BASE_URL)/design.mrsa.2026.csv -o $@
	test -s $@

$(COUNTS): | directories
	@echo "# Downloading gene count matrix: $@"
	$(CURL) $(BASE_URL)/gene_counts.mrsa.2026.csv -o $@
	test -s $@

# ------------------------------------------------------------
# edgeR Differential Expression Analysis
# ------------------------------------------------------------

.PHONY: edger

edger: $(EDGER)

$(EDGER): $(COUNTS) $(DESIGN) $(EDGER_SCRIPT) | directories
	@echo ""
	@echo "# Running edgeR differential expression analysis"
	$(RSCRIPT) $(EDGER_SCRIPT) \
		-c $(COUNTS) \
		-d $(DESIGN) \
		-o $@
	test -s $@

# ------------------------------------------------------------
# DESeq2 Differential Expression Analysis
# ------------------------------------------------------------

.PHONY: deseq2

deseq2: $(DESEQ)

$(DESEQ): $(COUNTS) $(DESIGN) $(DESEQ_SCRIPT) | directories
	@echo ""
	@echo "# Running DESeq2 differential expression analysis"
	$(RSCRIPT) $(DESEQ_SCRIPT) \
		-c $(COUNTS) \
		-d $(DESIGN) \
		-o $@
	test -s $@

# ------------------------------------------------------------
# Evaluate Differential Expression Methods
# ------------------------------------------------------------
#
# Evaluation metrics:
#   1. Significant gene counts
#   2. Jaccard index
#   3. Pearson correlation
#
# Evaluation thresholds defined in evaluate_de.r:
#   FDR threshold:         0.05
#   Minimum Jaccard:       0.80
#   Minimum Pearson:       0.90
#
# Evaluation provides decision support.
# Final method selection is made by the analyst.
#
# ------------------------------------------------------------

.PHONY: evaluate

evaluate: $(SUMMARY)

$(SUMMARY): $(COUNTS) $(DESIGN) $(EDGER) $(DESEQ) $(EVAL_SCRIPT) | directories
	@echo ""
	@echo "# Evaluating differential expression methods"
	$(RSCRIPT) $(EVAL_SCRIPT)
	test -s $@

# ------------------------------------------------------------
# Display Saved Evaluation Results
# ------------------------------------------------------------

.PHONY: results

results: $(SUMMARY)
	@echo ""
	@echo "Saved Differential Expression Evaluation Results"
	@echo "================================================"
	@cat $(SUMMARY)
	@echo ""

# ------------------------------------------------------------
# Principal Component Analysis
# ------------------------------------------------------------
#
# Generate five PCA plots:
#
#   1. Original gene count matrix.
#   2. edgeR differentially expressed genes.
#   3. DESeq2 differentially expressed genes.
#   4. edgeR genes not passing the FDR cutoff.
#   5. DESeq2 genes not passing the FDR cutoff.
#
# Use the instructor's pca.r without modification.
# Generate PNG files directly using the output extension.
#
# ------------------------------------------------------------

.PHONY: pca

pca: $(PCA_PLOTS)
	@echo ""
	@echo "PCA Analysis Complete"
	@echo "=========================================="
	@ls -lh $(PCA_PLOTS)
	@echo ""

# Baseline PCA using the original count matrix.

$(PCA_BASELINE): $(COUNTS) $(DESIGN) $(PCA_SCRIPT) | directories
	@echo ""
	@echo "# Generating baseline PCA plot"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DESIGN) \
		-c $(COUNTS) \
		-o $@
	test -s $@

# PCA using edgeR differentially expressed genes.

$(PCA_EDGER_DE): $(EDGER) $(DESIGN) $(PCA_SCRIPT) | directories
	@echo ""
	@echo "# Generating edgeR DE PCA plot"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DESIGN) \
		-c $(EDGER) \
		-f $(FDR) \
		-o $@
	test -s $@

# PCA using DESeq2 differentially expressed genes.

$(PCA_DESEQ_DE): $(DESEQ) $(DESIGN) $(PCA_SCRIPT) | directories
	@echo ""
	@echo "# Generating DESeq2 DE PCA plot"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DESIGN) \
		-c $(DESEQ) \
		-f $(FDR) \
		-o $@
	test -s $@

# PCA using edgeR genes not passing the FDR cutoff.

$(PCA_EDGER_NONDE): $(EDGER) $(DESIGN) $(PCA_SCRIPT) | directories
	@echo ""
	@echo "# Generating edgeR non-DE PCA plot"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DESIGN) \
		-c $(EDGER) \
		-f $(FDR) \
		--invert \
		-o $@
	test -s $@

# PCA using DESeq2 genes not passing the FDR cutoff.

$(PCA_DESEQ_NONDE): $(DESEQ) $(DESIGN) $(PCA_SCRIPT) | directories
	@echo ""
	@echo "# Generating DESeq2 non-DE PCA plot"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DESIGN) \
		-c $(DESEQ) \
		-f $(FDR) \
		--invert \
		-o $@
	test -s $@

# ------------------------------------------------------------
# Heatmap Analysis
# ------------------------------------------------------------
#
# Generate a heatmap using the analyst-selected DE results.
#
# edgeR was selected based on:
#   1. Differential expression evaluation.
#   2. PCA comparison of significant genes.
#   3. PCA comparison of non-significant genes.
#
# Use the instructor's heatmap.r without modification.
# Generate the PNG file directly.
# Retain the instructor's default plotting parameters.
#
# ------------------------------------------------------------

.PHONY: heatmap

heatmap: $(HEATMAP)
	@echo ""
	@echo "Heatmap Analysis Complete"
	@echo "=========================================="
	@ls -lh $(HEATMAP)
	@echo ""

$(HEATMAP): $(SELECTED_COUNTS) $(DESIGN) $(HEATMAP_SCRIPT) | directories
	@echo ""
	@echo "# Generating differentially expressed gene heatmap"
	@echo "# Selected count matrix: $(SELECTED_COUNTS)"
	$(RSCRIPT) $(HEATMAP_SCRIPT) \
		-d $(DESIGN) \
		-c $(SELECTED_COUNTS) \
		-f $(FDR) \
		-o $@
	test -s $@

# ------------------------------------------------------------
# Complete Workflow
# ------------------------------------------------------------

.PHONY: all

all: download edger deseq2 evaluate results pca heatmap
	@echo ""
	@echo "=========================================="
	@echo "MRSA RNA-Seq analysis complete."
	@echo "=========================================="
	@echo ""
	@echo "edgeR count matrix:   $(EDGER)"
	@echo "DESeq2 count matrix:  $(DESEQ)"
	@echo "Evaluation report:    $(SUMMARY)"
	@echo "Selected method:      $(SELECTED_METHOD)"
	@echo "Selected matrix:      $(SELECTED_COUNTS)"
	@echo "PCA plots:            $(RESULTS)/"
	@echo "Heatmap:              $(HEATMAP)"
	@echo ""
	@echo "# Generated results:"
	@ls -lh $(RESULTS)/
	@echo ""

# ------------------------------------------------------------
# Clean Generated Results
# ------------------------------------------------------------
#
# Remove generated analysis results and plots.
# Remove legacy DE files from the project root.
# Remove legacy PDF plots.
#
# Preserve:
#   Original experimental input data.
#   Existing R scripts.
#   Manually annotated figures.
#   Markdown reports and documentation.
#
# ------------------------------------------------------------

.PHONY: clean

clean:
	rm -f $(EDGER)
	rm -f $(DESEQ)
	rm -f $(SUMMARY)
	rm -f $(PCA_PLOTS)
	rm -f $(RESULTS)/heatmap_edger_de.png
	rm -f $(RESULTS)/heatmap_deseq2_de.png
	rm -f $(RESULTS)/pca_baseline.pdf
	rm -f $(RESULTS)/pca_edger_de.pdf
	rm -f $(RESULTS)/pca_edger_nonde.pdf
	rm -f $(RESULTS)/pca_deseq2_de.pdf
	rm -f $(RESULTS)/pca_deseq2_nonde.pdf
	rm -f $(RESULTS)/heatmap_edger_de.pdf
	rm -f $(RESULTS)/heatmap_deseq2_de.pdf
	rm -f edger.csv deseq2.csv
	@echo ""
	@echo "# Generated analysis results removed"
	@echo "# Legacy DE files and PDF plots removed"
	@echo "# Input data and R scripts preserved"
	@echo "# Manually annotated figures preserved"
	@echo ""