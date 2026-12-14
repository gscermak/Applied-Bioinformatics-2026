# ============================================================
# Deinococcus radiodurans RNA-Seq Analysis
# ============================================================
#
# Purpose:
#
#   1. Download reference genome and annotations.
#   2. Download experimental sequencing data.
#   3. Align reads using HISAT2.
#   4. Generate gene counts using featureCounts.
#   5. Supplement gene names using RefSeq.
#   6. Generate an annotated master gene count matrix.
#   7. Perform edgeR differential expression analysis.
#   8. Perform DESeq2 differential expression analysis.
#   9. Evaluate agreement between DE methods.
#  10. Generate five PCA plots.
#  11. Generate a heatmap using the selected DE method.
#  12. Perform signed p-value GSEA using edgeR results.
#  13. Generate a directional enrichment dot plot.
#
# Environment prerequisites:
#
#   bioinfo    Bioinformatics command-line tools
#   stats      R and statistical analysis
#
# Required R packages:
#
#   DESeq2
#   edgeR
#   ggplot2
#   optparse
#   dplyr
#   tibble
#   ComplexHeatmap
#   clusterProfiler
#   GO.db
#
# ============================================================

.DEFAULT_GOAL := help

SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DELETE_ON_ERROR:

MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules


# ============================================================
# PARAMETERS
# ============================================================

# Programs.
RSCRIPT := Rscript

# Directories.
SRC := src
DATA := data
RESULTS := results

# Original GenBank accessions.
ACCESSIONS := CP068791.1 CP068792.1 CP068793.1 CP068794.1

# Supplementary RefSeq accessions.
REFSEQ_ACCESSIONS := NZ_CP068791.1,NZ_CP068792.1,NZ_CP068793.1,NZ_CP068794.1

# Reference genome name.
NAME := R1_13939O

# Reference genome FASTA.
FASTA := fasta/$(NAME).fa

# FASTA index.
FAI := $(FASTA).fai

# Original GenBank annotation.
GB := gff/$(NAME).gb

# Original GFF3 annotation.
GFF := gff/$(NAME).gff3

# Compressed and indexed GFF3.
GFF_GZ := $(GFF).gz
GFF_TBI := $(GFF_GZ).tbi

# SAF annotation for featureCounts.
SAF := gff/$(NAME).saf

# Supplementary RefSeq annotation.
REFSEQ_GB := annotation/radiodurans_refseq.gb
REFSEQ_GFF := annotation/radiodurans_refseq.gff3

# Default sample for single-sample processing.
SRR ?= SRR14698443
SAMPLE ?= 17370_8H-rep1

# Number of sequencing spots per sample.
N ?= 1000000

# Threads per alignment.
THREADS ?= 4

# Number of samples processed concurrently.
JOBS ?= 2

# featureCounts strandedness.
#
# 0 = unstranded
# 1 = stranded
# 2 = reversely stranded
STRAND ?= 1

# Default sample FASTQ files.
R1 := fastq/$(SRR)_1.fastq
R2 := fastq/$(SRR)_2.fastq

# Default sample BAM and BigWig.
BAM := bam/$(SAMPLE).bam
BW := bw/$(SAMPLE).bw

# HISAT2 index.
HISAT2_INDEX := hisat2/$(NAME)

INDEX_FILES := $(foreach i,1 2 3 4 5 6 7 8,$(HISAT2_INDEX).$(i).ht2)

# Individual sample counts.
SAMPLE_COUNTS := counts/$(SAMPLE).counts.txt

# Combined original featureCounts output.
RAW_MATRIX := counts/featureCounts.txt

# Annotated master gene count matrix.
MATRIX := $(RESULTS)/annotated_gene_counts.csv

# Original experimental design.
DESIGN := design.csv

# Expected number of experimental samples.
EXPECTED_SAMPLES := 6

# Obtain sample names from the original design.
SAMPLES := $(shell awk -F, 'NR > 1 && NF > 1 {gsub(/\r/,"",$$2); print $$2}' $(DESIGN) 2>/dev/null)

# Obtain an SRA accession for a named sample.
run_for = $(shell awk -F, -v sample="$(1)" 'NR > 1 && $$2 == sample {print $$1}' $(DESIGN) 2>/dev/null)

# All experimental BAM files.
BATCH_BAMS := $(addprefix bam/,$(addsuffix .bam,$(SAMPLES)))

# All experimental BigWig files.
BATCH_BW := $(addprefix bw/,$(addsuffix .bw,$(SAMPLES)))

# All individual sample count files.
BATCH_COUNTS := $(addprefix counts/,$(addsuffix .counts.txt,$(SAMPLES)))


# ------------------------------------------------------------
# Statistical analysis parameters
# ------------------------------------------------------------

# Treatment and reference sample prefixes.
TREATMENT_PREFIX := 17370_8H
CONTROL_PREFIX := 17357_8H

