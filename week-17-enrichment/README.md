# Applied Bioinformatics 2026
## Assignment 17 - Enrichment

## Introduction: Extending the *Deinococcus radiodurans* ChIP-Seq Analysis with RNA-Seq

The RNA-Seq exercise extends the previous ChIP-Seq analysis of *Deinococcus radiodurans* by moving from the question **“Where does the transcriptional regulator DdrO bind to the genome?”** to the complementary question **“How does gene expression change when DdrO regulation changes?”** Both exercises use data from the same study and BioProject, allowing the two genomic approaches to be interpreted together. ChIP-Seq provides a physical map of protein–DNA interactions, whereas RNA-Seq measures the transcriptional consequences of those regulatory interactions. Together, they provide a more complete view of the Radiation and Desiccation Response (RDR) regulon controlled by DdrO.

### Biological Background: *Deinococcus radiodurans*

*Deinococcus radiodurans* is an extremophilic bacterium best known for its exceptional resistance to ionizing radiation, desiccation, oxidative stress, and other conditions that cause extensive DNA damage. Rather than simply preventing DNA damage, *D. radiodurans* possesses highly effective systems for repairing damaged DNA and restoring cellular function after severe stress. These properties have made the organism an important model for understanding DNA repair, stress-response regulation, survival under extreme environmental conditions, and questions relevant to astrobiology.

A major regulatory system involved in this response consists of the proteins **DdrO** and **IrrE**. Under normal growth conditions, DdrO acts as a transcriptional repressor and binds regulatory sequences associated with genes in the Radiation and Desiccation Response regulon. When cells experience severe DNA damage or other genotoxic stress, the IrrE metalloprotease cleaves DdrO. Loss of functional DdrO removes repression and allows stress-response genes to be expressed.

The regulatory model can be summarized as:

~~~text
Normal conditions

DdrO
  |
  v
binds regulatory DNA
  |
  v
represses RDR genes


DNA damage / stress

IrrE activated
  |
  v
DdrO cleaved
  |
  v
repression released
  |
  v
RDR genes expressed
  |
  v
DNA repair and stress response
~~~

This relationship makes DdrO especially suitable for an integrated ChIP-Seq and RNA-Seq study. ChIP-Seq can identify genomic regions physically occupied by DdrO, while RNA-Seq can determine which genes change expression when DdrO regulation is altered.

### The Reference Study

The exercises are based on the study **“Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium *Deinococcus radiodurans* by Integrative Genomic Analyses.”** The investigators combined genome sequencing, ChIP-Seq, RNA-Seq, and regulatory-motif analysis to produce a more complete map of the DdrO regulon.

An important aspect of the study was that the investigators resequenced their laboratory strain of *D. radiodurans* R1 ATCC 13939 so that ChIP-Seq and RNA-Seq reads could be aligned against an accurate reference corresponding to the experimental organism. The complete genome sequence and annotation were deposited in GenBank under accessions:

~~~text
CP068791
CP068792
CP068793
CP068794
~~~

The high-throughput ChIP-Seq and RNA-Seq datasets were deposited in GEO as **GSE175875** and are associated with **NCBI BioProject PRJNA734175**.

### BioProject PRJNA734175

BioProject **PRJNA734175** contains both the ChIP-Seq and RNA-Seq sequencing runs used in the study. This is particularly useful for the course exercises because both analyses can be performed using data generated from the same biological investigation and interpreted within the same regulatory framework.

The major datasets used in our exercises are summarized below.

