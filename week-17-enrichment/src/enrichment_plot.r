# Directional GSEA enrichment dot plot.
#
# Visualizes positive and negative functional enrichment
# using clusterProfiler GSEA results.
#
# Red: positive enrichment.
# Blue: negative enrichment.
# Open circles: exploratory results.
# Filled circles: statistically significant results.
# Circle size: number of genes in the gene set.

suppressPackageStartupMessages(library(ggplot2))

# Parameters.

# Input enrichment results.
INPUT_FILE <- "results/enrichment_gsea_signed.csv"

# Output figures.
OUTPUT_PDF <- "results/enrichment_gsea.pdf"
OUTPUT_PNG <- "results/enrichment_gsea.png"

# Number of GO terms displayed per direction.
TOP_N <- 10

# Statistical significance threshold.
FDR <- 0.05

# Figure dimensions in inches.
WIDTH <- 11
HEIGHT <- 8.5

# PNG resolution.
DPI <- 300

# Directional colors.
POSITIVE_COLOR <- "#D73027"
NEGATIVE_COLOR <- "#4575B4"

# Load enrichment results.

cat("# Loading GSEA results:", INPUT_FILE, "\n")

gsea <- read.csv(INPUT_FILE)

# Validate required columns.

required <- c(
    "ID", "Description", "NES",
    "setSize", "pvalue", "p.adjust"
)

stopifnot(all(required %in% names(gsea)))

# Remove invalid results.

gsea <- gsea[
    is.finite(gsea$NES) &
    is.finite(gsea$pvalue) &
    is.finite(gsea$p.adjust) &
    is.finite(gsea$setSize),
]

stopifnot(nrow(gsea) > 0)

# Count statistically significant GO terms.

n_significant <- sum(gsea$p.adjust < FDR)

cat("# GO terms available:", nrow(gsea), "\n")
cat("# Significant GO terms:", n_significant, "\n")

# Select leading terms in each direction.
# Rank by adjusted p-value, then raw p-value.

cat("# Selecting leading GO terms\n")

gsea <- gsea[order(
    gsea$p.adjust,
    gsea$pvalue,
    gsea$ID
), ]

positive <- head(gsea[gsea$NES > 0, ], TOP_N)
negative <- head(gsea[gsea$NES < 0, ], TOP_N)

plot_data <- rbind(positive, negative)

stopifnot(nrow(plot_data) > 0)

# Arrange biological processes by NES.

plot_data <- plot_data[order(plot_data$NES), ]

plot_data$Label <- factor(
    paste0(
        plot_data$Description,
        " (", plot_data$ID, ")"
    ),
    levels = unique(paste0(
        plot_data$Description,
        " (", plot_data$ID, ")"
    ))
)

# Determine enrichment direction.

plot_data$Direction <- ifelse(
    plot_data$NES > 0,
    "Positive",
    "Negative"
)

# Determine statistical significance.

plot_data$Significance <- ifelse(
    plot_data$p.adjust < FDR,
    "Significant",
    "Exploratory"
)

# Create subtitle.

subtitle <- paste0(
    "Signed p-value ranking | ",
    nrow(gsea), " GO terms evaluated | ",
    n_significant, " terms with FDR < ", FDR
)

# Create directional enrichment dot plot.

cat("# Generating directional enrichment dot plot\n")

p <- ggplot(
    plot_data,
    aes(x = NES, y = Label)
) +

    geom_vline(
        xintercept = 0,
        linetype = "dashed",
        color = "grey50"
    ) +

    geom_point(
        aes(
            size = setSize,
            color = Direction,
            shape = Significance
        ),
        stroke = 1.3,
        alpha = 0.9
    ) +

    scale_color_manual(
        values = c(
            "Positive" = POSITIVE_COLOR,
            "Negative" = NEGATIVE_COLOR
        ),
        breaks = c("Positive", "Negative"),
        name = "Enrichment direction"
    ) +

    scale_size_continuous(
        range = c(3, 9),
        name = "Gene set size"
    ) +

    scale_shape_manual(
        values = c(
            "Significant" = 16,
            "Exploratory" = 1
        ),
        breaks = c("Significant", "Exploratory"),
        drop = FALSE,
        name = "Statistical status"
    ) +

    labs(
        title = expression(
            italic("Deinococcus radiodurans") ~
            "- Functional Enrichment"
        ),
        subtitle = subtitle,
        x = "Normalized Enrichment Score (NES)",
        y = NULL,
        caption = paste(
            "Red: positive enrichment.",
            "Blue: negative enrichment.",
            "\nOpen circles: FDR >= 0.05.",
            "Filled circles: FDR < 0.05."
        )
    ) +

    guides(
        color = guide_legend(order = 1),
        shape = guide_legend(order = 2),
        size = guide_legend(order = 3)
    ) +

    theme_bw(base_size = 11) +

    theme(
        plot.title = element_text(
            size = 17,
            face = "bold"
        ),
        plot.subtitle = element_text(size = 10),
        axis.text.y = element_text(size = 9),
        panel.grid.major.y = element_blank(),
        panel.grid.minor = element_blank(),
        legend.position = "right",
        plot.caption = element_text(
            hjust = 0,
            size = 9
        )
    )

# Save PDF.

cat("# Saving PDF:", OUTPUT_PDF, "\n")

ggsave(
    OUTPUT_PDF,
    plot = p,
    width = WIDTH,
    height = HEIGHT
)

# Save PNG.

cat("# Saving PNG:", OUTPUT_PNG, "\n")

ggsave(
    OUTPUT_PNG,
    plot = p,
    width = WIDTH,
    height = HEIGHT,
    dpi = DPI,
    bg = "white"
)

cat("# Positive GO terms plotted:", nrow(positive), "\n")
cat("# Negative GO terms plotted:", nrow(negative), "\n")
cat("# Visualization complete\n")