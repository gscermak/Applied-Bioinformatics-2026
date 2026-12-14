# ============================================================
# Evaluate RNA-Seq Differential Expression Results
# ============================================================
#
# Purpose:
# Compare edgeR and DESeq2 differential expression results
# and recommend a count matrix for subsequent visualization.
#
# Evaluation metrics:
#   1. Significant gene count
#   2. Jaccard index
#   3. Pearson correlation of log2 fold changes
#
# Unlike simulated data, experimental data do not provide
# a known ground truth. These metrics measure agreement
# rather than classification accuracy.
#
# ============================================================

# ------------------------------------------------------------
# Parameters
# ------------------------------------------------------------

# Experimental gene count matrix.
COUNT_FILE <- "data/counts_matrix.csv"

# Experimental design file.
DESIGN_FILE <- "data/design.csv"

# Differential expression results.
EDGER_FILE <- "results/edger.csv"
DESEQ_FILE <- "results/deseq2.csv"

# Evaluation output file.
OUTPUT_FILE <- "results/de_evaluation.csv"

# False discovery rate threshold.
FDR_THRESHOLD <- 0.05

# Minimum Jaccard index for strong agreement.
JACCARD_THRESHOLD <- 0.80

# Minimum Pearson correlation for strong agreement.
PEARSON_THRESHOLD <- 0.90

# Preferred method when significant gene counts are equal.
DEFAULT_METHOD <- "DESeq2"

# ------------------------------------------------------------
# Read Original Gene Count Matrix
# ------------------------------------------------------------

cat("# Loading gene counts from:", COUNT_FILE, "\n")

counts <- read.csv(COUNT_FILE)

stopifnot("id" %in% names(counts))
stopifnot(!anyNA(counts$id))
stopifnot(!anyDuplicated(counts$id))

TOTAL_GENES <- nrow(counts)

# ------------------------------------------------------------
# Evaluation Function
# ------------------------------------------------------------

evaluate <- function(filename, method) {

  cat("# Loading", method, "results from:", filename, "\n")

  df <- read.csv(filename)

  # Verify required columns.
  required <- c("id", "FDR")

  if (!all(required %in% names(df))) {
    stop("Missing required columns in: ", filename)
  }

  stopifnot(!anyNA(df$id))
  stopifnot(!anyDuplicated(df$id))
  stopifnot(is.numeric(df$FDR))

  # Identify the log2 fold change column.
  possible_columns <- c(
    "logFC",
    "log2FoldChange",
    "log2FC"
  )

  fold_column <- intersect(possible_columns, names(df))

  if (length(fold_column) == 0) {
    stop("Log2 fold change column not found in: ", filename)
  }

  fold_column <- fold_column[1]

  stopifnot(is.numeric(df[[fold_column]]))

  cat("# Using fold change column:", fold_column, "\n")

  # Match results to the original gene count matrix.
  index <- match(counts$id, df$id)

  # Missing genes and missing FDR values are not discoveries.
  significant <- !is.na(df$FDR[index]) &
                 df$FDR[index] < FDR_THRESHOLD

  # Identify significant genes.
  significant_genes <- counts$id[significant]

  # Retrieve log2 fold changes in original gene order.
  fold_changes <- df[[fold_column]][index]

  # Return evaluation results.
  list(
    method = method,
    filename = filename,
    significant = significant_genes,
    count = length(significant_genes),
    fold_changes = fold_changes
  )
}

# ------------------------------------------------------------
# Evaluate Both Methods
# ------------------------------------------------------------

edger <- evaluate(EDGER_FILE, "edgeR")
deseq <- evaluate(DESEQ_FILE, "DESeq2")

# ------------------------------------------------------------
# Compare Significant Gene Sets
# ------------------------------------------------------------

cat("# Comparing significant gene sets\n")

common_genes <- intersect(
  edger$significant,
  deseq$significant
)

union_genes <- union(
  edger$significant,
  deseq$significant
)

edger_unique <- setdiff(
  edger$significant,
  deseq$significant
)

deseq_unique <- setdiff(
  deseq$significant,
  edger$significant
)

# ------------------------------------------------------------
# Calculate Jaccard Index
# ------------------------------------------------------------
#
# Jaccard = Intersection / Union
#
#   1.0 = Complete agreement
#   0.0 = No agreement
#
# Undefined when neither method identifies significant genes.
#
# ------------------------------------------------------------

cat("# Calculating Jaccard index\n")

JACCARD <- if (length(union_genes) == 0) {
  NA_real_
} else {
  length(common_genes) / length(union_genes)
}

# ------------------------------------------------------------
# Calculate Pearson Correlation
# ------------------------------------------------------------
#
# Compare log2 fold changes for genes with finite fold
# change estimates in both methods.
#
#    1.0 = Perfect positive correlation
#    0.0 = No linear correlation
#   -1.0 = Perfect negative correlation
#
# ------------------------------------------------------------

cat("# Calculating Pearson correlation\n")

valid <- is.finite(edger$fold_changes) &
         is.finite(deseq$fold_changes)

N_CORRELATED <- sum(valid)

PEARSON <- NA_real_

if (N_CORRELATED >= 2) {

  x <- edger$fold_changes[valid]
  y <- deseq$fold_changes[valid]

  if (sd(x) > 0 && sd(y) > 0) {

    PEARSON <- cor(
      x,
      y,
      method = "pearson"
    )
  }
}

# ------------------------------------------------------------
# Recommend Differential Expression Method
# ------------------------------------------------------------

cat("# Evaluating method selection criteria\n")

