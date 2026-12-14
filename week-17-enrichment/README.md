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

### Differential Expression Analysis

Differential expression (DE) analysis was performed using both edgeR and DESeq2 to evaluate the consistency of two widely used statistical methods for identifying differentially expressed genes. Although both methods employ negative binomial statistical models, they differ in their approaches to normalization, gene filtering, dispersion estimation, and statistical testing. Using two different analytical methods allows us to assess the sensitivity of our findings to the choice of statistical method and provides additional evidence to support the selection of a DE count matrix for subsequent visualization and functional enrichment analysis.

Both methods analyzed the original Deinococcus radiodurans count matrix containing 3,204 genes and six biological samples, consisting of three control (17357_8H) and three treatment (17370_8H) replicates at the 8-hour time point. The analysis was performed using a subset of one million paired-end sequencing fragments per sample. EdgeR applied more restrictive initial gene filtering, retaining 2,224 genes compared to 3,122 genes retained by DESeq2. Despite retaining fewer genes for statistical analysis, edgeR identified 1,108 significantly differentially expressed genes, compared to 828 identified by DESeq2, using an FDR threshold of 0.05. The two methods identified 794 significant genes in common, with 314 unique to edgeR and 34 unique to DESeq2. These results demonstrate substantial agreement between the two methods, although notable differences remain in the number and identity of genes classified as significantly differentially expressed.

| Metric | edgeR | DESeq2 |
|---|---:|---:|
| Original genes | 3,204 | 3,204 |
| Genes removed during initial filtering | 980 | 82 |
| Genes retained for analysis | 2,224 | 3,122 |
| Significant genes (FDR < 0.05) | 1,108 | 828 |
| Percentage of analyzed genes significant | 49.8% | 26.5% |
| Percentage of original genes significant | 34.6% | 25.8% |
| Significant genes common to both methods | 794 | 794 |
| Unique significant genes | 314 | 34 |

To quantitatively evaluate agreement between the two DE methods, an R script (`src/evaluate_de.r`) was employed using two statistical agreement metrics: the Jaccard index and the Pearson correlation coefficient. The Jaccard index measures agreement between the sets of significant genes by dividing the number of genes identified by both methods by the total number of unique significant genes identified by either method. The Pearson correlation coefficient measures the linear association between estimated log2 fold changes for genes with valid estimates from both methods. Predefined thresholds of 0.80 for the Jaccard index and 0.90 for the Pearson correlation coefficient were retained from the previous MRSA differential expression exercise. If both criteria were satisfied, the method identifying the greater number of significant genes would be recommended for subsequent analysis.

| Evaluation criterion | Required threshold | Observed result | Assessment |
|---|---:|---:|---|
| Jaccard index | ≥ 0.80 | 0.695 | Not satisfied |
| Pearson correlation | ≥ 0.90 | 1.000 (rounded) | Satisfied |

The Jaccard index of 0.695 indicates that approximately 69.5% of the significant genes identified by either method were identified by both methods. Notably, 95.9% of the significant genes identified by DESeq2 were also identified by edgeR. The Pearson correlation coefficient, which rounded to 1.000 across 2,224 genes, indicates nearly perfect linear correlation between the estimated log2 fold changes. These findings suggest that the two methods capture very similar patterns of expression change but differ in their statistical classification of significant genes. The Jaccard index fell below the predefined threshold, and consequently, the automated evaluation returned an undetermined recommendation. The evaluation criteria were not modified to accommodate the observed results. Instead, both DE count matrices were retained for subsequent principal component analysis (PCA) to provide additional evidence for an informed analyst decision. It is important to recognize that these predefined thresholds are heuristic and that, in the absence of a known ground truth, the evaluation measures agreement between methods rather than statistical accuracy. Furthermore, the use of a sequencing data subset and a single time point limits direct comparison with the complete original study.

### Principal Component Analysis

Principal component analysis (PCA) was performed to investigate the relationships among biological replicates, assess treatment and control group separation, and provide additional evidence for selecting a differential expression method. Five PCA plots were generated using the instructor's R script (`src/pca.r`). The first analysis used the original gene count matrix to establish a baseline without differential expression filtering. The second and third analyses used significantly differentially expressed genes (FDR < 0.05) identified by DESeq2 and edgeR, respectively. The fourth and fifth analyses inverted the FDR selection criteria to investigate how much treatment-related structure remained among genes that did not pass the significance threshold. Each analysis used original raw gene counts, low-count gene filtering, library-size normalization, and variance-stabilizing transformation, followed by PCA using the 500 most variable genes. Collectively, these analyses provide a means of assessing biological replicate consistency, identifying potentially unusual samples, examining treatment-related expression patterns, and supplementing the quantitative evaluation of the two differential expression methods.