| Experiment | SRA Run | Sample | Role in Experiment |
|---|---|---|---|
| ChIP-Seq | `SRR14698470` | `IP-GY18220-rep1` | DdrO immunoprecipitation replicate 1 |
| ChIP-Seq | `SRR14698471` | `IP-GY18220-rep2` | DdrO immunoprecipitation replicate 2 |
| ChIP-Seq | `SRR14698472` | `IP-GY18220-rep3` | DdrO immunoprecipitation replicate 3 |
| ChIP-Seq | `SRR14698473` | `INPUT-GY18220-rep1` | Input genomic DNA control |
| ChIP-Seq | `SRR14698474` | `MOCK-GY9613-rep1` | Mock immunoprecipitation control |
| RNA-Seq | `SRR14698443` | `17370_8H-rep1` | 17370 condition, 8 h, replicate 1 |
| RNA-Seq | `SRR14698444` | `17370_8H-rep2` | 17370 condition, 8 h, replicate 2 |
| RNA-Seq | `SRR14698445` | `17370_8H-rep3` | 17370 condition, 8 h, replicate 3 |
| RNA-Seq | `SRR14698461` | `17357_8H-rep1` | 17357 condition, 8 h, replicate 1 |
| RNA-Seq | `SRR14698462` | `17357_8H-rep2` | 17357 condition, 8 h, replicate 2 |
| RNA-Seq | `SRR14698463` | `17357_8H-rep3` | 17357 condition, 8 h, replicate 3 |

The complete RNA-Seq experiment was considerably larger than the six runs selected for this exercise. The original study analyzed **36 RNA-Seq samples**, representing two experimental conditions, six time points, and three biological replicates per condition and time point:

~~~text
2 conditions
    x
6 time points
    x
3 biological replicates
    =
36 RNA-Seq samples
~~~

The time points examined in the study were:

~~~text
1 h
4 h
6 h
8 h
16 h
24 h
~~~

The authors used these measurements to follow changes in gene expression over time after alteration of DdrO regulation.

### Previous ChIP-Seq Exercise

The ChIP-Seq exercise addressed the first part of the regulatory question:

> **Where does DdrO physically interact with the *D. radiodurans* genome?**

The ChIP procedure enriches DNA fragments that were physically associated with DdrO. After sequencing, the ChIP reads were aligned to the *D. radiodurans* reference genome and compared with control DNA. Regions containing substantially more ChIP fragments than background appear as localized enrichment peaks.

The computational workflow was approximately:

~~~text
DdrO-associated DNA
        |
        v
    ChIP-Seq
        |
        v
      FASTQ
        |
        v
     alignment
        |
        v
       BAM
        |
        +----------------------+
        |                      |
        v                      v
    BigWig                  MACS3
   coverage                   |
        |                     v
        |                peak regions
        |                      |
        +----------+-----------+
                   |
                   v
                  IGV
~~~

The ChIP-Seq exercise demonstrated several important principles:

- DdrO binding produces **localized enrichment** rather than uniform coverage across the genome.
- The Input control provides a measure of background genomic DNA and allows true ChIP enrichment to be distinguished from ordinary sequencing coverage.
- MACS3 converts the enrichment pattern in the aligned reads into candidate **binding peaks**.
- BigWig files provide an efficient representation of genomic coverage for visualization.
- IGV allows the ChIP signal, Input signal, genome annotation, and MACS3 peak calls to be inspected together.
- The resulting peaks represent candidate locations where DdrO interacts with DNA and may regulate nearby genes.

In our classroom analysis, DdrO ChIP coverage showed discrete regions of enrichment relative to the Input control, and MACS3 identified candidate binding regions that could be visualized directly in IGV. Loading the MACS3 peak files together with the ChIP and Input tracks demonstrated the characteristic ChIP-Seq pattern: relatively narrow regions of elevated signal rather than broad transcriptional coverage.

The ChIP-Seq exercise therefore answered:

~~~text
Where is DdrO binding?

          ↓

candidate regulatory DNA sites
~~~

However, ChIP-Seq alone cannot tell us whether a nearby gene is actually being expressed differently. A transcription factor may bind near a gene, but determining the functional consequence of that interaction requires a measurement of transcription. This leads directly to the RNA-Seq exercise.

### Extending the Analysis with RNA-Seq

RNA-Seq examines RNA molecules produced by the cells rather than protein-bound genomic DNA. Cellular RNA is converted to cDNA, sequenced, and aligned to the genome. The number of fragments associated with an annotated gene provides a measure of its transcriptional activity.

The conceptual workflow is:

