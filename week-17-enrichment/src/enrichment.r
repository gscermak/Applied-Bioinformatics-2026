# ============================================================
# Deinococcus radiodurans Functional Enrichment Analysis
# ============================================================
#
# Performs preranked Gene Set Enrichment Analysis (GSEA)
# using clusterProfiler and organism-specific GO annotations.
#
# Ranking statistic:
#   sign(log2FC) * -log10(PValue)
#
# Includes Biological Process GO associations and their
# ancestral GO terms.
#
# ============================================================

suppressPackageStartupMessages({
    library(clusterProfiler)
    library(GO.db)
})

# ============================================================
# PARAMETERS
# ============================================================

# Input GO annotations.
GAF_FILE <- "go/DEIRA-uniprot.gaf.gz"

# Input differential expression results.
DE_FILE <- "results/edger.csv"

# Output enrichment results.
OUTPUT_FILE <- "results/enrichment_gsea_signed.csv"

# Statistical significance threshold.
FDR <- 0.05

# Random seed for reproducibility.
SEED <- 42

# Minimum and maximum gene set sizes.
MIN_SIZE <- 5
MAX_SIZE <- 500

# ============================================================
# LOAD GO ASSOCIATIONS
# ============================================================

cat("# Loading GO associations:", GAF_FILE, "\n")

gaf <- read.delim(
    gzfile(GAF_FILE),
    header = FALSE,
    comment.char = "!",
    quote = "",
    fill = TRUE,
    colClasses = "character"
)

# Keep positive Biological Process annotations.

gaf <- gaf[
    !grepl("(^|\\|)NOT(\\||$)", gaf$V4) &
    gaf$V9 == "P",
]

# ============================================================
# MAP GENE IDENTIFIERS
# ============================================================

cat("# Mapping gene identifiers\n")

mapping <- lapply(seq_len(nrow(gaf)), function(i) {

    ids <- strsplit(
        gaf$V11[i],
        "|",
        fixed = TRUE
    )[[1]]

    ids <- grep(
        "^DR_[A-Z]?[0-9]+$",
        ids,
        value = TRUE
    )

    if (length(ids) == 0) return(NULL)

    data.frame(
        term = gaf$V5[i],
        gene = sub("^DR_", "DRO_", ids)
    )
})

direct <- unique(do.call(rbind, mapping))

stopifnot(nrow(direct) > 0)

cat("# Direct GO associations:", nrow(direct), "\n")

# ============================================================
# EXPAND GO HIERARCHY
# ============================================================

cat("# Expanding GO hierarchy\n")

ancestors <- as.list(GOBPANCESTOR)

expanded <- lapply(seq_len(nrow(direct)), function(i) {

    term <- direct$term[i]

    terms <- unique(c(term, ancestors[[term]]))

    terms <- terms[
        !is.na(terms) &
        grepl("^GO:", terms)
    ]

    data.frame(
        term = terms,
        gene = direct$gene[i]
    )
})

term2gene <- unique(do.call(rbind, expanded))

# Remove the Biological Process root term.

term2gene <- term2gene[
    term2gene$term != "GO:0008150",
]

# Retain recognized GO terms.

term2gene <- term2gene[
    term2gene$term %in% AnnotationDbi::keys(GO.db),
]

cat("# Expanded GO associations:", nrow(term2gene), "\n")

cat("# Unique GO terms:",
    length(unique(term2gene$term)), "\n")

# Retrieve GO term descriptions.

term2name <- AnnotationDbi::select(
    GO.db,
    keys = unique(term2gene$term),
    columns = "TERM",
    keytype = "GOID"
)

# ============================================================
# LOAD DIFFERENTIAL EXPRESSION RESULTS
# ============================================================

cat("# Loading edgeR results:", DE_FILE, "\n")

de <- read.csv(DE_FILE)

# Validate required columns.

required <- c("id", "log2FC", "PValue")

stopifnot(all(required %in% names(de)))

# Remove invalid ranking inputs.

de <- de[
    is.finite(de$log2FC) &
    is.finite(de$PValue) &
    de$PValue >= 0 &
    de$PValue <= 1,
]

stopifnot(!anyNA(de$id))
stopifnot(!anyDuplicated(de$id))
stopifnot(nrow(de) > 0)

# ============================================================
# RANK GENES
# ============================================================

cat("# Ranking genes by signed -log10(PValue)\n")

ranked <- sign(de$log2FC) *
    -log10(pmax(de$PValue, .Machine$double.xmin))

names(ranked) <- de$id

ranked <- sort(ranked, decreasing = TRUE)

matched <- sum(names(ranked) %in% term2gene$gene)

cat("# Ranked genes:", length(ranked), "\n")

cat("# GO-matched genes:", matched, "\n")

cat("# GO annotation coverage:",
    round(100 * matched / length(ranked), 2),
    "%\n")

cat("# Maximum rank score:", max(ranked), "\n")

cat("# Minimum rank score:", min(ranked), "\n")

cat("# Duplicate ranking values:",
    sum(duplicated(ranked)), "\n")

cat("# Percentage of duplicates:",
    round(mean(duplicated(ranked)) * 100, 2),
    "%\n")

# ============================================================
# RUN GSEA
# ============================================================

cat("# Running clusterProfiler GSEA\n")

set.seed(SEED)

gsea <- GSEA(
    geneList = ranked,
    TERM2GENE = term2gene,
    TERM2NAME = term2name,
    exponent = 1,
    minGSSize = MIN_SIZE,
    maxGSSize = MAX_SIZE,
    pvalueCutoff = 1,
    pAdjustMethod = "BH",
    seed = FALSE,
    by = "fgsea",
    verbose = FALSE
)

# ============================================================
# COLLECT RESULTS
# ============================================================

results <- as.data.frame(gsea)

if (nrow(results) > 0) {

    results <- results[order(
        results$p.adjust,
        results$pvalue,
        results$ID
    ), ]

    results$Direction <- ifelse(
        results$NES > 0,
        "up",
        "down"
    )
}

# ============================================================
# SAVE RESULTS
# ============================================================

dir.create(
    dirname(OUTPUT_FILE),
    recursive = TRUE,
    showWarnings = FALSE
)

cat("# Saving enrichment results:", OUTPUT_FILE, "\n")

write.csv(
    results,
    OUTPUT_FILE,
    row.names = FALSE
)

# ============================================================
# SUMMARIZE RESULTS
# ============================================================

cat("\n========================================\n")
cat(" GSEA SIGNED RANKING RESULTS\n")
cat("========================================\n")

cat("# GO terms returned:", nrow(results), "\n")

if (nrow(results) > 0) {

    significant <- results[
        !is.na(results$p.adjust) &
        results$p.adjust < FDR,
    ]

    cat("# Significant GO terms:",
        nrow(significant), "\n")

    cat("# Significant positive enrichment:",
        sum(significant$NES > 0), "\n")

    cat("# Significant negative enrichment:",
        sum(significant$NES < 0), "\n")

    columns <- c(
        "ID",
        "Description",
        "setSize",
        "NES",
        "pvalue",
        "p.adjust"
    )

    cat("\n# Top 10 positively enriched GO terms\n")

    print(
        head(results[results$NES > 0, columns], 10),
        row.names = FALSE
    )

    cat("\n# Top 10 negatively enriched GO terms\n")

    print(
        head(results[results$NES < 0, columns], 10),
        row.names = FALSE
    )
}

cat("\n# Results saved to:", OUTPUT_FILE, "\n")

cat("# Functional enrichment analysis complete\n")