# Compatible statistical input files.
DE_DESIGN := $(DATA)/design.csv
DE_COUNTS := $(DATA)/counts_matrix.csv

# Existing R scripts.
ANNOTATE_SCRIPT := $(SRC)/annotate_counts.r
EDGER_SCRIPT := $(SRC)/edger.r
DESEQ_SCRIPT := $(SRC)/deseq2.r
EVAL_SCRIPT := $(SRC)/evaluate_de.r
PCA_SCRIPT := $(SRC)/pca.r
HEATMAP_SCRIPT := $(SRC)/heatmap.r
ENRICHMENT_SCRIPT := $(SRC)/enrichment.r
ENRICHMENT_PLOT_SCRIPT := $(SRC)/enrichment_plot.r

# Differential expression results.
EDGER := $(RESULTS)/edger.csv
DESEQ := $(RESULTS)/deseq2.csv

# Differential expression evaluation.
SUMMARY := $(RESULTS)/de_evaluation.csv

# False discovery rate threshold.
#
# Must agree with FDR_THRESHOLD in evaluate_de.r.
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

# Analyst-selected differential expression method.
#
# Valid choices:
#   edger
#   deseq2
#
# This is an initial selection, not an automatic decision.
SELECTED_METHOD ?= edger

# Selected differential expression matrix.
SELECTED_COUNTS := $(RESULTS)/$(SELECTED_METHOD).csv

# Heatmap output.
HEATMAP := $(RESULTS)/heatmap_$(SELECTED_METHOD)_de.png


# ------------------------------------------------------------
# Functional enrichment parameters
# ------------------------------------------------------------

# Organism-specific GO annotations.
GO_GAF := go/DEIRA-uniprot.gaf.gz

# GO annotation download URL.
GO_GAF_URL := https://current.geneontology.org/annotations/gaf/DEIRA-uniprot.gaf.gz

# Primary enrichment method:
# clusterProfiler GSEA using signed p-value ranking.
#
# GSEA uses edgeR regardless of the selected heatmap method.
#
# These paths must match the existing R scripts.

ENRICHMENT := $(RESULTS)/enrichment_gsea_signed.csv

# Enrichment visualization outputs.
ENRICHMENT_PDF := $(RESULTS)/enrichment_gsea.pdf
ENRICHMENT_PNG := $(RESULTS)/enrichment_gsea.png

ENRICHMENT_PLOTS := $(ENRICHMENT_PDF) $(ENRICHMENT_PNG)


# ============================================================
# R HELPERS
# ============================================================

# ------------------------------------------------------------
# Prepare statistical inputs compatible with the MRSA scripts.
#
# The original annotated master count matrix is not modified.
#
# Gene identifiers:
#   gene_id   -> id
#   gene_name -> name
#
# Sample names are converted to valid R column names.
# The original sample names are retained in the design.
#
# Control is explicitly placed first in the design so that:
#
#   log2 fold change = log2(treatment / control)
#
# Missing gene names are retained as NA.
# ------------------------------------------------------------

define PREPARE_DE_R

args <- commandArgs(trailingOnly = TRUE)

input_file <- args[1]
design_file <- args[2]
counts_file <- args[3]
control_prefix <- args[4]
treatment_prefix <- args[5]

cat("# Loading annotated gene counts:", input_file, "\n")