~~~text
Cellular RNA
     |
     v
    cDNA
     |
     v
   RNA-Seq
     |
     v
    FASTQ
     |
     v
   HISAT2
     |
     v
     BAM
     |
     +-----------------------+
     |                       |
     v                       v
 bamCoverage             featureCounts
     |                       |
     v                       v
  BigWig                gene counts
     |                       |
     +-----------+-----------+
                 |
                 v
         count matrix + IGV
~~~

The RNA-Seq exercise therefore asks a different but complementary question:

~~~text
ChIP-Seq
"Where does DdrO bind?"
        |
        v
regulatory DNA sites


RNA-Seq
"Which genes are being transcribed,
and how strongly?"
        |
        v
gene-expression patterns
~~~

When the results are combined, an especially interesting gene is one for which:

~~~text
DdrO binds near the gene
          +
the gene changes expression
          |
          v
strong evidence of direct DdrO regulation
~~~

This integrative reasoning was central to the original study. The authors combined ChIP-Seq binding evidence, RNA-Seq expression evidence, and the presence of the Radiation and Desiccation Response Motif (RDRM) to identify high-confidence members of the DdrO regulon.

### Selection of the 8-Hour RNA-Seq Samples

For the course exercise, analyzing all 36 RNA-Seq samples was unnecessary for learning the genome-based RNA-Seq workflow. Instead, a single time point was selected while preserving the most important experimental feature: **three biological replicates for each of two conditions**.

The **8-hour time point** was selected because it lies in the middle of the experimental time series:

~~~text
1 h ---- 4 h ---- 6 h ---- 8 h ---- 16 h ---- 24 h
                            ^
                            |
                    selected time point
~~~

This makes 8 h useful for several reasons.

First, it is well beyond the earliest measurements, allowing the transcriptional response associated with altered DdrO regulation to become established.

Second, 8 h avoids reducing the exercise to an extremely early response while also avoiding the latest 16- and 24-hour measurements, where increasingly indirect or downstream cellular effects could complicate interpretation.

Third, choosing one time point allows the computational exercise to focus on the essential RNA-Seq concepts:

- biological replication,
- paired-end RNA-Seq alignment,
- genome-based counting,
- strandedness,
- construction of a gene-count matrix,
- comparison of conditions, and
- visual confirmation of expression patterns in IGV.

The 8 h subset therefore provides a manageable six-sample experiment while remaining directly connected to the biological design of the published study.

### RNA-Seq Design File

The six selected runs were organized in `design.csv`:

~~~csv
run_accession,sample_alias,condition,timepoint
SRR14698443,17370_8H-rep1,17370,8H
SRR14698444,17370_8H-rep2,17370,8H
SRR14698445,17370_8H-rep3,17370,8H
SRR14698461,17357_8H-rep1,17357,8H
SRR14698462,17357_8H-rep2,17357,8H
SRR14698463,17357_8H-rep3,17357,8H
~~~

The columns have specific roles in the workflow:

| Column | Purpose |
|---|---|
| `run_accession` | Identifies the SRA sequencing run to download |
| `sample_alias` | Provides a readable name used for BAM, BigWig, and count files |
| `condition` | Identifies the experimental group |
| `timepoint` | Records the selected time point from the original time series |

The design produces a balanced experiment:

~~~text
17370 at 8 h
    |
    +-- replicate 1
    +-- replicate 2
    +-- replicate 3


17357 at 8 h
    |
    +-- replicate 1
    +-- replicate 2
    +-- replicate 3
~~~

Biological replication is important because a difference observed in only one sample could reflect technical variation or biological noise. A pattern repeated across all three replicates provides much stronger evidence that the difference reflects the experimental condition.

The design file also allows the Makefile to automate the batch analysis using the same workflow for every sample rather than writing separate commands for each run.

### Relationship Between the Two Exercises

The ChIP-Seq and RNA-Seq exercises use many of the same computational concepts but answer different biological questions.