#### PCA Baseline

The baseline PCA reveals clear separation between the control and treatment groups, with PC1 explaining 93% of the variance and PC2 explaining an additional 4%. The control replicates cluster closely together, while the treatment replicates exhibit greater variability along PC2. These results indicate that treatment-associated differences dominate the observed gene expression patterns, even before differential expression filtering.

![Baseline PCA](results/pca_baseline.png)

Figure. Principal component analysis of the original Deinococcus radiodurans gene count matrix following low-count filtering, normalization, and variance-stabilizing transformation. Of the original 3,204 genes, 2,263 passed the initial filtering criteria. PC1 (93%) separates the experimental groups, while PC2 (4%) reveals variability primarily among treatment replicates.

#### PCA DESeq2 Differentially Expressed Genes

The DESeq2 PCA reveals strong separation between the control and treatment groups, with PC1 explaining 95% of the variance and PC2 explaining an additional 2%. The control replicates remain closely clustered, while the treatment replicates continue to exhibit greater variability along PC2. Compared to the baseline PCA, selecting significantly differentially expressed genes slightly strengthens the dominant treatment-related expression pattern.

![DESeq2 DE PCA](results/pca_deseq2_de.png)

Figure. Principal component analysis of significantly differentially expressed genes (FDR < 0.05) identified by DESeq2. Of the 828 significant genes, 799 passed the additional PCA filtering criteria. PC1 (95%) separates the experimental groups, while PC2 (2%) primarily reflects variability among treatment replicates.

#### PCA edgeR Differentially Expressed Genes

The edgeR PCA reveals strong separation between the control and treatment groups, with PC1 explaining 93% of the variance and PC2 explaining an additional 3%. The control replicates remain closely clustered, while the treatment replicates exhibit greater variability along PC2. These results are consistent with both the baseline and DESeq2 PCA analyses, indicating that edgeR captures essentially the same dominant treatment-related expression pattern.

![edgeR DE PCA](results/pca_edger_de.png)

Figure. Principal component analysis of significantly differentially expressed genes (FDR < 0.05) identified by edgeR. All 1,108 significant genes passed the additional PCA filtering criteria. PC1 (93%) separates the experimental groups, while PC2 (3%) primarily reflects variability among treatment replicates.

#### PCA DESeq2 Non-Differentially Expressed Genes

The DESeq2 non-DE PCA reveals that treatment-related structure remains among genes that did not pass the FDR threshold of 0.05. PC1 explains 47% of the variance and continues to separate the control and treatment groups, while PC2 explains an additional 26%. The treatment replicates exhibit substantially greater dispersion than the control replicates, suggesting that both treatment-associated expression patterns and within-group variability remain among genes not classified as statistically significant.

![DESeq2 Non-DE PCA](results/pca_deseq2_nonde.png)

Figure. Principal component analysis of genes not passing the DESeq2 FDR significance threshold. Of the 2,294 genes initially selected, 1,464 passed the additional PCA filtering criteria. PC1 (47%) reveals residual treatment-related separation, while PC2 (26%) primarily reflects variability among treatment replicates.

#### PCA edgeR Non-Differentially Expressed Genes

The edgeR non-DE PCA reveals weaker treatment-related structure among genes that did not pass the FDR threshold of 0.05. PC1 explains 40% of the variance, while PC2 explains an additional 23%. Unlike the DESeq2 non-DE PCA, neither principal component alone completely separates the experimental groups. The control replicates remain relatively closely clustered, while the treatment replicates exhibit considerable dispersion. These results suggest that edgeR may have captured more of the treatment-related expression structure within its significant gene set.

![edgeR Non-DE PCA](results/pca_edger_nonde.png)

Figure. Principal component analysis of genes not passing the edgeR FDR significance threshold. All 1,116 selected genes passed the additional PCA filtering criteria. PC1 (40%) and PC2 (23%) reveal residual treatment-related expression patterns and substantial variability among treatment replicates.

#### PCA Summary and Discussion

| PCA Analysis | PC1 | PC2 | Combined Variance | Treatment Separation |
|---|---:|---:|---:|---|
| Baseline | 93% | 4% | 97% | Strong along PC1 |
| DESeq2 DE | 95% | 2% | 97% | Strong along PC1 |
| edgeR DE | 93% | 3% | 96% | Strong along PC1 |
| DESeq2 Non-DE | 47% | 26% | 73% | Residual separation along PC1 |
| edgeR Non-DE | 40% | 23% | 63% | Weaker separation across PC1 and PC2 |