x <- read.csv(
  input_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

required <- c("gene_id", "gene_name", "product")

stopifnot(all(required %in% names(x)))
stopifnot(!anyNA(x$$gene_id))
stopifnot(!anyDuplicated(x$$gene_id))

samples <- setdiff(names(x), required)

stopifnot(length(samples) == 6)

group <- ifelse(
  startsWith(samples, paste0(control_prefix, "-")),
  "Control",
  ifelse(
    startsWith(samples, paste0(treatment_prefix, "-")),
    "Treatment",
    NA_character_
  )
)

stopifnot(!anyNA(group))
stopifnot(sum(group == "Control") == 3)
stopifnot(sum(group == "Treatment") == 3)

safe_names <- make.names(samples)

stopifnot(!anyDuplicated(safe_names))

design <- data.frame(
  sample = safe_names,
  group = group,
  sample_alias = samples,
  stringsAsFactors = FALSE
)

design <- design[
  order(match(design$$group, c("Control", "Treatment"))),
]

mat <- x[, samples, drop = FALSE]

stopifnot(all(vapply(mat, is.numeric, logical(1))))
stopifnot(!anyNA(mat))
stopifnot(all(as.matrix(mat) >= 0))
stopifnot(all(as.matrix(mat) == floor(as.matrix(mat))))

names(mat) <- safe_names

counts <- data.frame(
  id = x$$gene_id,
  name = x$$gene_name,
  mat[, design$$sample, drop = FALSE],
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# The existing DE scripts write unquoted CSV files.
# Validate identifiers and names before passing them downstream.

stopifnot(!any(grepl("[,\"\r\n]", counts$$id)))
stopifnot(!any(grepl("[,\"\r\n]", counts$$name), na.rm = TRUE))

write.csv(
  design,
  design_file,
  row.names = FALSE,
  na = "NA"
)

write.csv(
  counts,
  counts_file,
  row.names = FALSE,
  na = "NA"
)

cat("# Genes:", nrow(counts), "\n")
cat("# Samples:", nrow(design), "\n")
cat("# Reference group: Control\n")
cat("# Comparison group: Treatment\n")
cat("# Statistical inputs prepared successfully\n")

print(design)

endef

export PREPARE_DE_R


# ------------------------------------------------------------
# Add original product descriptions to DE results.
#
# The original scripts write CSV files without quoting.
# Product descriptions may contain commas, so they are
# attached afterward using properly quoted CSV output.
# ------------------------------------------------------------

define ADD_PRODUCTS_R

args <- commandArgs(trailingOnly = TRUE)

input_file <- args[1]
master_file <- args[2]
output_file <- args[3]

x <- read.csv(
  input_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

master <- read.csv(
  master_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

stopifnot("id" %in% names(x))
stopifnot(!anyDuplicated(x$$id))

index <- match(x$$id, master$$gene_id)

stopifnot(!anyNA(index))

x$$product <- master$$product[index]

x <- x[, c(
  "id",
  "name",
  "product",
  setdiff(names(x), c("id", "name", "product"))
)]

write.csv(
  x,
  output_file,
  row.names = FALSE,
  na = "NA"
)

cat("# Saved annotated DE results:", output_file, "\n")

endef

export ADD_PRODUCTS_R


# ------------------------------------------------------------
# Prepare raw-count input for FDR-filtered PCA.
#
# The DE result supplies gene selection and FDR values.
# The original count matrix supplies raw counts.
#
# Only genes fitted by the corresponding DE method are used.
#
# This prevents double normalization by DESeq2 VST.
# ------------------------------------------------------------

define PREPARE_PCA_R

args <- commandArgs(trailingOnly = TRUE)

raw_file <- args[1]
de_file <- args[2]
output_file <- args[3]

raw <- read.csv(
  raw_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

de <- read.csv(
  de_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

stopifnot(all(c("id", "FDR") %in% names(de)))
stopifnot(!anyDuplicated(de$$id))

index <- match(de$$id, raw$$id)

stopifnot(!anyNA(index))

out <- raw[index, , drop = FALSE]

out$$FDR <- de$$FDR

write.csv(
  out,
  output_file,
  row.names = FALSE,
  na = "NA"
)

cat("# PCA input prepared using original raw counts\n")
cat("# Genes fitted by DE method:", nrow(out), "\n")

endef

export PREPARE_PCA_R


# ============================================================
# HELP
# ============================================================

help:
	@echo
	@echo "Deinococcus radiodurans RNA-Seq Analysis"
	@echo "========================================"
	@echo
	@echo "Environment prerequisites:"
	@echo "  bioinfo       Bioinformatics tools"
	@echo "  stats         R statistical analysis"
	@echo
	@echo "Main workflows:"
	@echo "  make single     Process one sample"
	@echo "  make batch      Process all six samples"
	@echo "  make analysis   Run complete statistical analysis"
	@echo "  make all        Run entire RNA-Seq workflow"
	@echo
	@echo "Reference and sequencing targets:"
	@echo "  make genome    Prepare reference genome"
	@echo "  make gff       Prepare original annotation"
	@echo "  make refseq    Prepare supplementary annotation"
	@echo "  make saf       Generate SAF annotation"
	@echo "  make index     Build HISAT2 index"
	@echo "  make fastq     Download one sample"
	@echo "  make align     Align one sample"
	@echo "  make counts    Count one sample"
	@echo "  make matrix    Generate combined gene counts"
	@echo "  make annotate  Generate annotated master matrix"
	@echo
	@echo "Statistical analysis targets:"
	@echo "  make prepare_de       Prepare statistical inputs"
	@echo "  make edger            Perform edgeR analysis"
	@echo "  make deseq2           Perform DESeq2 analysis"
	@echo "  make evaluate         Evaluate both DE methods"
	@echo "  make results          Display evaluation results"
	@echo "  make pca              Generate five PCA plots"
	@echo "  make heatmap          Generate selected heatmap"
	@echo "  make enrichment       Run signed p-value GSEA"
	@echo "  make enrichment_plot  Generate enrichment PDF and PNG"
	@echo
	@echo "Cleanup targets:"
	@echo "  make clean_de    Remove statistical results only"
	@echo "  make clean       Remove generated workflow data"
	@echo
	@echo "Current settings:"
	@echo "  SRR             = $(SRR)"
	@echo "  SAMPLE          = $(SAMPLE)"
	@echo "  N               = $(N)"
	@echo "  THREADS         = $(THREADS)"
	@echo "  JOBS            = $(JOBS)"
	@echo "  STRAND          = $(STRAND)"
	@echo "  FDR             = $(FDR)"
	@echo "  SELECTED_METHOD = $(SELECTED_METHOD)"
	@echo "  ENRICHMENT      = Signed p-value GSEA using edgeR"
	@echo


# ============================================================
# REFERENCE GENOME
# ============================================================

genome: $(FASTA) $(FAI) $(GFF) $(GFF_GZ) $(GFF_TBI) $(SAF)
	@echo "# Reference genome prepared"
	@ls -lh $(FASTA) $(FAI) $(GFF) $(SAF)


$(FASTA):
	mkdir -p $(dir $@)
	@echo "# Downloading reference genome"
	for acc in $(ACCESSIONS); do \
		curl -fsSL --http1.1 \
			"https://www.ncbi.nlm.nih.gov/sviewer/viewer.fcgi?id=$${acc}&db=nuccore&report=fasta&retmode=text"; \
	done > $@
	test -s $@
	test "$$(grep -c '^>' $@)" -eq 4
	seqkit stats $@


$(FAI): $(FASTA)
	samtools faidx $<


# ============================================================
# ORIGINAL GENBANK ANNOTATION
# ============================================================

$(GB):
	mkdir -p $(dir $@)
	@echo "# Downloading original GenBank annotation"
	for acc in $(ACCESSIONS); do \
		curl -fsSL --http1.1 \
			"https://www.ncbi.nlm.nih.gov/sviewer/viewer.fcgi?id=$${acc}&db=nuccore&report=genbank&retmode=text"; \
	done > $@
	test "$$(grep -c '^LOCUS' $@)" -eq 4
	test "$$(grep -c '^//$$' $@)" -eq 4


gff: $(GFF) $(GFF_GZ) $(GFF_TBI)
	@ls -lh $(GFF) $(GFF_GZ) $(GFF_TBI)


$(GFF): $(GB)
	mkdir -p $(dir $@)
	@echo "# Generating original GFF3 annotation"
	genbank_to \
		-g $(GB) \
		--gff3 gff/$(NAME).raw.gff3
	awk '/^##FASTA/ {exit} {print}' \
		gff/$(NAME).raw.gff3 > \
		gff/$(NAME).features.gff3
	awk '/^#/' \
		gff/$(NAME).features.gff3 > \
		gff/$(NAME).header
	awk '!/^#/ && NF' \
		gff/$(NAME).features.gff3 | \
		sort -k1,1 -k4,4n > \
		gff/$(NAME).sorted.gff3
	cat \
		gff/$(NAME).header \
		gff/$(NAME).sorted.gff3 > \
		$@
	rm -f \
		gff/$(NAME).raw.gff3 \
		gff/$(NAME).features.gff3 \
		gff/$(NAME).header \
		gff/$(NAME).sorted.gff3
	test -s $@


$(GFF_GZ): $(GFF)
	bgzip -c $< > $@


$(GFF_TBI): $(GFF_GZ)
	tabix -f -p gff $<


# ============================================================
# SUPPLEMENTARY REFSEQ ANNOTATION
# ============================================================

refseq: $(REFSEQ_GFF)
	@echo "# Supplementary RefSeq annotation prepared"
	@ls -lh $(REFSEQ_GB) $(REFSEQ_GFF)


$(REFSEQ_GB):
	mkdir -p $(dir $@)
	@echo "# Downloading supplementary RefSeq annotation"
	curl -fL --retry 3 \
		"https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=$(REFSEQ_ACCESSIONS)&rettype=gbwithparts&retmode=text" \
		-o $@
	test "$$(grep -c '^LOCUS' $@)" -eq 4
	test "$$(grep -c '^//$$' $@)" -eq 4
	grep '^LOCUS' $@


$(REFSEQ_GFF): $(REFSEQ_GB)
	@echo "# Converting supplementary RefSeq annotation"
	genbank_to \
		-g $(REFSEQ_GB) \
		--gff3 $@
	grep -q 'old_locus_tag=' $@
	grep -q 'gene=' $@
	test -s $@


# ============================================================
# SAF ANNOTATION
# ============================================================

saf: $(SAF)
	@ls -lh $(SAF)
	@head $(SAF)


$(SAF): $(GFF)
	@echo "# Generating SAF annotation"
	awk -F '\t' 'BEGIN { \
		OFS="\t"; \
		print "GeneID","Chr","Start","End","Strand" \
	} \
	$$3 == "gene" { \
		n = split($$9, attrs, ";"); \
		tag = ""; \
		for (i = 1; i <= n; i++) { \
			if (attrs[i] ~ /^locus_tag=/) { \
				sub(/^locus_tag=/, "", attrs[i]); \
				tag = attrs[i]; \
			} \
		} \
		if (tag != "") \
			print tag, $$1, $$4, $$5, $$7 \
	}' $(GFF) > $@
	test -s $@


# ============================================================
# FASTQ DOWNLOAD
# ============================================================

fastq: $(R1) $(R2)
	@ls -lh $(R1) $(R2)


# Grouped pattern rule creates both paired-end FASTQ files.

fastq/%_1.fastq fastq/%_2.fastq &:
	mkdir -p fastq
	@echo "# Downloading sequencing data: $*"
	fastq-dump \
		-X $(N) \
		--split-files \
		-O fastq \
		$*
	test -s fastq/$*_1.fastq
	test -s fastq/$*_2.fastq
	seqkit stats fastq/$*_1.fastq fastq/$*_2.fastq


# ============================================================
# HISAT2 INDEX
# ============================================================

index: $(INDEX_FILES)
	@echo "# HISAT2 index prepared"


$(INDEX_FILES) &: $(FASTA)
	mkdir -p hisat2
	@echo "# Building HISAT2 index"
	hisat2-build \
		$(FASTA) \
		$(HISAT2_INDEX)


# ============================================================
# SAMPLE-SPECIFIC BAM DEPENDENCIES
# ============================================================
#
# Associate each sample name with its SRA accession.
#
# These rules allow Make to resolve all six BAM dependencies
# directly, including during a dry run.
#
# Shared reference files and indexes are generated only once.
#
# ============================================================

define SAMPLE_RULE
bam/$(1).bam: fastq/$(2)_1.fastq fastq/$(2)_2.fastq $(INDEX_FILES)
endef

$(foreach s,$(SAMPLES),$(eval $(call SAMPLE_RULE,$(s),$(call run_for,$(s)))))

# Allow an explicitly selected sample to be processed separately.

ifeq ($(filter $(SAMPLE),$(SAMPLES)),)
$(eval $(call SAMPLE_RULE,$(SAMPLE),$(SRR)))
endif


# ============================================================
# ALIGNMENT
# ============================================================

align: $(BAM) $(BAM).bai $(BW)
	@ls -lh $(BAM) $(BAM).bai $(BW)


bam/%.bam:
	mkdir -p bam
	@echo "# Aligning sample: $*"
	hisat2 \
		--no-spliced-alignment \
		-p $(THREADS) \
		-x $(HISAT2_INDEX) \
		-1 $(filter %_1.fastq,$^) \
		-2 $(filter %_2.fastq,$^) | \
		samtools sort \
			-@ $(THREADS) \
			-o $@
	samtools quickcheck $@
	samtools flagstat $@


bam/%.bam.bai: bam/%.bam
	samtools index \
		-@ $(THREADS) \
		$<


# ============================================================
# BIGWIG COVERAGE
# ============================================================

bw/%.bw: bam/%.bam bam/%.bam.bai
	mkdir -p bw
	@echo "# Generating coverage for: $*"
	bamCoverage \
		--numberOfProcessors $(THREADS) \
		--binSize 1 \
		--bam $< \
		-o $@


# ============================================================
# INDIVIDUAL SAMPLE COUNTS
# ============================================================

counts: $(SAMPLE_COUNTS)
	@ls -lh $(SAMPLE_COUNTS)
	@ls -lh $(SAMPLE_COUNTS).summary


counts/%.counts.txt: bam/%.bam $(SAF)
	mkdir -p counts
	@echo "# Generating individual gene counts: $*"
	featureCounts \
		-T $(THREADS) \
		-p \
		--countReadPairs \
		-s $(STRAND) \
		-F SAF \
		-a $(SAF) \
		-o $@ \
		$<


# ============================================================
# COMBINED GENE COUNT MATRIX
# ============================================================

matrix: $(MATRIX)
	@echo
	@echo "# Combined featureCounts matrix:"
	@ls -lh $(RAW_MATRIX)
	@echo
	@echo "# Annotated master count matrix:"
	@ls -lh $(MATRIX)
	@head -n 5 $(MATRIX)


$(RAW_MATRIX): $(SAF) $(DESIGN) $(BATCH_BAMS)
	mkdir -p counts
	@echo "# Generating combined gene count matrix"
	test "$(words $(BATCH_BAMS))" -eq "$(EXPECTED_SAMPLES)"
	featureCounts \
		-T $(THREADS) \
		-p \
		--countReadPairs \
		-s $(STRAND) \
		-F SAF \
		-a $(SAF) \
		-o $@ \
		$(BATCH_BAMS)
	test -s $@


# ============================================================
# ANNOTATED MASTER GENE COUNT MATRIX
# ============================================================

annotate: $(MATRIX)
	@echo "# Annotated master gene count matrix:"
	@ls -lh $(MATRIX)
	@head -n 5 $(MATRIX)


$(MATRIX): $(RAW_MATRIX) $(GFF) $(REFSEQ_GFF) $(ANNOTATE_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Annotating original gene counts"
	$(RSCRIPT) $(ANNOTATE_SCRIPT)
	test -s $@


# ============================================================
# SINGLE-SAMPLE WORKFLOW
# ============================================================

single: genome index align counts
	@echo "# Single-sample processing complete"


# ============================================================
# BATCH RNA-SEQ WORKFLOW
# ============================================================

samples: $(BATCH_BAMS) $(BATCH_BW) $(BATCH_COUNTS)


batch: genome index
	@echo "# Processing all experimental samples"
	test "$(words $(SAMPLES))" -eq "$(EXPECTED_SAMPLES)"
	$(MAKE) -j$(JOBS) samples
	$(MAKE) matrix
	@echo "# Batch RNA-Seq processing complete"


# ============================================================
# PREPARE DIFFERENTIAL EXPRESSION INPUTS
# ============================================================

prepare_de: $(DE_DESIGN) $(DE_COUNTS)
	@echo "# Statistical input files:"
	@ls -lh $(DE_DESIGN) $(DE_COUNTS)
	@echo
	@cat $(DE_DESIGN)
	@echo
	@head -n 5 $(DE_COUNTS)


$(DE_DESIGN) $(DE_COUNTS) &: $(MATRIX) $(DESIGN)
	mkdir -p $(DATA)
	@echo "# Preparing statistical analysis inputs"
	$(RSCRIPT) -e "$$PREPARE_DE_R" \
		$(MATRIX) \
		$(DE_DESIGN) \
		$(DE_COUNTS) \
		$(CONTROL_PREFIX) \
		$(TREATMENT_PREFIX)
	test -s $(DE_DESIGN)
	test -s $(DE_COUNTS)


# ============================================================
# EDGER DIFFERENTIAL EXPRESSION
# ============================================================

edger: $(EDGER)


$(EDGER): $(DE_COUNTS) $(DE_DESIGN) $(MATRIX) $(EDGER_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Running edgeR differential expression analysis"
	$(RSCRIPT) $(EDGER_SCRIPT) \
		-c $(DE_COUNTS) \
		-d $(DE_DESIGN) \
		-o $@.tmp
	$(RSCRIPT) -e "$$ADD_PRODUCTS_R" \
		$@.tmp \
		$(MATRIX) \
		$@
	rm -f $@.tmp
	test -s $@


# ============================================================
# DESEQ2 DIFFERENTIAL EXPRESSION
# ============================================================

deseq2: $(DESEQ)


$(DESEQ): $(DE_COUNTS) $(DE_DESIGN) $(MATRIX) $(DESEQ_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Running DESeq2 differential expression analysis"
	$(RSCRIPT) $(DESEQ_SCRIPT) \
		-c $(DE_COUNTS) \
		-d $(DE_DESIGN) \
		-o $@.tmp
	$(RSCRIPT) -e "$$ADD_PRODUCTS_R" \
		$@.tmp \
		$(MATRIX) \
		$@
	rm -f $@.tmp
	test -s $@


# ============================================================
# EVALUATE DIFFERENTIAL EXPRESSION METHODS
# ============================================================
#
# Evaluation metrics:
#
#   1. Significant gene counts
#   2. Jaccard index
#   3. Pearson correlation of log2 fold changes
#
# Evaluation provides decision support.
# Final method selection is made by the analyst.
#
# ============================================================

evaluate: $(SUMMARY)


$(SUMMARY): $(DE_COUNTS) $(DE_DESIGN) $(EDGER) $(DESEQ) $(EVAL_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Evaluating differential expression methods"
	$(RSCRIPT) $(EVAL_SCRIPT)
	test -s $@


# ============================================================
# DISPLAY EVALUATION RESULTS
# ============================================================

results: $(SUMMARY)
	@echo
	@echo "Differential Expression Evaluation"
	@echo "========================================"
	@cat $(SUMMARY)
	@echo


# ============================================================
# PRINCIPAL COMPONENT ANALYSIS
# ============================================================
#
# Five PCA plots:
#
#   1. Original raw gene count matrix.
#   2. edgeR significant genes.
#   3. DESeq2 significant genes.
#   4. edgeR non-significant fitted genes.
#   5. DESeq2 non-significant fitted genes.
#
# Raw counts are always used for variance stabilization.
# DE results are used only to identify gene subsets.
#
# All plots are generated directly in PNG format.
#
# ============================================================

pca: $(PCA_PLOTS)
	@echo
	@echo "PCA Analysis Complete"
	@echo "========================================"
	@ls -lh $(PCA_PLOTS)
	@echo


# ------------------------------------------------------------
# Baseline PCA
# ------------------------------------------------------------

$(PCA_BASELINE): $(DE_COUNTS) $(DE_DESIGN) $(PCA_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating baseline PCA"
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $(DE_COUNTS) \
		-o $@
	test -s $@


# ------------------------------------------------------------
# edgeR differentially expressed genes
# ------------------------------------------------------------

$(PCA_EDGER_DE): $(EDGER) $(DE_COUNTS) $(DE_DESIGN) $(PCA_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating edgeR DE PCA"
	$(RSCRIPT) -e "$$PREPARE_PCA_R" \
		$(DE_COUNTS) \
		$(EDGER) \
		$@.tmp.csv
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $@.tmp.csv \
		-f $(FDR) \
		-o $@
	rm -f $@.tmp.csv
	test -s $@


# ------------------------------------------------------------
# DESeq2 differentially expressed genes
# ------------------------------------------------------------

$(PCA_DESEQ_DE): $(DESEQ) $(DE_COUNTS) $(DE_DESIGN) $(PCA_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating DESeq2 DE PCA"
	$(RSCRIPT) -e "$$PREPARE_PCA_R" \
		$(DE_COUNTS) \
		$(DESEQ) \
		$@.tmp.csv
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $@.tmp.csv \
		-f $(FDR) \
		-o $@
	rm -f $@.tmp.csv
	test -s $@


# ------------------------------------------------------------
# edgeR non-significant fitted genes
# ------------------------------------------------------------

$(PCA_EDGER_NONDE): $(EDGER) $(DE_COUNTS) $(DE_DESIGN) $(PCA_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating edgeR non-DE PCA"
	$(RSCRIPT) -e "$$PREPARE_PCA_R" \
		$(DE_COUNTS) \
		$(EDGER) \
		$@.tmp.csv
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $@.tmp.csv \
		-f $(FDR) \
		--invert \
		-o $@
	rm -f $@.tmp.csv
	test -s $@


# ------------------------------------------------------------
# DESeq2 non-significant fitted genes
# ------------------------------------------------------------

$(PCA_DESEQ_NONDE): $(DESEQ) $(DE_COUNTS) $(DE_DESIGN) $(PCA_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating DESeq2 non-DE PCA"
	$(RSCRIPT) -e "$$PREPARE_PCA_R" \
		$(DE_COUNTS) \
		$(DESEQ) \
		$@.tmp.csv
	$(RSCRIPT) $(PCA_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $@.tmp.csv \
		-f $(FDR) \
		--invert \
		-o $@
	rm -f $@.tmp.csv
	test -s $@


# ============================================================
# HEATMAP ANALYSIS
# ============================================================
#
# Use normalized counts from the analyst-selected DE method.
#
# Gene names are used as labels when available.
# Missing gene names fall back to the original locus tags.
#
# The heatmap script applies row-wise z-score normalization.
#
# ============================================================

heatmap: $(HEATMAP)
	@echo
	@echo "Heatmap Analysis Complete"
	@echo "========================================"
	@ls -lh $(HEATMAP)
	@echo


$(HEATMAP): $(SELECTED_COUNTS) $(DE_DESIGN) $(HEATMAP_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating differentially expressed gene heatmap"
	@echo "# Selected method: $(SELECTED_METHOD)"
	$(RSCRIPT) $(HEATMAP_SCRIPT) \
		-d $(DE_DESIGN) \
		-c $(SELECTED_COUNTS) \
		-f $(FDR) \
		-o $@
	test -s $@


# ============================================================
# FUNCTIONAL ENRICHMENT
# ============================================================
#
# Primary method:
#
#   clusterProfiler GSEA
#
# Ranking statistic:
#
#   sign(log2FC) * -log10(PValue)
#
# Input:
#
#   edgeR differential expression results.
#   Organism-specific GO annotations.
#
# GO category:
#
#   Biological Process (BP).
#
# GO hierarchy and statistical settings are handled
# by the enrichment R script.
#
# Existing GO annotations are reused.
# Download occurs only when the GAF file is missing.
#
# ORA, topGO and alternative GSEA trial results
# are retained but not regenerated.
#
# ============================================================

$(GO_GAF):
	mkdir -p $(dir $@)
	@echo "# Downloading radiodurans GO annotations"
	curl -fsSL --retry 3 \
		"$(GO_GAF_URL)" \
		-o $@.tmp
	gzip -t $@.tmp
	mv $@.tmp $@


enrichment: $(ENRICHMENT)
	@echo
	@echo "Functional Enrichment Complete"
	@echo "========================================"
	@ls -lh $(ENRICHMENT)
	@echo


$(ENRICHMENT): $(EDGER) $(GO_GAF) $(ENRICHMENT_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Running signed p-value GSEA"
	@echo "# Using edgeR differential expression results"
	$(RSCRIPT) $(ENRICHMENT_SCRIPT)
	test -s $@


# ============================================================
# ENRICHMENT VISUALIZATION
# ============================================================
#
# Generate the directional GSEA enrichment dot plot.
#
# Horizontal axis:
#   Normalized Enrichment Score (NES)
#
# Vertical axis:
#   Biological Process GO terms
#
# Red circles:
#   Positive enrichment
#
# Blue circles:
#   Negative enrichment
#
# Open circles:
#   Exploratory results (FDR >= 0.05)
#
# Filled circles:
#   Significant results (FDR < 0.05)
#
# Circle size:
#   Gene set size
#
# Outputs:
#   Landscape letter-sized PDF and PNG.
#
# ============================================================

enrichment_plot: $(ENRICHMENT_PLOTS)
	@echo
	@echo "Enrichment Visualization Complete"
	@echo "========================================"
	@ls -lh $(ENRICHMENT_PLOTS)
	@echo


$(ENRICHMENT_PLOTS) &: $(ENRICHMENT) $(ENRICHMENT_PLOT_SCRIPT)
	mkdir -p $(RESULTS)
	@echo "# Generating directional GSEA enrichment dot plot"
	$(RSCRIPT) $(ENRICHMENT_PLOT_SCRIPT)
	test -s $(ENRICHMENT_PDF)
	test -s $(ENRICHMENT_PNG)


# ============================================================
# COMPLETE STATISTICAL ANALYSIS
# ============================================================

analysis: edger deseq2 evaluate results pca heatmap enrichment enrichment_plot
	@echo
	@echo "========================================"
	@echo "Statistical Analysis Complete"
	@echo "========================================"
	@echo
	@echo "Master counts:    $(MATRIX)"
	@echo "edgeR results:    $(EDGER)"
	@echo "DESeq2 results:   $(DESEQ)"
	@echo "DE evaluation:    $(SUMMARY)"
	@echo "Selected method:  $(SELECTED_METHOD)"
	@echo "Heatmap:          $(HEATMAP)"
	@echo "GSEA results:     $(ENRICHMENT)"
	@echo "GSEA plot:        $(ENRICHMENT_PNG)"
	@echo "GSEA PDF:         $(ENRICHMENT_PDF)"
	@echo
	@ls -lh $(RESULTS)
	@echo


# ============================================================
# COMPLETE RNA-SEQ WORKFLOW
# ============================================================

all: batch
	$(MAKE) analysis
	@echo
	@echo "========================================"
	@echo "Radiodurans RNA-Seq Workflow Complete"
	@echo "========================================"
	@echo


# ============================================================
# CLEAN STATISTICAL ANALYSIS
# ============================================================
#
# Preserve:
#
#   Reference genome
#   Original and RefSeq annotations
#   FASTQ files
#   BAM files
#   BigWig files
#   Original featureCounts results
#   Annotated master gene count matrix
#   Source scripts
#   Original experimental design
#   GO annotation files
#   Exploratory enrichment trial results
#   Documentation and manually annotated figures
#
# ============================================================

clean_de:
	rm -f $(DE_DESIGN) $(DE_COUNTS)
	rm -f $(EDGER) $(DESEQ) $(SUMMARY)
	rm -f $(EDGER).tmp $(DESEQ).tmp
	rm -f $(PCA_PLOTS)
	rm -f $(addsuffix .tmp.csv,$(PCA_PLOTS))
	rm -f $(RESULTS)/heatmap_edger_de.png
	rm -f $(RESULTS)/heatmap_deseq2_de.png
	rm -f $(ENRICHMENT) $(ENRICHMENT_PLOTS)
	@echo "# Statistical analysis outputs removed"
	@echo "# Original RNA-Seq processing preserved"
	@echo "# GO annotations preserved"
	@echo "# Exploratory enrichment trial results preserved"


# ============================================================
# CLEAN COMPLETE WORKFLOW
# ============================================================

clean: clean_de
	rm -rf \
		fasta \
		gff \
		fastq \
		hisat2 \
		bam \
		bw \
		counts
	rm -f $(REFSEQ_GB)
	rm -f $(REFSEQ_GFF)
	rm -f $(MATRIX)
	@echo "# Generated RNA-Seq workflow files removed"
	@echo "# Original design and source scripts preserved"
	@echo "# GO annotations preserved"


# ============================================================
# PHONY TARGETS
# ============================================================

.PHONY: \
	help \
	genome \
	gff \
	refseq \
	saf \
	fastq \
	index \
	align \
	counts \
	matrix \
	annotate \
	single \
	samples \
	batch \
	prepare_de \
	edger \
	deseq2 \
	evaluate \
	results \
	pca \
	heatmap \
	enrichment \
	enrichment_plot \
	analysis \
	all \
	clean_de \
	clean