| Feature | ChIP-Seq Exercise | RNA-Seq Exercise |
|---|---|---|
| Biological measurement | Protein–DNA interaction | Gene transcription |
| Main protein studied | DdrO | DdrO effects inferred through gene expression |
| Reference | *D. radiodurans* genome | Same genome |
| Raw data | Sequenced ChIP DNA | Sequenced cDNA derived from RNA |
| Alignment product | BAM | BAM |
| Coverage visualization | BigWig | BigWig |
| Main quantitative analysis | MACS3 peak calling | featureCounts gene counting |
| Main output | Candidate DdrO-binding peaks | Gene-count matrix |
| IGV question | Where is DNA enriched for DdrO binding? | Does read coverage support the gene counts? |
| Biological interpretation | Potential regulatory sites | Transcriptional response |
| Combined interpretation | DdrO binding near a gene | Expression response of that gene |

Thus, the RNA-Seq exercise is not an unrelated second workflow. It completes the regulatory picture begun with ChIP-Seq:

~~~text
DNA
 |
 |  ChIP-Seq
 v
Where does DdrO bind?
 |
 v
candidate regulatory sites
 |
 +----------------------------+
                              |
RNA                           |
 |                            |
 |  RNA-Seq                   |
 v                            |
Which genes are expressed?    |
 |                            |
 v                            |
gene-count matrix             |
 |                            |
 +-------------+--------------+
               |
               v
       integrated evidence
               |
               v
     DdrO regulatory network
               |
               v
Radiation and Desiccation
       Response regulon
~~~

The progression from ChIP-Seq to RNA-Seq therefore mirrors the logic of the original *D. radiodurans* study. ChIP-Seq identifies where the DdrO regulator physically associates with the genome, while RNA-Seq measures the transcriptional response of genes under altered DdrO regulation. Using both approaches with the same organism, genome reference, and BioProject provides a practical demonstration of how complementary genomic datasets can be integrated to move from **DNA sequence**, to **regulatory interaction**, to **gene expression**, and ultimately toward an understanding of the molecular systems that contribute to the extraordinary stress resistance of *Deinococcus radiodurans*.

### Reference

Bouthier de la Tour C. et al. (2021). *Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses*. **Cells**, 10(10), 2536. BioProject `PRJNA734175`; GEO `GSE175875`; GenBank genome accessions `CP068791–CP068794`.

### Enrichment assignment

Perform a functional enrichment analysis using the count matrix from the radiodurans cells described in RNA-seq radiodurans data.

* design.csv
* count-matrix.csv

Run a differential expression analysis, then use the differentially expressed genes for functional enrichment analysis. Plot the enrichment results.

Add your code to the src directory.

Create a Makefile that automates the analysis and generates the plots.

Summarize a few key results in README.md.

## Analysis

View make help to get an overview of the complete Deinococcus radiodurans RNA-Seq analysis:

```bash
make
```

```
Deinococcus radiodurans RNA-Seq Analysis
========================================

Environment prerequisites:
  bioinfo       Bioinformatics tools
  stats         R statistical analysis

Main workflows:
  make single     Process one sample
  make batch      Process all six samples
  make analysis   Run complete statistical analysis
  make all        Run entire RNA-Seq workflow

Reference and sequencing targets:
  make genome    Prepare reference genome
  make gff       Prepare original annotation
  make refseq    Prepare supplementary annotation
  make saf       Generate SAF annotation
  make index     Build HISAT2 index
  make fastq     Download one sample
  make align     Align one sample
  make counts    Count one sample
  make matrix    Generate combined gene counts
  make annotate  Generate annotated master matrix

Statistical analysis targets:
  make prepare_de       Prepare statistical inputs
  make edger            Perform edgeR analysis
  make deseq2           Perform DESeq2 analysis
  make evaluate         Evaluate both DE methods
  make results          Display evaluation results
  make pca              Generate five PCA plots
  make heatmap          Generate selected heatmap
  make enrichment       Run signed p-value GSEA
  make enrichment_plot  Generate enrichment PDF and PNG

Cleanup targets:
  make clean_de    Remove statistical results only
  make clean       Remove generated workflow data

Current settings:
  SRR             = SRR14698443
  SAMPLE          = 17370_8H-rep1
  N               = 1000000
  THREADS         = 4
  JOBS            = 2
  STRAND          = 1
  FDR             = 0.05
  SELECTED_METHOD = edger
  ENRICHMENT      = Signed p-value GSEA using edgeR
```