The five PCA analyses demonstrate a strong and consistent treatment-related expression pattern in Deinococcus radiodurans at the 8-hour time point. The baseline PCA reveals clear separation between the control and treatment groups, with only marginal changes in the percentage of variance explained by PC1 following differential expression filtering. Both DE methods produce similar sample distributions, reinforcing the consistency of the overall experimental findings. The control replicates exhibit strong consistency, while the treatment replicates consistently display greater variability. This variability may reflect differences in the transcriptional response to DdrO depletion, although additional investigation would be required to establish its biological significance. The non-DE PCA analyses reveal that treatment-related expression patterns remain among genes that did not pass the FDR threshold. However, treatment-related separation is less distinct in the edgeR non-DE PCA than in the corresponding DESeq2 analysis. Considering these observations alongside the Jaccard index of 0.695, the nearly perfect Pearson correlation, and the greater number of significant genes identified by edgeR (1,108 compared to 828), the selection of edgeR for subsequent visualization and functional enrichment analysis is considered reasonable. This represents an informed analyst decision rather than evidence of statistical superiority, particularly given differences in gene filtering and variance-stabilizing transformations. Overall, the results indicate a strong, internally consistent treatment-associated transcriptional response and provide a sound foundation for subsequent functional enrichment analysis of the radiation desiccation response.

### Heatmap

A heatmap was generated using the 1,108 significantly differentially expressed genes (FDR cutoff of 0.05) identified by edgeR. The instructor's R script (`src/heatmap.r`) applies gene selection and row-wise z-score standardization to visualize relative gene expression patterns across the six biological samples. Hierarchical clustering was used to group samples and genes according to their expression similarities. The resulting heatmap was annotated to facilitate the following step-by-step interpretation.

![Annotated edgeR Heatmap](results/heatmap_edger_de_annotated.png)

Figure. Annotated heatmap of 1,108 differentially expressed Deinococcus radiodurans genes identified by edgeR using an FDR cutoff of 0.05. Numbered annotations identify sample clustering, experimental groups, the standardized expression color scale, downregulated and upregulated gene blocks, hierarchical gene clustering, variability among treatment replicates, and selected gene identifiers. The heatmap demonstrates clear separation between experimental groups and coordinated transcriptional responses associated with DdrO depletion at the 8-hour time point.

#### Step-by-Step Interpretation

1. **Sample clustering:** The dendrogram above the heatmap separates the six samples into two distinct clusters corresponding to the treatment (17370_8H) and control (17357_8H) groups. Within both groups, replicates 2 and 3 cluster more closely together before joining replicate 1. This clear separation is consistent with the previous PCA results and indicates that treatment-associated differences dominate the observed gene expression patterns.

2. **Experimental group annotation:** The horizontal colored bar identifies the experimental groups, with orange representing the treatment and green representing the control. The uninterrupted grouping of colors demonstrates that hierarchical clustering associates all six samples with their respective experimental groups.

3. **Color scale:** Gene expression values are displayed as row-wise z-scores capped at ±2 standard deviations. Red represents expression above a gene's mean, blue represents expression below its mean, and white represents expression near its mean. These colors indicate relative expression within individual genes rather than absolute read counts or log2 fold changes.

4. **Downregulated gene block:** The upper portion of the heatmap contains genes exhibiting predominantly lower expression in the treatment samples and higher expression in the control samples. Examples include `ispD`, `glpX`, and `moaC`. The consistency of this pattern across biological replicates indicates a coordinated decrease in relative gene expression associated with the treatment.

5. **Upregulated gene block:** The lower portion of the heatmap exhibits the opposite pattern, with predominantly higher expression in the treatment samples and lower expression in the control samples. Examples include `rocF`, `polA`, and `sodA`. The presence of both upregulated and downregulated gene blocks demonstrates that DdrO depletion is associated with distinct and opposing transcriptional responses. Genes such as `polA` and `sodA` are particularly relevant to investigating DNA repair and oxidative stress responses, respectively.

6. **Gene clustering:** The dendrogram on the left side of the heatmap organizes genes according to similarities in their expression profiles across the six biological samples. Three levels of hierarchical clustering are identified in the annotated figure:

   - **6a. Major gene clusters:** The far-left branch separates the genes into two major clusters corresponding to the broad downregulated and upregulated expression patterns.
   - **6b. Gene subclusters:** Intermediate branches divide the major clusters into smaller groups of genes exhibiting similar expression patterns. These subclusters may reflect differences in the regulation of specific biological processes.
   - **6c. Individual genes:** Branches near the heatmap connect individual genes with similar expression profiles. Horizontal branch lengths represent clustering dissimilarity. Genes that cluster together may share regulatory mechanisms or biological functions, although additional functional analysis is required to investigate these relationships.

