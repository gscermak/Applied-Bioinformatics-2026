# ============================================================
# Makefile: Deinococcus radiodurans DdrO Motif Analysis
#
# Applied Bioinformatics 2026
#
# Purpose:
#   Reproduce the discovery and validation of the Radiation/
#   Desiccation Response Motif (RDRM) associated with DdrO.
#
# Scientific reference:
#   Eugenie et al. (2021), Cells 10(10), 2536
#   DOI: 10.3390/cells10102536
#
# Methodological reference:
#   Biostar Handbook - ChIP-Seq Motifs
#
# Prerequisites:
#   Original design.csv (run, sample and treatment metadata)
#   Network access for reference and read downloads
#   Activated bioinfo environment
#   MEME Suite 5.5.9 installed from official source
#
# Usage:
#   bioinfo
#   make help
#   make check
#   make all
#   make results
#   make view
#   make igv
#
# Production workflow:
#   make motif
#
# ============================================================

SHELL := /bin/bash

.SHELLFLAGS := -eu -o pipefail -c

.DEFAULT_GOAL := help

.ONESHELL:
.DELETE_ON_ERROR:
.NOTPARALLEL:

MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

# ============================================================
# Configuration
# ============================================================

# Reference genome
REF_GZ := fasta/R1_13939O.fa.gz
FASTA := fasta/R1_13939O.fa
FAI := $(FASTA).fai

# Genome annotations
GFF := gff/R1_13939O.gff.gz

# Input and output directories
PEAKDIR := peaks
BWDIR := bw
MOTIFDIR := motifs
RESULTDIR := results

# Biological replicates
REPLICATES := 1 2 3

# Validation replicates
VALIDATION_REPS := 2 3

# Required MEME Suite version
MEME_VERSION := 5.5.9

# Published exact ddrC motif
DDRC_MOTIF := GTTATGTCAAAAACATAATC

# Published degenerate RDRM consensus
RDRM_MOTIF := TATGYYHTTARCRKA

# Peak boundary extension
PEAK_EXTENSION := 50

# Baseline summit window
BASE_WINDOW := 50

# Selected summit window
WINDOW := 150

# Number of strongest peaks selected
TOP := 100

# Central motif discovery search length
CCUT := 100

# Disable trimming for full-window discovery
FULL_CCUT := 0

# Motif width parameters
MINW := 10
MAXW := 25

# Shannon entropy threshold
ENTROPY := 1.8

# Minimum number of filtered sequences
MIN_SEQUENCES := 10

# Tomtom significance threshold
TOMTOM_Q := 0.05

# Tomtom minimum motif overlap
TOMTOM_OVERLAP := 10

# FIMO genome-wide p-value threshold
FIMO_P := 0.0001

# FIMO false discovery rate threshold
FIMO_Q := 0.05

# Published motif reconstruction
PUBLISHED_MINW := 14
PUBLISHED_MAXW := 18
PUBLISHED_NMOTIFS := 1
PUBLISHED_MODEL := oops
PUBLISHED_COUNT := 38

# IGV configuration
IGV_HOST := localhost
IGV_PORT := 60151
IGV_REGION := CP068791.1:2500-5500
# Saved IGV session (override on the make command line if needed).
IGV_SESSION ?= igv_session.xml
IGV_FIGURE := $(RESULTDIR)/igv_ddrC_motif.png
# Allow IGV time to render after restoring the session.
IGV_RENDER_WAIT ?= 5
IGV_SNAPSHOT_TIMEOUT ?= 30

# Reporting scripts and outputs
PYTHON ?= python
LOGO_SCRIPT := src/plot_logos.py
ENRICHMENT_SCRIPT := src/plot_enrichment.py
LOGO_FIGURE := $(RESULTDIR)/motif_logos.png
ENRICHMENT_FIGURE := $(RESULTDIR)/motif_enrichment.png
REPORT := $(RESULTDIR)/motif_summary.txt

# Web browser
BROWSER := firefox

# ============================================================
# Common files
# ============================================================

SIZES := $(MOTIFDIR)/genome.sizes
BACKGROUND := $(MOTIFDIR)/genome.background

EXACT_TSV := $(MOTIFDIR)/ddrC_exact.tsv
EXACT_GFF := $(MOTIFDIR)/ddrC_exact.gff

DEGENERATE_TSV := $(MOTIFDIR)/rdrm_degenerate.tsv
DEGENERATE_GFF := $(MOTIFDIR)/rdrm_degenerate.gff

BASE_BED := $(MOTIFDIR)/DdrO_rep1_summits_extended.bed
BASE_SEQUENCES := $(MOTIFDIR)/DdrO_rep1_sequences.fa

WINDOW_BED := $(MOTIFDIR)/DdrO_rep1_summits_150bp.bed
WINDOW_SEQUENCES := $(MOTIFDIR)/DdrO_rep1_sequences_150bp.fa

COMPLEX_SEQUENCES := $(MOTIFDIR)/DdrO_rep1_top100_complex.fa
COMPLEX_REPORT := $(RESULTDIR)/DdrO_rep1_complexity.tsv

PUBLISHED_FASTA := $(MOTIFDIR)/RDRM_published.fa
PUBLISHED_OUT := $(RESULTDIR)/meme_published_rdrm
PUBLISHED_MEME := $(PUBLISHED_OUT)/meme.txt

REFERENCE_MEME := $(RESULTDIR)/memechip_rep1_top100/meme_out/meme.txt

FIMO_OUT := $(RESULTDIR)/fimo_genome
FIMO_HITS := $(MOTIFDIR)/RDRM_genome.bed
FIMO_SUMMARY := $(RESULTDIR)/fimo_genome_evaluation.tsv
FIMO_COUNTS := $(RESULTDIR)/fimo_genome_counts.tsv

# ============================================================
# Phony targets
# ============================================================

.PHONY: help check prepare background \
        ex1 ex2 ex3 ex4 ex5 ex6 \
        ex7_1 ex7_2 ex8_1 ex8_2 ex9 \
        ex10_1 ex10_2 ex10_3a ex10_3b ex10_3c \
        sensitivity production all results plots report_text igv_ready igv igv_snapshot view clean

# ============================================================
# Help
# ============================================================

# GenBank accessions for the four replicons of the
# Deinococcus radiodurans R1 ATCC 13939O reference genome.
ACCESSIONS = CP068791.1 CP068792.1 CP068793.1 CP068794.1

# Name of the reference genome
NAME = R1_13939O

# Genome FASTA file

# GenBank annotation file
GB = gff/$(NAME).gb

# GFF annotation file

# SRR accession number for the default ChIP sample
SRR = SRR14698470

# Default ChIP sample name
SAMPLE = DdrO_rep1

# Number of spots to download
N = 1000000

# Number of threads used by each BWA alignment
THREADS ?= 2

# Number of samples processed in parallel
JOBS ?= 2

# Paired-end FASTQ files for the current ChIP sample
R1 = fastq/$(SRR)_1.fastq
R2 = fastq/$(SRR)_2.fastq

# BAM file for the current ChIP sample
BAM = bam/$(SAMPLE).bam

# BigWig coverage file for the current ChIP sample
BW = bw/$(SAMPLE).bw

# BWA index sentinel
BWA_INDEXES = $(addprefix $(REF_GZ).,amb ann bwt pac sa)

# Input control sample
CONTROL = Input_rep1

# SRA accession for the Input control
CONTROL_SRR = SRR14698473

# Paired-end FASTQ files for the Input control
CONTROL_R1 = fastq/$(CONTROL_SRR)_1.fastq
CONTROL_R2 = fastq/$(CONTROL_SRR)_2.fastq

# BAM and BigWig files for the Input control
BAM_CONTROL = bam/$(CONTROL).bam
BW_CONTROL = bw/$(CONTROL).bw

# Effective genome size of D. radiodurans R1_13939O
GENOME_SIZE = 3279219

# Output peak file for the current ChIP sample
PEAKS = peaks/$(SAMPLE)_peaks.narrowPeak

# Current directory

# Netcat command to send commands to IGV

# Design file
DESIGN = design.csv

# Run multiple samples in parallel
PARALLEL = parallel --eta --colsep , --header : --jobs $(JOBS) --lb