The help indicates two important targets for this exercise: 1, make batch downloads and processes all required data; 2, make analysis runs the analysis pipeline including enrichment and visualizaation. First, run make batch:

```bash
make batch
```

Run make analysis -n to do a dry run and view the shell commands for the analysis workflow:

```bash
make analysis -n
```

```
mkdir -p data
echo "# Preparing statistical analysis inputs"
Rscript -e "$PREPARE_DE_R" \
        results/annotated_gene_counts.csv \
        data/design.csv \
        data/counts_matrix.csv \
        17357_8H \
        17370_8H
test -s data/design.csv
test -s data/counts_matrix.csv
mkdir -p results
echo "# Running edgeR differential expression analysis"
Rscript src/edger.r \
        -c data/counts_matrix.csv \
        -d data/design.csv \
        -o results/edger.csv.tmp
Rscript -e "$ADD_PRODUCTS_R" \
        results/edger.csv.tmp \
        results/annotated_gene_counts.csv \
        results/edger.csv
rm -f results/edger.csv.tmp
test -s results/edger.csv
mkdir -p results
echo "# Running DESeq2 differential expression analysis"
Rscript src/deseq2.r \
        -c data/counts_matrix.csv \
        -d data/design.csv \
        -o results/deseq2.csv.tmp
Rscript -e "$ADD_PRODUCTS_R" \
        results/deseq2.csv.tmp \
        results/annotated_gene_counts.csv \
        results/deseq2.csv
rm -f results/deseq2.csv.tmp
test -s results/deseq2.csv
mkdir -p results
echo "# Evaluating differential expression methods"
Rscript src/evaluate_de.r
test -s results/de_evaluation.csv
echo
echo "Differential Expression Evaluation"
echo "========================================"
cat results/de_evaluation.csv
echo
mkdir -p results
echo "# Generating baseline PCA"
Rscript src/pca.r \
        -d data/design.csv \
        -c data/counts_matrix.csv \
        -o results/pca_baseline.png
test -s results/pca_baseline.png
mkdir -p results
echo "# Generating edgeR DE PCA"
Rscript -e "$PREPARE_PCA_R" \
        data/counts_matrix.csv \
        results/edger.csv \
        results/pca_edger_de.png.tmp.csv
Rscript src/pca.r \
        -d data/design.csv \
        -c results/pca_edger_de.png.tmp.csv \
        -f 0.05 \
        -o results/pca_edger_de.png
rm -f results/pca_edger_de.png.tmp.csv
test -s results/pca_edger_de.png
mkdir -p results
echo "# Generating DESeq2 DE PCA"
Rscript -e "$PREPARE_PCA_R" \
        data/counts_matrix.csv \
        results/deseq2.csv \
        results/pca_deseq2_de.png.tmp.csv
Rscript src/pca.r \
        -d data/design.csv \
        -c results/pca_deseq2_de.png.tmp.csv \
        -f 0.05 \
        -o results/pca_deseq2_de.png
rm -f results/pca_deseq2_de.png.tmp.csv
test -s results/pca_deseq2_de.png
mkdir -p results
echo "# Generating edgeR non-DE PCA"
Rscript -e "$PREPARE_PCA_R" \
        data/counts_matrix.csv \
        results/edger.csv \
        results/pca_edger_nonde.png.tmp.csv
Rscript src/pca.r \
        -d data/design.csv \
        -c results/pca_edger_nonde.png.tmp.csv \
        -f 0.05 \
        --invert \
        -o results/pca_edger_nonde.png
rm -f results/pca_edger_nonde.png.tmp.csv
test -s results/pca_edger_nonde.png
mkdir -p results
echo "# Generating DESeq2 non-DE PCA"
Rscript -e "$PREPARE_PCA_R" \
        data/counts_matrix.csv \
        results/deseq2.csv \
        results/pca_deseq2_nonde.png.tmp.csv
Rscript src/pca.r \
        -d data/design.csv \
        -c results/pca_deseq2_nonde.png.tmp.csv \
        -f 0.05 \
        --invert \
        -o results/pca_deseq2_nonde.png
rm -f results/pca_deseq2_nonde.png.tmp.csv
test -s results/pca_deseq2_nonde.png
echo
echo "PCA Analysis Complete"
echo "========================================"
ls -lh results/pca_baseline.png results/pca_edger_de.png results/pca_deseq2_de.png results/pca_edger_nonde.png results/pca_deseq2_nonde.png
echo
mkdir -p results
echo "# Generating differentially expressed gene heatmap"
echo "# Selected method: edger"
Rscript src/heatmap.r \
        -d data/design.csv \
        -c results/edger.csv \
        -f 0.05 \
        -o results/heatmap_edger_de.png
test -s results/heatmap_edger_de.png
echo
echo "Heatmap Analysis Complete"
echo "========================================"
ls -lh results/heatmap_edger_de.png
echo
mkdir -p results
echo "# Running signed p-value GSEA"
echo "# Using edgeR differential expression results"
Rscript src/enrichment.r
test -s results/enrichment_gsea_signed.csv
echo
echo "Functional Enrichment Complete"
echo "========================================"
ls -lh results/enrichment_gsea_signed.csv
echo
mkdir -p results
echo "# Generating directional GSEA enrichment dot plot"
Rscript src/enrichment_plot.r
test -s results/enrichment_gsea.pdf
test -s results/enrichment_gsea.png
echo
echo "Enrichment Visualization Complete"
echo "========================================"
ls -lh results/enrichment_gsea.pdf results/enrichment_gsea.png
echo
echo
echo "========================================"
echo "Statistical Analysis Complete"
echo "========================================"
echo
echo "Master counts:    results/annotated_gene_counts.csv"
echo "edgeR results:    results/edger.csv"
echo "DESeq2 results:   results/deseq2.csv"
echo "DE evaluation:    results/de_evaluation.csv"
echo "Selected method:  edger"
echo "Heatmap:          results/heatmap_edger_de.png"
echo "GSEA results:     results/enrichment_gsea_signed.csv"
echo "GSEA plot:        results/enrichment_gsea.png"
echo "GSEA PDF:         results/enrichment_gsea.pdf"
echo
ls -lh results
echo
```