7. **Biological replicate consistency:** The three control replicates exhibit relatively consistent expression patterns across both major gene blocks. The treatment replicates display greater variability, particularly within portions of the upregulated gene block. Treatment replicate 1 differs from replicates 2 and 3 in several regions of the heatmap. This observation is consistent with the greater treatment replicate variability observed in the previous PCA analyses. However, all treatment replicates remain within the treatment cluster, and the observed variability alone does not justify excluding any sample from the analysis.

8. **Gene identification:** Selected gene names and locus tags are displayed along the right side of the heatmap. Only 27 of the 1,108 genes are labeled. These labels provide a starting point for investigating the biological functions associated with the observed expression patterns. Additional gene annotation and functional enrichment analyses are required to determine which biological processes, metabolic pathways, and regulatory mechanisms are associated with the transcriptional response to DdrO depletion.

#### Heatmap Summary and Discussion

The heatmap reinforces the findings of the differential expression and PCA analyses, demonstrating clear separation between the control and treatment groups, generally consistent biological replicates, and distinct blocks of downregulated and upregulated genes. Although the treatment replicates exhibit greater variability than the control replicates, all six samples remain associated with their respective experimental groups. The presence of genes associated with DNA repair and oxidative stress responses within the upregulated gene block is biologically consistent with the radiation desiccation response investigated in the original study. Collectively, these findings indicate a strong and internally consistent treatment-associated transcriptional response that appears reasonably robust across the analytical methods employed. However, the heatmap is derived from genes already selected through differential expression analysis and therefore does not constitute independent biological validation. Furthermore, hierarchical clustering reveals expression similarity rather than evolutionary relationships, shared biological functions, or direct regulation by DdrO. The results provide a sound foundation for subsequent functional enrichment analysis to investigate the biological processes and regulatory mechanisms associated with the radiation desiccation response in Deinococcus radiodurans.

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

This exercise successfully developed and tested an automated RNA-Seq workflow to partially reproduce the transcriptomic analysis described by Eugénie et al. (2021), [Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses](https://doi.org/10.3390/cells10102536). The original study examined gene expression following DdrO depletion at six time points (1, 4, 6, 8, 16 and 24 hours). Our recreation focused on the 8-hour time point as an intermediate stage at which a measurable transcriptional response could be expected while potentially limiting the influence of later secondary biological responses. This also provided a computationally manageable experiment with three treatment and three control biological replicates. To limit computational and storage requirements, our chosen sequencing coverage was restricted to a sequencing depth of one million paired-end spots per sample, rather than a specified physical coverage of the genome. The workflow incorporates sequencing data acquisition, reference genome alignment, gene counting, gene annotation, differential expression analysis, PCA, heatmap visualization and functional enrichment. The edgeR and DESeq2 analyses identified 1,108 and 828 significantly differentially expressed genes, respectively, with 794 genes in common. A Jaccard index of 0.695 and a Pearson correlation coefficient rounding to 1.000 demonstrated substantial agreement in significant gene identification and nearly perfect correlation between estimated log2 fold changes. Although the predefined method selection criteria were not fully satisfied, comparative PCA analyses provided additional evidence supporting the selection of edgeR for subsequent visualization and functional enrichment. Baseline and DE-filtered PCA analyses demonstrated strong separation between treatment and control groups, with PC1 explaining 93–95% of the variance. Control replicates exhibited greater consistency than treatment replicates, while PCA of genes not passing the significance threshold revealed residual treatment-associated expression patterns. The heatmap reinforced these findings, revealing distinct blocks of downregulated and upregulated genes, including genes associated with DNA repair and oxidative stress responses. A complete rerun of the workflow reproduced the reported differential expression statistics, demonstrating computational reproducibility. Functional enrichment analysis extended our investigation beyond individual genes to identify potentially coordinated biological responses. Three enrichment methods (ORA, GSEA and topGO) were evaluated, with GSEA using signed p-value ranking selected for integration into the Makefile. The enrichment results suggest increased expression associated with environmental stress response, DNA damage response and DNA repair, accompanied by reduced expression associated with cell wall biosynthesis and other growth-related processes. These exploratory patterns are biologically consistent with the regulatory role of DdrO described in the research paper, although none of the 494 evaluated GO terms achieved statistical significance after multiple-testing correction. Reduced sequencing depth, incomplete GO annotation coverage of 44.4%, limited biological replication and variability among treatment replicates represent important limitations. Furthermore, agreement between statistical methods and complementary visualizations does not constitute independent biological validation or establish direct regulation by DdrO. Future investigation should include a sequencing depth and coverage sensitivity analysis to determine whether additional sequencing data improves gene detection, differential expression reliability and functional enrichment. Overall, the exercise established a reproducible computational foundation for investigating the radiation and desiccation response regulon of *D. radiodurans*, which can be extended through ChIP-Seq, motif analysis and LLM-assisted biological interpretation.