RECOMMENDED_METHOD <- "Undetermined"
RECOMMENDED_FILE <- NA_character_
REASON <- ""

# Determine whether the methods exhibit strong agreement.

strong_agreement <-
  !is.na(JACCARD) &&
  !is.na(PEARSON) &&
  JACCARD >= JACCARD_THRESHOLD &&
  PEARSON >= PEARSON_THRESHOLD

# Apply selection criteria.

if (length(union_genes) == 0) {

  REASON <- "Neither method identified significant genes."

} else if (!strong_agreement) {

  REASON <- paste(
    "Agreement thresholds not satisfied.",
    "Further investigation recommended."
  )

} else if (edger$count > deseq$count) {

  RECOMMENDED_METHOD <- "edgeR"
  RECOMMENDED_FILE <- EDGER_FILE

  REASON <- paste(
    "Strong agreement between methods.",
    "edgeR identified more significant genes."
  )

} else if (deseq$count > edger$count) {

  RECOMMENDED_METHOD <- "DESeq2"
  RECOMMENDED_FILE <- DESEQ_FILE

  REASON <- paste(
    "Strong agreement between methods.",
    "DESeq2 identified more significant genes."
  )

} else {

  RECOMMENDED_METHOD <- DEFAULT_METHOD

  RECOMMENDED_FILE <- if (DEFAULT_METHOD == "edgeR") {
    EDGER_FILE
  } else {
    DESEQ_FILE
  }

  REASON <- paste(
    "Strong agreement and equal significant gene counts.",
    "Selected the default method."
  )
}

# ------------------------------------------------------------
# Prepare Evaluation Results
# ------------------------------------------------------------

results <- data.frame(
  Total_Genes = TOTAL_GENES,
  FDR_Threshold = FDR_THRESHOLD,
  edgeR_Significant = edger$count,
  DESeq2_Significant = deseq$count,
  Common_Genes = length(common_genes),
  edgeR_Unique = length(edger_unique),
  DESeq2_Unique = length(deseq_unique),
  Jaccard = round(JACCARD, 3),
  Pearson = round(PEARSON, 3),
  Correlated_Genes = N_CORRELATED,
  Jaccard_Threshold = JACCARD_THRESHOLD,
  Pearson_Threshold = PEARSON_THRESHOLD,
  Recommended_Method = RECOMMENDED_METHOD,
  Recommended_File = RECOMMENDED_FILE,
  Reason = REASON
)

# ------------------------------------------------------------
# Display Results
# ------------------------------------------------------------

cat("\n========================================\n")
cat(" Differential Expression Evaluation\n")
cat("========================================\n\n")

cat("Total genes:          ", TOTAL_GENES, "\n")
cat("FDR threshold:        ", FDR_THRESHOLD, "\n")

cat("\nSignificant Genes\n")
cat("----------------------------------------\n")

cat(sprintf(
  "%-25s %8d\n",
  "edgeR:",
  edger$count
))

cat(sprintf(
  "%-25s %8d\n",
  "DESeq2:",
  deseq$count
))

cat(sprintf(
  "%-25s %8d\n",
  "Common to both:",
  length(common_genes)
))

cat(sprintf(
  "%-25s %8d\n",
  "Unique to edgeR:",
  length(edger_unique)
))

cat(sprintf(
  "%-25s %8d\n",
  "Unique to DESeq2:",
  length(deseq_unique)
))

cat("\nAgreement Metrics\n")
cat("----------------------------------------\n")

cat(sprintf(
  "%-25s %8.3f\n",
  "Jaccard index:",
  JACCARD
))

cat(sprintf(
  "%-25s %8.3f\n",
  "Pearson correlation:",
  PEARSON
))

cat(sprintf(
  "%-25s %8d\n",
  "Genes correlated:",
  N_CORRELATED
))

cat("\nSelection Criteria\n")
cat("----------------------------------------\n")

cat("Minimum Jaccard:      ", JACCARD_THRESHOLD, "\n")
cat("Minimum Pearson:      ", PEARSON_THRESHOLD, "\n")
cat("Strong agreement:     ", strong_agreement, "\n")

cat("\nRecommendation\n")
cat("----------------------------------------\n")

cat("Recommended method:   ", RECOMMENDED_METHOD, "\n")
cat("Recommended matrix:   ", RECOMMENDED_FILE, "\n")
cat("Reason:", REASON, "\n")

cat("\nInterpretation\n")
cat("----------------------------------------\n")

cat("Jaccard measures agreement between significant gene sets.\n")
cat("Pearson measures agreement between log2 fold changes.\n")
cat("Higher values indicate stronger agreement.\n")
cat("Agreement does not establish statistical accuracy.\n")

# ------------------------------------------------------------
# Suggested PCA Command
# ------------------------------------------------------------

if (!is.na(RECOMMENDED_FILE)) {

  cat("\nSuggested PCA Command\n")
  cat("----------------------------------------\n")

  cat(
    "Rscript src/pca.r",
    "-d", DESIGN_FILE,
    "-c", RECOMMENDED_FILE,
    "-f", FDR_THRESHOLD,
    "-o", paste0(
      "results/pca_",
      tolower(RECOMMENDED_METHOD),
      "_de.png"
    ),
    "\n"
  )
}

# ------------------------------------------------------------
# Save Results
# ------------------------------------------------------------

dir.create(
  dirname(OUTPUT_FILE),
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  results,
  OUTPUT_FILE,
  row.names = FALSE
)

cat("\n========================================\n")
cat("# Results saved to:", OUTPUT_FILE, "\n")