Now, run the make analysis workflow:

```bash
make analysis
```

## Results

### Evaluation of Functional Enrichment Methods

Before incorporating functional enrichment into our RNA-Seq Makefile,
three enrichment methods were independently tested and evaluated using
the edgeR differential expression results and organism-specific Gene
Ontology (GO) associations for *Deinococcus radiodurans*.

- **ORA (clusterProfiler):** Tests for overrepresentation of biological
  processes among significant differentially expressed genes.
- **GSEA (clusterProfiler):** Tests for coordinated biological responses
  across a ranked list of all tested genes.
- **topGO:** Accounts for hierarchical relationships between GO terms
  to reduce redundancy in enrichment results.

| Method | Direction | GO Terms Returned | Lowest Adjusted P-value | Significant Terms |
|---|---|---:|---:|---:|
| ORA | Up | 463 | 0.367 | 0 |
| ORA | Down | 431 | 0.258 | 0 |
| GSEA (log2FC) | Both | 494 | 0.692 | 0 |
| GSEA (signed P-value) | Both | 494 | 0.695 | 0 |
| topGO (classic) | Up | 498 | 0.394 | 0 |
| topGO (classic) | Down | 498 | 0.298 | 0 |

All three methods executed successfully. Although none identified
statistically significant enrichment after multiple-testing correction
(FDR < 0.05), recurring biological themes included stress response,
DNA damage response, DNA repair, and reduced expression associated
with cell wall biosynthesis. These findings remain exploratory.

