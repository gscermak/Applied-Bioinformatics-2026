#!/usr/bin/env Rscript

# ------------------------------------------------------------
# Annotate Deinococcus radiodurans RNA-Seq Gene Counts
#
# Reads the original featureCounts output and adds gene names
# from RefSeq old locus tags and product descriptions from
# the original GFF3 genome annotation.
#
# Removes unnecessary genomic coordinate columns.
# Preserves all gene identifiers, sample counts and row order.
#
# Produces an annotated master gene count matrix for downstream
# differential expression and functional analysis.
#
# Requires: Base R only
# ------------------------------------------------------------

# Original featureCounts output
COUNTS_FILE <- "counts/featureCounts.txt"

# Original genome annotation file
GFF_FILE <- "gff/R1_13939O.gff3"

# Supplementary RefSeq annotation
REFSEQ_FILE <- "annotation/radiodurans_refseq.gff3"

# Annotated gene count matrix
OUTPUT_FILE <- "results/annotated_gene_counts.csv"

# Expected number of experimental samples
EXPECTED_SAMPLES <- 6

# ------------------------------------------------------------
# 1. Read the original featureCounts output
# ------------------------------------------------------------

cat("# Loading gene counts from:", COUNTS_FILE, "\n")

counts <- read.delim(
  COUNTS_FILE,
  comment.char = "#",
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# Standard featureCounts annotation columns
metadata_columns <- c(
  "Geneid",
  "Chr",
  "Start",
  "End",
  "Strand",
  "Length"
)

# Validate featureCounts file structure
if (!all(metadata_columns %in% names(counts))) {
  stop("Invalid featureCounts file structure.")
}

if (nrow(counts) == 0) {
  stop("The featureCounts file contains no genes.")
}

# ------------------------------------------------------------
# 2. Extract gene identifiers and sample counts
# ------------------------------------------------------------

cat("# Extracting gene identifiers and sample counts\n")

# Remove unnecessary genomic coordinate columns
counts <- counts[
  ,
  !names(counts) %in% c(
    "Chr",
    "Start",
    "End",
    "Strand",
    "Length"
  ),
  drop = FALSE
]

# Rename gene identifier column
names(counts)[names(counts) == "Geneid"] <- "gene_id"

# Identify sample columns
sample_columns <- setdiff(names(counts), "gene_id")

# Remove directory paths and BAM file extensions
sample_names <- basename(sample_columns)
sample_names <- sub("\\.bam$", "", sample_names)

names(counts)[match(sample_columns, names(counts))] <-
  sample_names

sample_columns <- sample_names

# Validate gene identifiers
if (anyNA(counts$gene_id) || any(counts$gene_id == "")) {
  stop("Missing gene identifiers detected.")
}

if (anyDuplicated(counts$gene_id)) {
  stop("Duplicate gene identifiers detected.")
}

# Validate sample names
if (anyDuplicated(names(counts))) {
  stop("Duplicate column names detected.")
}

# Validate number of samples
if (length(sample_columns) != EXPECTED_SAMPLES) {
  stop(
    "Expected ", EXPECTED_SAMPLES,
    " samples but found ", length(sample_columns)
  )
}

# Validate numerical count values
for (sample in sample_columns) {

  x <- counts[[sample]]

  if (!is.numeric(x) ||
      anyNA(x) ||
      any(!is.finite(x)) ||
      any(x < 0) ||
      any(x != floor(x))) {

    stop("Invalid count values in sample: ", sample)
  }
}

# Preserve original gene identifiers and numerical counts
original_counts <- counts

cat("# Genes loaded:", nrow(counts), "\n")
cat("# Samples loaded:", length(sample_columns), "\n")
cat("# Sample names:", paste(sample_columns, collapse = ", "), "\n")

# ------------------------------------------------------------
# 3. Read the original GFF3 genome annotation
# ------------------------------------------------------------

cat("# Loading original genome annotation from:", GFF_FILE, "\n")

gff <- read.delim(
  GFF_FILE,
  header = FALSE,
  comment.char = "#",
  sep = "\t",
  quote = "",
  stringsAsFactors = FALSE
)

names(gff) <- c(
  "seqid",
  "source",
  "type",
  "start",
  "end",
  "score",
  "strand",
  "phase",
  "attributes"
)

cat("# Annotation records loaded:", nrow(gff), "\n")

# ------------------------------------------------------------
# 4. Extract GFF3 attributes
# ------------------------------------------------------------

cat("# Extracting locus tags, gene names and products\n")

get_attribute <- function(x, key) {

  pattern <- paste0("(^|;)", key, "=([^;]*)")

  values <- regmatches(
    x,
    regexec(pattern, x)
  )

  vapply(values, function(v) {

    if (length(v) >= 3 && nzchar(v[3])) {
      URLdecode(v[3])
    } else {
      NA_character_
    }

  }, character(1))
}

gff$locus_tag <- get_attribute(
  gff$attributes, "locus_tag"
)

gff$gene_name <- get_attribute(
  gff$attributes, "gene"
)

gff$product <- get_attribute(
  gff$attributes, "product"
)

# Retain annotation records containing locus tags
gff <- gff[!is.na(gff$locus_tag), ]

if (nrow(gff) == 0) {
  stop("No locus tags found in the genome annotation.")
}

# ------------------------------------------------------------
# 5. Build one annotation record per locus tag
# ------------------------------------------------------------

cat("# Building original gene annotation lookup\n")

# Prefer gene records, followed by CDS records.
# Other feature types may contain useful annotations
# for non-protein-coding genes.

priority <- ifelse(
  gff$type == "gene", 1,
  ifelse(gff$type == "CDS", 2, 3)
)

gff <- gff[order(priority), ]

# Return the first available annotation value
first_available <- function(x) {

  x <- x[!is.na(x) & nzchar(x)]

  if (length(x) == 0) {
    NA_character_
  } else {
    x[1]
  }
}

# Group annotation records by locus tag
groups <- split(gff, gff$locus_tag)

# Create original annotation lookup table
annotations <- data.frame(

  locus_tag = names(groups),

  gene_name = vapply(
    groups,
    function(x) first_available(x$gene_name),
    character(1)
  ),

  product = vapply(
    groups,
    function(x) first_available(x$product),
    character(1)
  ),

  row.names = NULL,
  stringsAsFactors = FALSE
)

cat("# Unique annotated loci:", nrow(annotations), "\n")

# ------------------------------------------------------------
# 6. Associate original annotations with gene counts
# ------------------------------------------------------------

cat("# Matching original annotations using locus tags\n")

index <- match(
  counts$gene_id,
  annotations$locus_tag
)

if (all(is.na(index))) {
  stop("No gene identifiers matched the genome annotation.")
}

# Add original gene names and product descriptions
counts$gene_name <- annotations$gene_name[index]
counts$product   <- annotations$product[index]

# ------------------------------------------------------------
# 7. Read supplementary RefSeq annotation
# ------------------------------------------------------------

cat("# Loading RefSeq annotation from:", REFSEQ_FILE, "\n")

refseq <- read.delim(
  REFSEQ_FILE,
  header = FALSE,
  comment.char = "#",
  sep = "\t",
  quote = "",
  stringsAsFactors = FALSE
)

if (ncol(refseq) != 9) {
  stop("Invalid RefSeq GFF3 structure.")
}

names(refseq) <- c(
  "seqid",
  "source",
  "type",
  "start",
  "end",
  "score",
  "strand",
  "phase",
  "attributes"
)

cat("# RefSeq annotation records loaded:", nrow(refseq), "\n")

# Retain gene features rather than repeated CDS annotations
refseq <- refseq[
  refseq$type == "gene",
  ,
  drop = FALSE
]

# Extract original locus tags, RefSeq locus tags and names
refseq$old_id <- get_attribute(
  refseq$attributes, "old_locus_tag"
)

refseq$new_id <- get_attribute(
  refseq$attributes, "locus_tag"
)

refseq$gene_name <- get_attribute(
  refseq$attributes, "gene"
)

# Retain records with original locus tags
refseq <- refseq[
  !is.na(refseq$old_id),
  ,
  drop = FALSE
]

if (nrow(refseq) == 0) {
  stop("No old locus tags found in RefSeq annotation.")
}

# Expand comma-separated old locus tags, if present
old_ids <- strsplit(
  refseq$old_id,
  ",",
  fixed = TRUE
)

refseq <- refseq[
  rep(seq_len(nrow(refseq)), lengths(old_ids)),
  ,
  drop = FALSE
]

refseq$old_id <- trimws(
  unlist(old_ids, use.names = FALSE)
)

# ------------------------------------------------------------
# 8. Build RefSeq gene name lookup
# ------------------------------------------------------------

cat("# Building RefSeq gene name lookup\n")

# Group records by original locus tag
ref_groups <- split(
  refseq,
  refseq$old_id
)

# Obtain a gene name only when the mapping is unambiguous
ref_names <- vapply(

  ref_groups,

  function(x) {

    ids <- unique(x$new_id)

    symbols <- unique(
      x$gene_name[!is.na(x$gene_name)]
    )

    locations <- unique(
      x[, c("seqid", "start", "end", "strand")]
    )

    if (length(ids) != 1L ||
        anyNA(ids) ||
        length(symbols) != 1L ||
        nrow(locations) != 1L) {

      return(NA_character_)
    }

    symbols[1]
  },

  character(1)
)

# Identify ambiguous mappings
ambiguous <- vapply(

  ref_groups,

  function(x) {

    length(unique(x$new_id)) != 1L ||

    anyNA(x$new_id) ||

    length(
      unique(x$gene_name[!is.na(x$gene_name)])
    ) > 1L ||

    nrow(
      unique(x[, c("seqid", "start", "end", "strand")])
    ) != 1L
  },

  logical(1)
)

# ------------------------------------------------------------
# 9. Associate RefSeq gene names with original locus tags
# ------------------------------------------------------------

cat("# Matching RefSeq gene names using old locus tags\n")

ref_index <- match(
  counts$gene_id,
  names(ref_names)
)

ref_symbol <- unname(
  ref_names[ref_index]
)

ref_matched <- sum(!is.na(ref_index))

if (ref_matched == 0L) {
  stop("No RefSeq locus tags matched the count matrix.")
}

ambiguous_count <- sum(
  counts$gene_id %in% names(ambiguous)[ambiguous]
)

# Supplement missing gene names only.
# Preserve original gene identifiers and products.

fill <- is.na(counts$gene_name) &
        !is.na(ref_symbol)

counts$gene_name[fill] <- ref_symbol[fill]

cat("# RefSeq locus tags matched:", ref_matched, "\n")
cat("# Ambiguous RefSeq mappings skipped:", ambiguous_count, "\n")
cat("# Gene names added from RefSeq:", sum(fill), "\n")

# Organize the final count matrix
counts <- counts[
  ,
  c(
    "gene_id",
    "gene_name",
    "product",
    sample_columns
  ),
  drop = FALSE
]

# ------------------------------------------------------------
# 10. Validate the annotated count matrix
# ------------------------------------------------------------

cat("# Validating the annotated count matrix\n")

# Verify that no genes were added or removed
stopifnot(
  nrow(counts) == nrow(original_counts)
)

# Verify gene identifiers and original row order
stopifnot(
  identical(
    counts$gene_id,
    original_counts$gene_id
  )
)

# Verify that all original numerical counts remain unchanged
stopifnot(
  identical(
    counts[, sample_columns, drop = FALSE],
    original_counts[, sample_columns, drop = FALSE]
  )
)

# Verify the expected number of output columns
stopifnot(
  ncol(counts) == EXPECTED_SAMPLES + 3
)

cat("# Validation successful\n")
cat("# All original genes and counts preserved\n")

# ------------------------------------------------------------
# 11. Save the annotated count matrix
# ------------------------------------------------------------

dir.create(
  dirname(OUTPUT_FILE),
  showWarnings = FALSE,
  recursive = TRUE
)

cat("# Saving annotated gene counts to:", OUTPUT_FILE, "\n")

write.csv(
  counts,
  OUTPUT_FILE,
  row.names = FALSE,
  na = "NA"
)

# ------------------------------------------------------------
# 12. Report annotation statistics
# ------------------------------------------------------------

total_genes <- nrow(counts)
matched     <- sum(!is.na(index))
named       <- sum(!is.na(counts$gene_name))
products    <- sum(!is.na(counts$product))

cat("\n")
cat("========================================\n")
cat(" Radiodurans Gene Annotation Summary\n")
cat("========================================\n\n")

cat("Total genes:           ", total_genes, "\n")
cat("Total samples:         ", length(sample_columns), "\n")
cat("Total columns:         ", ncol(counts), "\n")

cat("\nAnnotation Coverage\n")
cat("----------------------------------------\n")

cat("Matched locus tags:    ", matched, "\n")
cat("Unmatched locus tags:  ", total_genes - matched, "\n")
cat("RefSeq loci matched:   ", ref_matched, "\n")
cat("Ambiguous RefSeq loci: ", ambiguous_count, "\n")
cat("Names added by RefSeq: ", sum(fill), "\n")
cat("Genes with names:      ", named, "\n")
cat("Genes without names:   ", total_genes - named, "\n")
cat("Genes with products:   ", products, "\n")
cat("Genes without products:", total_genes - products, "\n")

cat(
  "Locus tag coverage:    ",
  round(100 * matched / total_genes, 2),
  "%\n"
)

cat(
  "Gene name coverage:    ",
  round(100 * named / total_genes, 2),
  "%\n"
)

cat(
  "Product coverage:      ",
  round(100 * products / total_genes, 2),
  "%\n"
)

cat("\nData Integrity\n")
cat("----------------------------------------\n")

cat("Gene identifiers preserved: PASSED\n")
cat("Gene row order preserved:   PASSED\n")
cat("Original counts preserved:  PASSED\n")
cat("Count matrix validation:    PASSED\n")

cat("\nOutput saved to:", OUTPUT_FILE, "\n\n")