SUMMITS = peaks/$(SAMPLE)_summits.bed
SELF := $(abspath $(lastword $(MAKEFILE_LIST)))
# Indirection prevents the GNU Parallel batch recipe running during make -n.
MAKE_CMD := $(MAKE)

help:
	@echo "DdrO ChIP-Seq and motif study"
	echo "  make check        Verify software"
	echo "  make data         Download and process base data"
	echo "  make sensitivity  Run exploratory motif experiments"
	echo "  make motif        Run selected motif analysis"
	echo "  make results      Generate plots and save/display text report"
	echo "  make plots        Regenerate the two Python figures only"
	echo "  make all          Run complete workflow including IGV (must be running)"
	echo "  make igv          Restore saved IGV session (or load tracks)"
	echo "  make igv_snapshot Save current IGV view as PNG"
	echo "  make view         Open existing HTML reports (optional)"
	echo "  make clean        Remove derived outputs; preserve sources"
	echo "  N=$(N), THREADS=$(THREADS), JOBS=$(JOBS)"
	echo "  Individual ex* targets remain available."

# Reference genome
# ---------------------------------------------------------

# Download and prepare the reference genome and annotation.
genome: $(REF_GZ) $(REF_GZ).fai $(REF_GZ).gzi $(GFF) $(GFF).tbi
	@ls -lh $(REF_GZ)
	@ls -lh $(REF_GZ).fai
	@ls -lh $(GFF)
	@ls -lh $(GFF).tbi


# Download the four reference replicons, combine them,
# compress the FASTA, and create the FASTA index.
$(REF_GZ):
	mkdir -p $(dir $@)
	for acc in $(ACCESSIONS); do \
		curl -fsSL --http1.1 \
			"https://www.ncbi.nlm.nih.gov/sviewer/viewer.fcgi?id=$${acc}&db=nuccore&report=fasta&retmode=text"; \
	done | bgzip > $@
	seqkit stats $@

$(REF_GZ).fai $(REF_GZ).gzi &: $(REF_GZ)
	samtools faidx $(REF_GZ)


# ---------------------------------------------------------
# Genome annotation
# ---------------------------------------------------------

# Download the four annotated GenBank records and combine them.
$(GB):
	mkdir -p $(dir $@)
	for acc in $(ACCESSIONS); do \
		curl -fsSL --http1.1 \
			"https://www.ncbi.nlm.nih.gov/sviewer/viewer.fcgi?id=$${acc}&db=nuccore&report=genbank&retmode=text"; \
	done > $@


# Convert GenBank annotation to GFF3,
# remove the embedded FASTA section,
# sort, compress, and create a Tabix index.
gff: $(GFF) $(GFF).tbi
	@ls -lh $(GFF)
	@ls -lh $(GFF).tbi


$(GFF): $(GB)
	mkdir -p $(dir $@)
	genbank_to -g $(GB) --gff3 gff/$(NAME).gff3
	awk '/^##FASTA/ {exit} {print}' \
		gff/$(NAME).gff3 > gff/$(NAME).features.gff3
	grep '^#' \
		gff/$(NAME).features.gff3 > gff/$(NAME).header
	grep -v '^#' \
		gff/$(NAME).features.gff3 | \
		sort -k1,1 -k4,4n > gff/$(NAME).sorted.gff3
	cat \
		gff/$(NAME).header \
		gff/$(NAME).sorted.gff3 | \
		bgzip > $@
	rm -f \
		gff/$(NAME).features.gff3 \
		gff/$(NAME).header \
		gff/$(NAME).sorted.gff3


# ---------------------------------------------------------
# BWA index
# ---------------------------------------------------------

index: $(BWA_INDEXES)


$(BWA_INDEXES) &: $(REF_GZ)
	bwa index $<


# ---------------------------------------------------------
# ChIP FASTQ files
# ---------------------------------------------------------

fastq: $(R1) $(R2)
	@ls -lh $(R1)
	@ls -lh $(R2)


# fastq-dump --split-files creates both paired-end files
# in one operation. &: tells Make that both files are
# produced together by the same recipe.
$(R1) $(R2) &:
	mkdir -p fastq
	fastq-dump \
		-X $(N) \
		--split-files \
		-O fastq \
		$(SRR)
	seqkit stats $(R1) $(R2)


# ---------------------------------------------------------
# ChIP alignment
# ---------------------------------------------------------

align: $(BAM) $(BAM).bai $(BW)
	@ls -lh $(BAM)
	@ls -lh $(BAM).bai
	@ls -lh $(BW)


$(BAM): $(BWA_INDEXES) $(R1) $(R2)
	mkdir -p $(dir $@)
	bwa mem \
		-t $(THREADS) \
		$(REF_GZ) \
		$(R1) \
		$(R2) | \
		samtools sort -o $@
	samtools flagstat $@


$(BW): $(BAM) $(BAM).bai
	mkdir -p $(dir $@)
	bamCoverage \
		--binSize 1 \
		--bam $< \
		-o $@


# ---------------------------------------------------------
# Input control
# ---------------------------------------------------------

# Download the paired-end Input control FASTQ files.
# These are also a grouped target so fastq-dump runs once.
$(CONTROL_R1) $(CONTROL_R2) &:
	mkdir -p fastq
	fastq-dump \
		-X $(N) \
		--split-files \
		-O fastq \
		$(CONTROL_SRR)
	seqkit stats $(CONTROL_R1) $(CONTROL_R2)


# Align the Input control.
$(BAM_CONTROL): $(BWA_INDEXES) $(CONTROL_R1) $(CONTROL_R2)
	mkdir -p $(dir $@)
	bwa mem \
		-t $(THREADS) \
		$(REF_GZ) \
		$(CONTROL_R1) \
		$(CONTROL_R2) | \
		samtools sort -o $@
	samtools flagstat $@


# Generate the Input control BigWig coverage file.
$(BW_CONTROL): $(BAM_CONTROL) $(BAM_CONTROL).bai
	mkdir -p $(dir $@)
	bamCoverage \
		--binSize 1 \
		--bam $< \
		-o $@


# Build the complete Input control.
control: $(BAM_CONTROL) $(BAM_CONTROL).bai $(BW_CONTROL)
	@ls -lh $(BAM_CONTROL)
	@ls -lh $(BAM_CONTROL).bai
	@ls -lh $(BW_CONTROL)


# ---------------------------------------------------------
# Peak calling
# ---------------------------------------------------------

# Call narrow DdrO ChIP-seq peaks relative to the Input control.
$(PEAKS) $(SUMMITS) &: $(BAM) $(BAM_CONTROL)
	mkdir -p $(dir $@)
	macs3 callpeak \
		-f BAMPE \
		-g $(GENOME_SIZE) \
		-n $(SAMPLE) \
		-t $(BAM) \
		-c $(BAM_CONTROL) \
		--outdir peaks


peaks: $(PEAKS) $(SUMMITS)
	@ls -lh $(PEAKS)



$(GFF).tbi: $(GFF)
	tabix -f -p gff $(GFF)

$(BAM).bai: $(BAM)
	samtools index $<

$(BAM_CONTROL).bai: $(BAM_CONTROL)
	samtools index $<

chip_sample: genome index align control peaks

# Validate the original sample sheet before any downloads.
design_check:
	@echo "# Checking $(DESIGN)"
	test -s "$(DESIGN)" || { echo "# ERROR: Original design.csv is required"; exit 1; }
	awk -F, 'NR == 1 {
	    for (i=1; i<=NF; i++) {
	        if ($$i == "run") r=i
	        if ($$i == "sample") s=i
	    }
	    if (!r || !s) { print "# ERROR: Expected run and sample columns"; exit 1 }
	    next
	}
	$$2 != "Input" && NF {
	    if ($$r !~ /^SRR[0-9]+$$/ || $$s !~ /^DdrO_rep[123]$$/) { bad=1; next }
	    if (++seen[$$s] > 1 || ++runs[$$r] > 1 || $$r == "$(CONTROL_SRR)") bad=1
	}
	END {
	    if (!r || !s || bad || !seen["DdrO_rep1"] || !seen["DdrO_rep2"] || !seen["DdrO_rep3"]) {
	        print "# ERROR: Expected one distinct run for each of DdrO_rep1, DdrO_rep2, DdrO_rep3"
	        exit 1
	    }
	}' "$(DESIGN)"