**Method Selection:** ClusterProfiler GSEA using signed P-value
ranking was selected as the primary enrichment method because it
uses all 2,224 tested genes, incorporates expression direction and
statistical evidence, and reduces duplicate ranking values from
29.0% to 2.16%. The method was selected based on its analytical
characteristics rather than the number of significant results.

Following this evaluation, the selected GSEA method and its
directional enrichment visualization were incorporated into our
RNA-Seq Makefile and successfully tested. The ORA and topGO results
were retained for future comparison and complementary biological
interpretation.

### Functional Enrichment Results

The Gene Set Enrichment Analysis (GSEA) evaluated 494 GO biological
processes using 2,224 edgeR-tested genes ranked by signed p-value.
Positive enrichment suggests increased expression associated with
environmental stress response, DNA damage response and DNA repair,
while negative enrichment suggests reduced expression associated
with cell wall biosynthesis, RNA processing and several metabolic
processes. These patterns suggest that *Deinococcus radiodurans*
may be redirecting cellular resources toward stress response and
DNA maintenance rather than growth-related activities. However,
none of the GO terms achieved statistical significance after
multiple-testing correction (FDR < 0.05). These findings should
therefore be considered exploratory biological hypotheses rather
than statistically established functional responses.

![Annotated GSEA Functional Enrichment Results](results/enrichment_gsea_annotated.png)

**Figure explanation:** Directional GSEA dot plot displaying the
ten leading positively enriched biological processes (red) and
ten leading negatively enriched biological processes (blue).
The horizontal axis represents the Normalized Enrichment Score
(NES), while circle size represents the number of genes in each
gene set. The six numbered annotations highlight stress response,
DNA maintenance, cell wall synthesis, RNA processing, the mixed
response among DNA repair mechanisms, and the statistical
limitations of the analysis. Open circles indicate that the
results did not achieve statistical significance. The visualization
provides a functional perspective on differential gene expression
and identifies candidate biological processes for further
investigation.

## Summary

This exercise successfully developed and tested an automated RNA-Seq workflow to partially reproduce the transcriptomic analysis described by Eugénie et al. (2021), [Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses](https://doi.org/10.3390/cells10102536). The original study examined gene expression following DdrO depletion at six time points (1, 4, 6, 8, 16 and 24 hours). Our recreation focused on the 8-hour time point as an intermediate stage at which a measurable transcriptional response could be expected while potentially limiting the influence of later secondary biological responses. This also provided a computationally manageable experiment with three treatment and three control biological replicates. To limit computational and storage requirements, our chosen sequencing coverage was restricted to a sequencing depth of one million paired-end spots per sample, rather than a specified physical coverage of the genome. The workflow incorporates sequencing data acquisition, reference genome alignment, gene counting, gene annotation, differential expression analysis, PCA, heatmap visualization and functional enrichment. The edgeR and DESeq2 analyses identified 1,108 and 828 significantly differentially expressed genes, respectively, with 794 genes in common. PCA and heatmap visualizations demonstrated clear separation between treatment and control groups. Functional enrichment analysis extended our investigation beyond individual genes to identify potentially coordinated biological responses. Three enrichment methods (ORA, GSEA and topGO) were evaluated, with GSEA using signed p-value ranking selected for integration into the Makefile. The enrichment results suggest increased expression associated with environmental stress response, DNA damage response and DNA repair, accompanied by reduced expression associated with cell wall biosynthesis and other growth-related processes. These exploratory patterns are biologically consistent with the regulatory role of DdrO described in the research paper, although none of the 494 evaluated GO terms achieved statistical significance after multiple-testing correction. Reduced sequencing depth and incomplete GO annotation coverage of 44.4% represent important limitations. Future investigation should include a sequencing depth and coverage sensitivity analysis to determine whether additional sequencing data improves gene detection, differential expression reliability and functional enrichment. Overall, the exercise established a reproducible computational foundation for investigating the radiation and desiccation response regulon of *D. radiodurans*, which can be extended through ChIP-Seq, motif analysis and LLM-assisted biological interpretation.