# The original design.csv supplies run and sample columns.
data: check design_check genome index control
	@echo "# Processing ChIP-Seq samples from $(DESIGN)"
	test -s "$(DESIGN)"
	awk -F, 'NR == 1 || $$2 != "Input"' "$(DESIGN)" | \
	    $(PARALLEL) $(MAKE_CMD) -f "$(SELF)" SRR={run} SAMPLE={sample} THREADS=$(THREADS) chip_sample
	for REP in $(REPLICATES); do
	    test -s "$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak"
	    test -s "$(PEAKDIR)/DdrO_rep$${REP}_summits.bed"
	    test -s "$(BWDIR)/DdrO_rep$${REP}.bw"
	done
	echo "# Base data processing completed"

.PHONY: data genome gff index fastq align control peaks chip_sample input_check motif clean_motif design_check


# ============================================================
# Software and input verification
# ============================================================

check:
	@echo "# Checking software environment"

	for TOOL in seqkit samtools bedtools \
	            meme meme-chip streme centrimo \
	            tomtom fimo spamo fasta-get-markov \
	            awk sort gzip tee column curl bgzip tabix \
	            bwa fastq-dump genbank_to bamCoverage macs3 parallel "$(PYTHON)"
	do
	    if ! command -v "$$TOOL" >/dev/null 2>&1; then
	        echo "# ERROR: Missing software: $$TOOL"
	        exit 1
	    fi

	    printf "%-20s %s\n" "$$TOOL" \
	        "$$(command -v "$$TOOL")"
	done

	echo
	echo "# Checking MEME Suite version"

	VERSION=$$(meme -version)

	echo "# Installed version: $$VERSION"
	echo "# Required version:  $(MEME_VERSION)"

	if [[ "$$VERSION" != "$(MEME_VERSION)" ]]; then
	    echo "# ERROR: Unexpected MEME Suite version"
	    exit 1
	fi

	echo "# Checking Python plotting packages"
	"$(PYTHON)" -c "import numpy, pandas, matplotlib, logomaker"
	echo "# Software verification completed"

input_check: check
	@echo "# Checking original ChIP-Seq input files"

	for FILE in "$(REF_GZ)" \
	            "$(REF_GZ).fai" \
	            "$(REF_GZ).gzi"
	do
	    if [[ ! -s "$$FILE" ]]; then
	        echo "# ERROR: Missing input: $$FILE"
	        exit 1
	    fi
	done

	for REP in $(REPLICATES)
	do
	    for FILE in \
	        "$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak" \
	        "$(PEAKDIR)/DdrO_rep$${REP}_summits.bed"
	    do
	        if [[ ! -s "$$FILE" ]]; then
	            echo "# ERROR: Missing input: $$FILE"
	            exit 1
	        fi
	        echo "# Found: $$FILE"
	    done
	done

	echo
	echo "# Environment and input verification completed"

# ============================================================
# Reference genome preparation
# ============================================================

prepare: input_check
	@echo "# Preparing project directories"

	mkdir -p "$(MOTIFDIR)" "$(RESULTDIR)"

	echo "# Checking uncompressed reference genome"

	if [[ ! -s "$(FASTA)" || "$(REF_GZ)" -nt "$(FASTA)" ]]; then
	    echo "# Decompressing reference genome"

	    gzip -dc "$(REF_GZ)" > "$(FASTA).tmp"

	    mv "$(FASTA).tmp" "$(FASTA)"
	fi

	if [[ ! -s "$(FAI)" || "$(FASTA)" -nt "$(FAI)" ]]; then
	    echo "# Indexing reference genome"

	    samtools faidx "$(FASTA)"
	fi

	echo "# Generating genome chromosome sizes"

	cut -f1,2 "$(FAI)" > "$(SIZES)"

	echo "# Reference genome statistics"

	seqkit stats "$(FASTA)"

	echo "# Genome chromosome sizes"

	cat "$(SIZES)"

# ============================================================
# Generate genome-wide nucleotide background
# ============================================================

background: prepare
	@echo "# Generating genome-wide nucleotide background"

	fasta-get-markov \
	    -dna \
	    -m 0 \
	    "$(FASTA)" \
	    "$(BACKGROUND)"

# ============================================================
# Common MEME-ChIP procedure
#
# Argument 1: Input FASTA
# Argument 2: Output directory
# Argument 3: Central discovery search length
# ============================================================

define RUN_MEMECHIP
	echo "# Input sequence statistics"

	seqkit stats "$(1)"

	echo "# Running MEME-ChIP: $(2)"

	meme-chip \
	    -ccut "$(3)" \
	    -minw "$(MINW)" \
	    -maxw "$(MAXW)" \
	    -oc "$(2)" \
	    "$(1)" \
	    2>&1 | tee "$(2).log"

	echo "# Verifying MEME-ChIP output"

	test -s "$(2)/summary.tsv"
	test -s "$(2)/meme_out/meme.txt"
	test -s "$(2)/meme-chip.html"

	for TOOL in meme streme centrimo tomtom meme-chip_html_to_tsv
	do
	    if ! grep -Fq "$$TOOL ran successfully" "$(2).log"; then
	        echo "# ERROR: MEME-ChIP component not verified: $$TOOL"
	        exit 1
	    fi
	done

	echo "# Motif discovery results"

	cat "$(2)/summary.tsv"
endef

# ============================================================
# Common high-scoring peak discovery procedure
#
# Argument 1: Biological replicate
#
# Output names retain the original top100 and 150bp labels
# used during experimental development.
# ============================================================

define TOP_DISCOVERY
	REP="$(1)"

	SAMPLE="DdrO_rep$${REP}"

	PEAKS="$(PEAKDIR)/$${SAMPLE}_peaks.narrowPeak"

	SELECTED="$(MOTIFDIR)/$${SAMPLE}_top100.narrowPeak"

	SUMMITS="$(MOTIFDIR)/$${SAMPLE}_top100_summits.bed"

	BED="$(MOTIFDIR)/$${SAMPLE}_top100_150bp.bed"

	SEQUENCES="$(MOTIFDIR)/$${SAMPLE}_top100_sequences.fa"

	OUT="$(RESULTDIR)/memechip_rep$${REP}_top100"

	echo
	echo "# Processing $$SAMPLE"

	echo "# Selecting top $(TOP) peaks by signalValue"

	sort -k7,7gr "$$PEAKS" | \
	    awk -v n="$(TOP)" 'NR <= n' > "$$SELECTED"

	echo "# Selected peak count"

	wc -l "$$SELECTED"

	echo "# Selected signal range"

	awk 'NR == 1 {print "Highest:", $$7}
	     END {print "Lowest:", $$7}' "$$SELECTED"

	echo "# Calculating summit coordinates"

	awk 'BEGIN {OFS="\t"}
	     $$10 >= 0 {
	         summit = $$2 + $$10
	         print $$1,summit,summit+1,$$4,$$7
	     }' "$$SELECTED" > "$$SUMMITS"

	echo "# Extending summit coordinates"

	bedtools slop \
	    -i "$$SUMMITS" \
	    -g "$(SIZES)" \
	    -b "$(WINDOW)" \
	    > "$$BED"

	echo "# Extracting DNA sequences"

	bedtools getfasta \
	    -fi "$(FASTA)" \
	    -bed "$$BED" \
	    -fo "$$SEQUENCES"

	$(call RUN_MEMECHIP,$$SEQUENCES,$$OUT,$(CCUT))
endef

# ============================================================
# Exercise 1: Search for exact known motif
# ============================================================

ex1: prepare
	@echo "# Exercise 1: Search for known ddrC motif"

	echo "# Searching for motif: $(DDRC_MOTIF)"

	seqkit locate \
	    -p "$(DDRC_MOTIF)" \
	    "$(REF_GZ)" \
	    > "$(EXACT_TSV)"

	echo "# Motif locations"

	cat "$(EXACT_TSV)"

	echo "# Number of exact motif matches"

	awk 'END {print NR-1}' "$(EXACT_TSV)"

# ============================================================
# Exercise 2: Prepare known motif annotation for IGV
# ============================================================

ex2: ex1
	@echo "# Exercise 2: Creating motif GFF annotation"

	awk 'BEGIN {
	         FS=OFS="\t"
	         print "##gff-version 3"
	     }
	     NR > 1 {
	         print $$1,"SeqKit","binding_site", \
	               $$5,$$6,".",$$4,".", \
	               "ID=RDRM_" NR-1 ";Name=ddrC_RDRM"
	     }' "$(EXACT_TSV)" > "$(EXACT_GFF)"

	echo "# Exact motif annotation"

	cat "$(EXACT_GFF)"

# ============================================================
# Exercise 3: Intersect known motif with ChIP-Seq peaks
# ============================================================

ex3: ex2
	@echo "# Exercise 3: Intersect known motif with peaks"

	OUT="$(RESULTDIR)/ddrC_peak_overlap.tsv"

	printf "Replicate\tTotal_peaks\tOverlapping_peaks\n" \
	    > "$$OUT"

	for REP in $(REPLICATES)
	do
	    PEAKS="$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak"

	    TOTAL=$$(wc -l < "$$PEAKS")

	    echo "# DdrO replicate $$REP"

	    bedtools intersect \
	        -u \
	        -a "$$PEAKS" \
	        -b "$(EXACT_GFF)"

	    MATCHES=$$(bedtools intersect \
	        -u \
	        -a "$$PEAKS" \
	        -b "$(EXACT_GFF)" | wc -l)

	    printf "DdrO_rep%s\t%s\t%s\n" \
	        "$$REP" "$$TOTAL" "$$MATCHES" >> "$$OUT"
	done

	column -t -s $$'\t' "$$OUT"

# ============================================================
# Exercise 4: Extend peak boundaries
# ============================================================

ex4: ex3
	@echo "# Exercise 4: Extend peak boundaries"

	OUT="$(RESULTDIR)/ddrC_extended_overlap.tsv"

	printf "Replicate\tOriginal_overlap\tExtended_overlap\n" \
	    > "$$OUT"

	for REP in $(REPLICATES)
	do
	    PEAKS="$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak"

	    EXTENDED="$(MOTIFDIR)/DdrO_rep$${REP}_extended.bed"

	    echo "# Extending replicate $$REP peaks"

	    bedtools slop \
	        -g "$(SIZES)" \
	        -i "$$PEAKS" \
	        -b "$(PEAK_EXTENSION)" \
	        > "$$EXTENDED"

	    ORIGINAL=$$(bedtools intersect \
	        -u \
	        -a "$$PEAKS" \
	        -b "$(EXACT_GFF)" | wc -l)

	    MATCHES=$$(bedtools intersect \
	        -u \
	        -a "$$EXTENDED" \
	        -b "$(EXACT_GFF)" | wc -l)

	    printf "DdrO_rep%s\t%s\t%s\n" \
	        "$$REP" "$$ORIGINAL" "$$MATCHES" >> "$$OUT"
	done

	column -t -s $$'\t' "$$OUT"

# ============================================================
# Exercise 5: Search for degenerate motifs
# ============================================================

ex5: ex4
	@echo "# Exercise 5: Search for degenerate RDRM motifs"

	echo "# Searching for: $(RDRM_MOTIF)"

	seqkit locate \
	    -d \
	    -p "$(RDRM_MOTIF)" \
	    "$(REF_GZ)" \
	    > "$(DEGENERATE_TSV)"

	MATCH_COUNT=$$(awk 'END {print NR-1}' "$(DEGENERATE_TSV)")

	echo "# Genome-wide motif matches: $$MATCH_COUNT"

	awk 'BEGIN {
	         FS=OFS="\t"
	         print "##gff-version 3"
	     }
	     NR > 1 {
	         print $$1,"SeqKit","binding_site", \
	               $$5,$$6,".",$$4,".", \
	               "ID=RDRM_" NR-1 ";Name=RDRM_degenerate"
	     }' "$(DEGENERATE_TSV)" > "$(DEGENERATE_GFF)"

	OUT="$(RESULTDIR)/rdrm_degenerate_overlap.tsv"

	printf "Replicate\tTotal_peaks\tOriginal_overlap\tExtended_overlap\n" \
	    > "$$OUT"

	for REP in $(REPLICATES)
	do
	    PEAKS="$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak"

	    EXTENDED="$(MOTIFDIR)/DdrO_rep$${REP}_extended.bed"

	    TOTAL=$$(wc -l < "$$PEAKS")

	    if [[ "$$MATCH_COUNT" -eq 0 ]]; then
	        ORIGINAL=0
	        MATCHES=0
	    else
	        ORIGINAL=$$(bedtools intersect \
	            -u \
	            -a "$$PEAKS" \
	            -b "$(DEGENERATE_GFF)" | wc -l)

	        MATCHES=$$(bedtools intersect \
	            -u \
	            -a "$$EXTENDED" \
	            -b "$(DEGENERATE_GFF)" | wc -l)
	    fi

	    printf "DdrO_rep%s\t%s\t%s\t%s\n" \
	        "$$REP" "$$TOTAL" "$$ORIGINAL" "$$MATCHES" \
	        >> "$$OUT"
	done

	column -t -s $$'\t' "$$OUT"

# ============================================================
# Exercise 6: Baseline de novo motif discovery
#
# Replicate 1
# All peaks
# Summit window +/- 50 bp
# Discovery search length 100 bp
# ============================================================

ex6: prepare
	@echo "# Exercise 6: Baseline motif discovery"

	bedtools slop \
	    -i "$(PEAKDIR)/DdrO_rep1_summits.bed" \
	    -g "$(SIZES)" \
	    -b "$(BASE_WINDOW)" \
	    > "$(BASE_BED)"

	bedtools getfasta \
	    -fi "$(FASTA)" \
	    -bed "$(BASE_BED)" \
	    -fo "$(BASE_SEQUENCES)"

	$(call RUN_MEMECHIP,$(BASE_SEQUENCES),$(RESULTDIR)/memechip_rep1_baseline,$(CCUT))

# ============================================================
# Exercise 7.1: Summit window sensitivity
#
# Replicate 1
# All peaks
# Summit window +/- 150 bp
# Discovery search length 100 bp
# ============================================================

ex7_1: prepare
	@echo "# Exercise 7.1: Summit window sensitivity"

	bedtools slop \
	    -i "$(PEAKDIR)/DdrO_rep1_summits.bed" \
	    -g "$(SIZES)" \
	    -b "$(WINDOW)" \
	    > "$(WINDOW_BED)"

	bedtools getfasta \
	    -fi "$(FASTA)" \
	    -bed "$(WINDOW_BED)" \
	    -fo "$(WINDOW_SEQUENCES)"

	$(call RUN_MEMECHIP,$(WINDOW_SEQUENCES),$(RESULTDIR)/memechip_rep1_150bp,$(CCUT))

# ============================================================
# Exercise 7.2: Full-window discovery sensitivity
#
# Replicate 1
# All peaks
# Summit window +/- 150 bp
# Discovery search length 301 bp
# ============================================================

ex7_2: ex7_1
	@echo "# Exercise 7.2: Full-window motif discovery"

	$(call RUN_MEMECHIP,$(WINDOW_SEQUENCES),$(RESULTDIR)/memechip_rep1_150bp_full,$(FULL_CCUT))

	echo "# Verifying discovery search configuration"

	grep -E 'Starting (fasta-center|meme:|streme:)' \
	    "$(RESULTDIR)/memechip_rep1_150bp_full.log"

# ============================================================
# Exercise 8.1: High-scoring peak selection
#
# Selected production methodology
# ============================================================

ex8_1: prepare
	@echo "# Exercise 8.1: High-scoring peak selection"

	$(call TOP_DISCOVERY,1)

# ============================================================
# Exercise 8.2: Sequence complexity filtering
#
# Calculate nucleotide Shannon entropy across the central
# discovery region and retain complete passing sequences.
# ============================================================

ex8_2: ex8_1
	@echo "# Exercise 8.2: Sequence complexity filtering"

	INPUT="$(MOTIFDIR)/DdrO_rep1_top100_sequences.fa"

	printf "Sequence\tEntropy\tStatus\n" \
	    > "$(COMPLEX_REPORT)"

	seqkit fx2tab "$$INPUT" | \
	    awk -F '\t' \
	        -v threshold="$(ENTROPY)" \
	        -v width="$(CCUT)" \
	        -v report="$(COMPLEX_REPORT)" '
	    {
	        seq = toupper($$2)

	        start = int((length(seq)-width)/2)+1

	        central = substr(seq,start,width)

	        delete counts

	        total = 0
	        entropy = 0

	        for (i=1; i<=length(central); i++) {
	            base = substr(central,i,1)

	            if (base ~ /^[ACGT]$$/) {
	                counts[base]++
	                total++
	            }
	        }

	        for (base in counts) {
	            p = counts[base]/total
	            entropy -= p*log(p)/log(2)
	        }

	        if (entropy >= threshold && total == width) {
	            status = "PASS"
	            print ">" $$1
	            print seq
	        } else {
	            status = "FAIL"
	        }

	        printf "%s\t%.4f\t%s\n", \
	            $$1,entropy,status >> report
	    }' > "$(COMPLEX_SEQUENCES)"

	echo "# Complexity filtering results"

	awk 'NR > 1 {count[$$3]++}
	     END {
	         print "Retained:", count["PASS"]+0
	         print "Removed: ", count["FAIL"]+0
	     }' "$(COMPLEX_REPORT)"

	RETAINED=$$(grep -c '^>' "$(COMPLEX_SEQUENCES)" || true)

	if [[ "$$RETAINED" -lt "$(MIN_SEQUENCES)" ]]; then
	    echo "# ERROR: Too few sequences retained"
	    exit 1
	fi

	seqkit stats "$$INPUT" "$(COMPLEX_SEQUENCES)"

	$(call RUN_MEMECHIP,$(COMPLEX_SEQUENCES),$(RESULTDIR)/memechip_rep1_top100_complex,$(CCUT))

# ============================================================
# Exercise 9: Biological replicate validation
#
# Apply Exercise 8.1 methodology to replicates 2 and 3.
# Complexity filtering is not applied.
# ============================================================

ex9: ex8_1
	@echo "# Exercise 9: Biological replicate validation"

	for REPLICATE in $(VALIDATION_REPS)
	do
	    $(call TOP_DISCOVERY,$$REPLICATE)
	done

	echo
	echo "# Biological replicate comparison"

	for REP in $(REPLICATES)
	do
	    echo
	    echo "# DdrO replicate $$REP"

	    cat "$(RESULTDIR)/memechip_rep$${REP}_top100/summary.tsv"
	done

# ============================================================
# Exercise 10.1: Cross-replicate motif similarity
#
# Compare the first MEME motif from replicate 1 against
# the discovered MEME motifs from replicates 2 and 3.
#
# Small target database warnings are expected.
# ============================================================

ex10_1: ex9
	@echo "# Exercise 10.1: Cross-replicate motif similarity"

	for REP in $(VALIDATION_REPS)
	do
	    TARGET="$(RESULTDIR)/memechip_rep$${REP}_top100/meme_out/meme.txt"

	    OUT="$(RESULTDIR)/tomtom_rep1_vs_rep$${REP}"

	    echo "# Comparing replicate 1 against replicate $$REP"

	    tomtom \
	        -mi 1 \
	        -min-overlap "$(TOMTOM_OVERLAP)" \
	        -thresh "$(TOMTOM_Q)" \
	        -oc "$$OUT" \
	        "$(REFERENCE_MEME)" \
	        "$$TARGET" \
	        2>&1 | tee "$$OUT.log"

	    cat "$$OUT/tomtom.tsv"
	done

# ============================================================
# Exercise 10.2: Genome-wide motif evaluation using FIMO
#
# Scan genome using the top-ranked MEME motif from
# replicate 1.
#
# Evaluate associations with all ChIP-Seq peaks across
# the three biological replicates.
#
# Fold enrichment is descriptive, not a statistical test.
# ============================================================

ex10_2: ex8_1 background
	@echo "# Exercise 10.2: Genome-wide motif evaluation"

	MOTIF=$$(awk '$$1 == "MOTIF" && !found {
	    print $$2
	    found=1
	}' "$(REFERENCE_MEME)")

	if [[ -z "$$MOTIF" ]]; then
	    echo "# ERROR: No reference motif found"
	    exit 1
	fi

	echo "# Selected reference motif: $$MOTIF"

	fimo \
	    --motif "$$MOTIF" \
	    --bgfile "$(BACKGROUND)" \
	    --thresh "$(FIMO_P)" \
	    --oc "$(FIMO_OUT)" \
	    "$(REFERENCE_MEME)" \
	    "$(FASTA)" \
	    2>&1 | tee "$(FIMO_OUT).log"

	test -s "$(FIMO_OUT)/fimo.tsv"

	echo "# Converting motif occurrences to BED"

	awk 'BEGIN {FS=OFS="\t"}
	     NR > 1 && NF >= 9 && $$1 !~ /^#/ {
	         print $$3,$$4-1,$$5,$$1,0,$$6
	     }' "$(FIMO_OUT)/fimo.tsv" | \
	    sort -k1,1 -k2,2n > "$(FIMO_HITS)"

	GENOME_BP=$$(awk '{sum += $$2}
	    END {print sum}' "$(FAI)")

	TOTAL=$$(wc -l < "$(FIMO_HITS)")

	SIGNIFICANT=$$(awk -F '\t' \
	    -v threshold="$(FIMO_Q)" '
	    NR > 1 && NF >= 9 && $$1 !~ /^#/ &&
	    $$9 != "" && $$9 != "NA" && $$9 <= threshold {
	        n++
	    }
	    END {print n+0}
	' "$(FIMO_OUT)/fimo.tsv")

	echo "# Genome size: $$GENOME_BP bp"
	echo "# Genome-wide motif occurrences: $$TOTAL"
	echo "# Occurrences with q-value <= $(FIMO_Q): $$SIGNIFICANT"

	printf "Genome_bp\tGenome_hits\tFDR_hits\n" \
	    > "$(FIMO_COUNTS)"

	printf "%s\t%s\t%s\n" \
	    "$$GENOME_BP" "$$TOTAL" "$$SIGNIFICANT" \
	    >> "$(FIMO_COUNTS)"

	printf "Replicate\tPeaks\tPeaks_with_motif\tPeak_hit_pct\tGenome_hits\tHits_in_peaks\tHits_outside_peaks\tHit_pct_in_peaks\tGenome_pct_covered\tFold_enrichment\n" \
	    > "$(FIMO_SUMMARY)"

	for REP in $(REPLICATES)
	do
	    echo "# Evaluating biological replicate $$REP"

	    PEAKS="$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak"

	    MERGED="$(MOTIFDIR)/DdrO_rep$${REP}_merged_peaks.bed"

	    OVERLAP="$(MOTIFDIR)/RDRM_rep$${REP}_overlap.bed"

	    OUTSIDE="$(MOTIFDIR)/RDRM_rep$${REP}_outside.bed"

	    cut -f1-3 "$$PEAKS" | \
	        sort -k1,1 -k2,2n | \
	        bedtools merge -i - > "$$MERGED"

	    NPEAKS=$$(wc -l < "$$PEAKS")

	    if [[ "$$TOTAL" -eq 0 ]]; then
	        : > "$$OVERLAP"
	        : > "$$OUTSIDE"
	        PEAKS_WITH_MOTIF=0
	    else
	        bedtools intersect \
	            -a "$(FIMO_HITS)" \
	            -b "$$MERGED" \
	            -u > "$$OVERLAP"

	        bedtools intersect \
	            -a "$(FIMO_HITS)" \
	            -b "$$MERGED" \
	            -v > "$$OUTSIDE"

	        PEAKS_WITH_MOTIF=$$(bedtools intersect \
	            -a "$$PEAKS" \
	            -b "$(FIMO_HITS)" \
	            -u | wc -l)
	    fi

	    IN=$$(wc -l < "$$OVERLAP")

	    OUTSIDE_COUNT=$$(wc -l < "$$OUTSIDE")

	    COVERAGE=$$(awk '{sum += $$3-$$2}
	        END {print sum+0}' "$$MERGED")

	    if [[ $$((IN+OUTSIDE_COUNT)) -ne "$$TOTAL" ]]; then
	        echo "# ERROR: Motif occurrence count mismatch"
	        exit 1
	    fi

	    awk \
	        -v rep="$$REP" \
	        -v peaks="$$NPEAKS" \
	        -v peak_hits="$$PEAKS_WITH_MOTIF" \
	        -v total="$$TOTAL" \
	        -v inside="$$IN" \
	        -v outside="$$OUTSIDE_COUNT" \
	        -v coverage="$$COVERAGE" \
	        -v genome="$$GENOME_BP" '
	    BEGIN {
	        peak_pct = peaks ? 100*peak_hits/peaks : 0

	        hit_pct = total ? 100*inside/total : 0

	        genome_pct = 100*coverage/genome

	        fold = (total && genome_pct) \
	            ? sprintf("%.2f",hit_pct/genome_pct) : "NA"

	        printf "%s\t%d\t%d\t%.2f\t%d\t%d\t%d\t%.2f\t%.2f\t%s\n",
	            rep,peaks,peak_hits,peak_pct,total,
	            inside,outside,hit_pct,genome_pct,fold
	    }' >> "$(FIMO_SUMMARY)"
	done

	echo
	echo "# Genome-wide motif evaluation"

	column -t -s $$'\t' "$(FIMO_SUMMARY)"

# ============================================================
# Exercise 10.3a: Published RDRM reference sequences
#
# Source: Table 2, Cells 2021, 10(10), 2536
# DOI: 10.3390/cells10102536
#
# Sequences retained from the experimental scratchpad.
# ============================================================

ex10_3a: prepare
	@echo "# Exercise 10.3a: Published reference sequences"

	if [[ ! -s "$(PUBLISHED_FASTA)" ]]; then
	cat > "$(PUBLISHED_FASTA)" <<'EOF'
	>ddrC_DR0003
	GTTATGTCAAAAACATAATC
	>ddrB_DR0070
	TGTTATGTTATTTACGTAAG
	>ssb_DR0100
	TTTTATGTCATTGACATAAT
	>ddrD_DR0326
	ATTCTGCTAAAAACAGAATA
	>ddrA_DR0423_site1
	ATTCTGTTCTAAACTAAAT
	>ddrA_DR0423_site2
	TTTATGTCTTGACCGTAAT
	>ruvB_DR0596
	ATTTCGCAAATAGCGTAAT
	>gyrB_DR0906
	ATTCTGTAAGAGACGTAAT
	>mutS_DR1039
	GTTTCGCTCAGAACGTAAA
	>recG_DRO_1894
	GTTACGCTGTGAGCGAAAT
	>helD_DR1572
	TTTATGTCTCTGGCAGAAC
	>recD_DR1902
	ATTACGCTGATGACATAAT
	>gyrA_DR1913
	ATTACGTGATTAACATAAT
	>ligA_DR2069
	ATTCTGCCCTGAACCGAAC
	>uvrB_DR2275
	CTTACGCTGTGGGCGTAAA
	>cinA_DR2338
	GTTATGCTGCTAGCAGAAA
	>pprA_DRA0346
	AATCTGTTCAGGGCATAAT
	>ddrO_DR2574
	ATTCTGTATTGACCGTAGC
	>hflX_DR0139
	GTTCTGTCCGGGGCGAAAC
	>leuS_DR2174
	CATATGTCATGAGCATAAC
	>DR2255_site1
	AATACGCTAGGGGCGTAAA
	>DR2255_site2
	ATTCCGGTAAAGACAGAAT
	>ddrN_DR2441
	AATTTGTTATTTGCGAACT
	>DR0217
	ATTACGCCAAAGACGTGTT
	>DR0561
	GTTCAGGAAAAAACATAAC
	>DR1297
	GTTACGCTCCTAAACAAAT
	>tkt_DR2256_site1
	TTTACGCCCCTAGCGTATT
	>tkt_DR2256_site2
	ATTCTGTCTTTACCGGAAT
	>DRA0275
	ATGTGACAAAGAGCGTAT
	>ddrF_DR0219
	TGTTATGTTATATACGTAAA
	>DR0685
	TCTTATGTTCTGAACGCTTT
	>DR1143
	GTTATGTTTTAAGCGTAAA
	>DR1571
	GTTCTGCCAGAGACATAAA
	>DR2173
	GTTATGCTCATGACATATG
	>DRA0165
	GGTTATGCTATTTACATAAC
	>DRC0023
	CTTTGTTCTGTTAGCCTAAC
	>DRC0017
	TAGTATGCTTCTGGCGTAGT
	>DR1296_DRC0033
	AATATGTAAATAGCATAGT
	EOF
	fi

	echo "# Reference source: Table 2, Cells 2021, 10, 2536."
	echo "# Original 38-sequence reference was checked against Table 2; recheck if edited."
	echo "# Published reference sequence statistics"

	seqkit stats "$(PUBLISHED_FASTA)"

	COUNT=$$(grep -c '^>' "$(PUBLISHED_FASTA)")

	echo "# Expected sequences: $(PUBLISHED_COUNT)"
	echo "# Observed sequences: $$COUNT"

	if [[ "$$COUNT" -ne "$(PUBLISHED_COUNT)" ]]; then
	    echo "# ERROR: Unexpected reference sequence count"
	    exit 1
	fi

# ============================================================
# Exercise 10.3b: Reconstruct published RDRM
#
# Reconstruct a single nucleotide probability matrix
# from the published reference sequences.
# ============================================================

ex10_3b: ex10_3a background
	@echo "# Exercise 10.3b: Reconstruct published RDRM"

	meme "$(PUBLISHED_FASTA)" \
	    -dna \
	    -mod "$(PUBLISHED_MODEL)" \
	    -nmotifs "$(PUBLISHED_NMOTIFS)" \
	    -minw "$(PUBLISHED_MINW)" \
	    -maxw "$(PUBLISHED_MAXW)" \
	    -bfile "$(BACKGROUND)" \
	    -revcomp \
	    -seed 0 \
	    -oc "$(PUBLISHED_OUT)" \
	    -nostatus \
	    2>&1 | tee "$(PUBLISHED_OUT).log"

	test -s "$(PUBLISHED_MEME)"

	echo "# Reconstructed published motif"

	grep -E '^MOTIF|^letter-probability matrix:' \
	    "$(PUBLISHED_MEME)"

# ============================================================
# Exercise 10.3c: Published motif validation using Tomtom
#
# Compare the first discovered MEME motif from each
# biological replicate with reconstructed published RDRM.
#
# Small target database warnings are expected.
# ============================================================

ex10_3c: ex9 ex10_3b
	@echo "# Exercise 10.3c: Published RDRM validation"

	for REP in $(REPLICATES)
	do
	    QUERY="$(RESULTDIR)/memechip_rep$${REP}_top100/meme_out/meme.txt"

	    OUT="$(RESULTDIR)/tomtom_rep$${REP}_vs_published"

	    echo
	    echo "# Replicate $$REP versus published RDRM"

	    tomtom \
	        -mi 1 \
	        -min-overlap "$(TOMTOM_OVERLAP)" \
	        -thresh "$(TOMTOM_Q)" \
	        -oc "$$OUT" \
	        "$$QUERY" \
	        "$(PUBLISHED_MEME)" \
	        2>&1 | tee "$$OUT.log"

	    cat "$$OUT/tomtom.tsv"
	done

# ============================================================
# Sensitivity testing workflow
# ============================================================

sensitivity: ex6 ex7_1 ex7_2 ex8_1 ex8_2
	@echo
	echo "# Sensitivity testing completed"

# ============================================================
# Selected production workflow
#
# Excludes the exploratory window and complexity tests.
# Intended for eventual integrated capstone workflow.
# ============================================================

motif: ex5 ex9 ex10_1 ex10_2 ex10_3c
	@echo
	echo "===================================================="
	echo "Selected motif analysis workflow completed"
	echo "===================================================="
	echo
	echo "Use make results to display findings."
	echo "Use make view to open HTML reports (optional)."
	echo "Use make igv to visualize genomic tracks."

# ============================================================
# Complete experimental workflow
# ============================================================

production: motif

igv_ready:
	@command -v nc >/dev/null
	test -s "$(IGV_SESSION)" || { echo "# ERROR: Saved IGV session not found: $(IGV_SESSION)"; exit 1; }
	nc -z -w 3 "$(IGV_HOST)" "$(IGV_PORT)" || { echo "# ERROR: Start IGV and enable command port $(IGV_PORT)"; exit 1; }
	echo "# IGV session and command port ready"

all: igv_ready data sensitivity motif igv igv_snapshot results
	@echo
	echo "===================================================="
	echo "DdrO ChIP-Seq and motif workflow completed successfully"
	echo "===================================================="
	echo "All stages completed, including IGV session restoration and snapshot."
	echo "Report: $(REPORT)"
	echo "Figures: $(LOGO_FIGURE), $(ENRICHMENT_FIGURE), $(IGV_FIGURE)"
	echo "Optional: make view"

# ============================================================
# Generate figures and consolidated text report from existing data.
# No ChIP-Seq or motif discovery is rerun by these targets.
# ============================================================

plots:
	@mkdir -p "$(RESULTDIR)"
	MPLBACKEND=Agg "$(PYTHON)" "$(LOGO_SCRIPT)"
	MPLBACKEND=Agg "$(PYTHON)" "$(ENRICHMENT_SCRIPT)"
	test -s "$(LOGO_FIGURE)"
	test -s "$(ENRICHMENT_FIGURE)"

results: plots
	@$(MAKE) --no-print-directory -s -f "$(SELF)" report_text | tee "$(REPORT).tmp"
	mv "$(REPORT).tmp" "$(REPORT)"
	echo "# Saved consolidated report: $(REPORT)"

report_text:
	@echo
	echo "===================================================="
	echo "DdrO Motif Analysis Results"
	echo "===================================================="

	for FILE in \
	    "$(RESULTDIR)/ddrC_peak_overlap.tsv" \
	    "$(RESULTDIR)/ddrC_extended_overlap.tsv" \
	    "$(RESULTDIR)/rdrm_degenerate_overlap.tsv"
	do
	    echo
	    echo "# $$FILE"

	    if [[ -f "$$FILE" ]]; then
	        column -t -s $$'\t' "$$FILE"
	    else
	        echo "# Not yet generated"
	    fi
	done

	echo
	echo "===================================================="
	echo "Sensitivity Testing"
	echo "===================================================="

	for EXPERIMENT in \
	    baseline \
	    150bp \
	    150bp_full \
	    top100 \
	    top100_complex
	do
	    FILE="$(RESULTDIR)/memechip_rep1_$${EXPERIMENT}/summary.tsv"

	    echo
	    echo "# $$EXPERIMENT"

	    if [[ -f "$$FILE" ]]; then
	        awk -F '\t' \
	            'BEGIN {OFS="\t"}
	             NF >= 9 && $$1 !~ /^#/ {
	                 print $$2,$$4,$$5,$$6,$$7,$$8,$$9
	             }' "$$FILE" | column -t -s $$'\t'
	    else
	        echo "# Not yet generated"
	    fi
	done

	if [[ -f "$(COMPLEX_REPORT)" ]]; then
	    echo
	    echo "# Sequence complexity filtering"

	    awk 'NR > 1 {count[$$3]++}
	         END {
	             print "Retained:", count["PASS"]+0
	             print "Removed: ", count["FAIL"]+0
	         }' "$(COMPLEX_REPORT)"
	fi

	echo
	echo "===================================================="
	echo "Biological Replicate Validation"
	echo "===================================================="

	printf "Replicate\tConsensus\tWidth\tSites\tE-value\n"

	for REP in $(REPLICATES)
	do
	    FILE="$(RESULTDIR)/memechip_rep$${REP}_top100/summary.tsv"

	    if [[ -f "$$FILE" ]]; then
	        awk -F '\t' -v rep="$$REP" '
	            BEGIN {OFS="\t"}
	            $$2 == "MEME" && $$4 == "MEME-1" {
	                print rep,$$5,$$6,$$7,$$8
	            }' "$$FILE"
	    else
	        echo "# Replicate $$REP not yet generated"
	    fi
	done

	echo
	echo "===================================================="
	echo "Cross-Replicate Motif Similarity"
	echo "===================================================="

	for REP in $(VALIDATION_REPS)
	do
	    FILE="$(RESULTDIR)/tomtom_rep1_vs_rep$${REP}/tomtom.tsv"

	    echo
	    echo "# Replicate 1 versus replicate $$REP"

	    if [[ -f "$$FILE" ]]; then
	        awk 'NF && $$1 !~ /^#/' "$$FILE" | \
	            column -t -s $$'\t'
	    else
	        echo "# Not yet generated"
	    fi
	done

	echo
	echo "===================================================="
	echo "Genome-Wide Motif Evaluation"
	echo "===================================================="

	if [[ -f "$(FIMO_COUNTS)" ]]; then
	    column -t -s $$'\t' "$(FIMO_COUNTS)"
	fi

	if [[ -f "$(FIMO_SUMMARY)" ]]; then
	    column -t -s $$'\t' "$(FIMO_SUMMARY)"
	else
	    echo "# Not yet generated"
	fi

	echo
	echo "===================================================="
	echo "Published RDRM Reconstruction"
	echo "===================================================="

	if [[ -f "$(PUBLISHED_MEME)" ]]; then
	    grep -E '^MOTIF|^letter-probability matrix:' \
	        "$(PUBLISHED_MEME)"
	else
	    echo "# Not yet generated"
	fi

	echo
	echo "===================================================="
	echo "Validation Against Published RDRM"
	echo "===================================================="

	for REP in $(REPLICATES)
	do
	    FILE="$(RESULTDIR)/tomtom_rep$${REP}_vs_published/tomtom.tsv"

	    echo
	    echo "# Replicate $$REP versus published RDRM"

	    if [[ -f "$$FILE" ]]; then
	        awk 'NF && $$1 !~ /^#/' "$$FILE" | \
	            column -t -s $$'\t'
	    else
	        echo "# Not yet generated"
	    fi
	done

	echo
	echo "# Scientific cautions:"
	echo "# Tomtom target databases are small."
	echo "# FIMO hits are computational predictions."
	echo "# Fold enrichment is descriptive."
	echo "# Original 38 reference sequences matched Table 2 (730 nt); recheck if edited."
	echo "# Reference comparison uses data from the same published study."
	echo "# FIMO enrichment uses the replicate 1 discovery motif."
	echo "# Sequence logos use uniform nucleotide background information content."
	echo
	echo "===================================================="
	echo "Figure Inventory"
	echo "===================================================="
	for FILE in "$(LOGO_FIGURE)" "$(ENRICHMENT_FIGURE)" "$(IGV_FIGURE)"; do
	    if [[ -s "$$FILE" ]]; then
	        echo "# Available: $$FILE"
	    else
	        echo "# Not yet generated: $$FILE"
	    fi
	done
	echo

# ============================================================
# IGV visualization
#
# IGV must already be running with port 60151 enabled.
# No computational experiments are rerun.
# ============================================================

igv:
	@echo "# Preparing IGV visualization"

	command -v nc >/dev/null

	if [[ -s "$(IGV_SESSION)" ]]; then
	    echo "# Restoring saved IGV session: $(IGV_SESSION)"
	    printf 'load %s\n' "$$(realpath "$(IGV_SESSION)")" | nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	    sleep "$(IGV_RENDER_WAIT)"
	    echo "# Saved IGV session restored; inspect tracks if needed"
	    exit 0
	fi

	echo "# Saved session not found; loading original tracks"
	test -s "$(REF_GZ)"
	test -s "$(GFF)"

	for REP in $(REPLICATES)
	do
	    test -s "$(BWDIR)/DdrO_rep$${REP}.bw"
	done

	test -s "$(BWDIR)/Input_rep1.bw"

	if [[ ! -f "$(EXACT_GFF)" ]]; then
	    echo "# ERROR: Run make ex2 or make motif first"
	    exit 1
	fi

	DIR="$$(pwd)"

	echo "# Resetting IGV"

	echo "new" | nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"

	echo "# Loading reference genome"

	echo "genome $$DIR/$(REF_GZ)" | \
	    nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"

	echo "# Loading genome annotation"

	echo "load $$DIR/$(GFF)" | \
	    nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"

	echo "# Loading ChIP-Seq and Input coverage"

	for FILE in "$(BWDIR)"/*.bw
	do
	    echo "load $$DIR/$$FILE" | \
	        nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	done

	echo "# Loading ChIP-Seq peaks"

	for REP in $(REPLICATES)
	do
	    echo "load $$DIR/$(PEAKDIR)/DdrO_rep$${REP}_peaks.narrowPeak" | \
	        nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	done

	echo "# Loading known ddrC motif"

	echo "load $$DIR/$(EXACT_GFF)" | \
	    nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"

	if [[ -s "$(FIMO_HITS)" ]]; then
	    echo "# Loading genome-wide FIMO motifs"

	    echo "load $$DIR/$(FIMO_HITS)" | \
	        nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	fi

	echo "# Navigating to the ddrC region"

	echo "goto $(IGV_REGION)" | \
	    nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"

	echo "# IGV visualization completed"

# Save the currently displayed IGV view without changing its settings.
# IGV must be running; inspect the view first with make igv.
igv_snapshot:
	@command -v nc >/dev/null
	mkdir -p "$(RESULTDIR)"
	printf 'snapshotDirectory %s\n' "$$(realpath "$(RESULTDIR)")" | nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	rm -f "$(IGV_FIGURE)"
	printf 'snapshot %s\n' "$$(basename "$(IGV_FIGURE)")" | nc -q 1 "$(IGV_HOST)" "$(IGV_PORT)"
	for ((WAITED=0; WAITED<$(IGV_SNAPSHOT_TIMEOUT); WAITED++)); do
	    [[ -s "$(IGV_FIGURE)" ]] && break
	    sleep 1
	done
	test -s "$(IGV_FIGURE)"
	echo "# IGV figure available: $(IGV_FIGURE)"

# ============================================================
# Open final HTML reports
#
# Firefox output is redirected to avoid GTK messages
# interfering with the command prompt.
# ============================================================

view:
	@echo "# Opening motif analysis reports"

	command -v "$(BROWSER)" >/dev/null

	REPORTS=()

	for REP in $(REPLICATES)
	do
	    FILE="$(RESULTDIR)/memechip_rep$${REP}_top100/meme-chip.html"

	    if [[ -f "$$FILE" ]]; then
	        REPORTS+=("$$FILE")
	    fi

	    FILE="$(RESULTDIR)/tomtom_rep$${REP}_vs_published/tomtom.html"

	    if [[ -f "$$FILE" ]]; then
	        REPORTS+=("$$FILE")
	    fi
	done

	for REP in $(VALIDATION_REPS)
	do
	    FILE="$(RESULTDIR)/tomtom_rep1_vs_rep$${REP}/tomtom.html"

	    if [[ -f "$$FILE" ]]; then
	        REPORTS+=("$$FILE")
	    fi
	done

	for FILE in \
	    "$(PUBLISHED_OUT)/meme.html" \
	    "$(FIMO_OUT)/fimo.html"
	do
	    if [[ -f "$$FILE" ]]; then
	        REPORTS+=("$$FILE")
	    fi
	done

	if [[ "$${#REPORTS[@]}" -eq 0 ]]; then
	    echo "# ERROR: No HTML reports found"
	    echo "# Run make motif first"
	    exit 1
	fi

	"$(BROWSER)" "$${REPORTS[@]}" \
	    >/dev/null 2>&1 &

	echo "# HTML reports opened"

# ============================================================
# Clean reproducible outputs
#
# Preserves:
#   Original reference genome and indexes
#   Genome annotations
#   Original ChIP-Seq peaks and summits
#   BigWig coverage files
#   Published RDRM reference sequences
#   Scratchpad
#   README
#   Archived Makefiles
#   Diagnostic results
#   Manually captured screenshots
#
# Only explicitly identified analysis outputs are removed.
# ============================================================

clean_motif:
	@echo "# Removing generated motif analysis outputs"

	rm -f \
	    motifs/ddrC_exact.tsv \
	    motifs/ddrC_exact.gff \
	    motifs/rdrm_degenerate.tsv \
	    motifs/rdrm_degenerate.gff \
	    motifs/genome.sizes \
	    motifs/genome.background \
	    motifs/RDRM_genome.bed \
	    motifs/DdrO_rep1_summits_extended.bed \
	    motifs/DdrO_rep1_sequences.fa \
	    motifs/DdrO_rep1_summits_150bp.bed \
	    motifs/DdrO_rep1_sequences_150bp.fa \
	    motifs/DdrO_rep1_top100_complex.fa

	for REP in 1 2 3
	do
	    rm -f \
	        "motifs/DdrO_rep$${REP}_extended.bed" \
	        "motifs/DdrO_rep$${REP}_merged_peaks.bed" \
	        "motifs/DdrO_rep$${REP}_top100.narrowPeak" \
	        "motifs/DdrO_rep$${REP}_top100_summits.bed" \
	        "motifs/DdrO_rep$${REP}_top100_150bp.bed" \
	        "motifs/DdrO_rep$${REP}_top100_sequences.fa" \
	        "motifs/RDRM_rep$${REP}_overlap.bed" \
	        "motifs/RDRM_rep$${REP}_outside.bed"

	    rm -rf \
	        "results/memechip_rep$${REP}_top100" \
	        "results/tomtom_rep$${REP}_vs_published"

	    rm -f \
	        "results/memechip_rep$${REP}_top100.log" \
	        "results/tomtom_rep$${REP}_vs_published.log"
	done

	for REP in 2 3
	do
	    rm -rf "results/tomtom_rep1_vs_rep$${REP}"

	    rm -f "results/tomtom_rep1_vs_rep$${REP}.log"
	done

	rm -rf \
	    results/memechip_rep1_baseline \
	    results/memechip_rep1_150bp \
	    results/memechip_rep1_150bp_full \
	    results/memechip_rep1_top100_complex \
	    results/meme_published_rdrm \
	    results/fimo_genome

	rm -f \
	    results/ddrC_peak_overlap.tsv \
	    results/ddrC_extended_overlap.tsv \
	    results/rdrm_degenerate_overlap.tsv \
	    results/DdrO_rep1_complexity.tsv \
	    results/memechip_rep1_baseline.log \
	    results/memechip_rep1_150bp.log \
	    results/memechip_rep1_150bp_full.log \
	    results/memechip_rep1_top100_complex.log \
	    results/meme_published_rdrm.log \
	    results/fimo_genome.log \
	    results/fimo_genome_counts.tsv \
	    results/fimo_genome_evaluation.tsv \
	    "$(LOGO_FIGURE)" "$(ENRICHMENT_FIGURE)" "$(REPORT)" "$(REPORT).tmp"

	echo
	echo "# Cleanup completed"
	echo "# Original ChIP-Seq inputs preserved by clean_motif"
	echo "# Published RDRM reference sequences preserved"
	echo "# Scratchpad, screenshots and diagnostics preserved"

# ============================================================
# End of original motif recipes
# ============================================================
# Remove derived base data, not downloaded FASTQ, compressed FASTA or GenBank.
clean: clean_motif
	@echo "# Removing derived ChIP-Seq outputs"
	for SAMPLE in DdrO_rep1 DdrO_rep2 DdrO_rep3 Input_rep1; do
	    rm -f "bam/$$SAMPLE.bam" "bam/$$SAMPLE.bam.bai" "bw/$$SAMPLE.bw"
	done
	for REP in $(REPLICATES); do
	    rm -f "peaks/DdrO_rep$${REP}_peaks.narrowPeak" \
	        "peaks/DdrO_rep$${REP}_summits.bed" \
	        "peaks/DdrO_rep$${REP}_peaks.xls"
	done
	rm -f $(BWA_INDEXES) "$(REF_GZ).fai" "$(REF_GZ).gzi" \
	    "$(FASTA)" "$(FAI)" "$(GFF)" "$(GFF).tbi" "gff/$(NAME).gff3"
	echo "# Downloaded source data and manual files preserved"