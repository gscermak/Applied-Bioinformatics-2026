# Applied Bioinformatics 2026
## Week18 - Motif Capstone

## Introduction: Integrating ChIP-Seq, RNA-Seq, and Motif Analysis

This capstone exercise completes a trilogy of bioinformatics experiments investigating the Radiation and Desiccation Response (RDR) regulon of *Deinococcus radiodurans*. Our investigation began with [ChIP-Seq (Week 12)](https://github.com/gscermak/Applied-Bioinformatics-2026/blob/main/week-12-chip-seq/README.md) to identify where the transcriptional regulator DdrO binds to the genome, continued with [RNA-Seq and Functional Enrichment (Week 17)](https://github.com/gscermak/Applied-Bioinformatics-2026/blob/main/week-17-enrichment/README.md) to determine how gene expression and associated biological processes respond to altered DdrO regulation, and concludes with motif analysis to characterize the DNA sequences associated with DdrO binding. All three experiments use data from the same published research study, organism, reference genome, and BioProject. Together, they illustrate how complementary genomic approaches can be used to investigate the molecular mechanisms underlying a biological regulatory system.

![Graphical Abstract](radiodurans_graphical_abstract.png)

**Graphical abstract:** An overview of our trilogy of computational experiments, principal findings, and successful partial computational reproduction of the radiation and desiccation response study by Eugénie et al. (2021).
### Biological Background: *Deinococcus radiodurans*

*Deinococcus radiodurans* is an extremophilic bacterium best known for its extraordinary resistance to ionizing radiation, desiccation, oxidative stress, and other environmental conditions that cause extensive DNA damage. Rather than simply preventing DNA damage, *D. radiodurans* possesses highly effective mechanisms for repairing damaged DNA and restoring cellular function following severe stress. These properties make the organism an important model for investigating DNA repair, stress-response regulation, survival in extreme environments, and questions relevant to astrobiology.

A central regulatory mechanism involves two proteins: **DdrO** and **IrrE**. Under normal growth conditions, DdrO functions as a transcriptional repressor by binding specific regulatory DNA sequences associated with genes involved in radiation and desiccation resistance. Under genotoxic stress, the IrrE metalloprotease cleaves DdrO, releasing transcriptional repression and allowing stress-response genes to be expressed.

The regulatory mechanism can be summarized as:

~~~text
Normal conditions

        DdrO
          |
          v
Binds regulatory DNA motif
          |
          v
   Represses RDR genes


DNA damage / environmental stress

     IrrE activated
          |
          v
     DdrO cleaved
          |
          v
  Repression released
          |
          v
   RDR genes expressed
          |
          v
DNA repair and stress response
~~~

Understanding this regulatory mechanism requires more than identifying individual genes. It requires understanding where the regulatory protein binds, which DNA sequences are associated with binding, and how gene expression responds when regulation is altered.

![Stress-Induced Nucleoid Remodeling in Deinococcus radiodurans](Stress-Induced%20Nucleoid%20Remodeling%20in%20Deinococcus%20radiodurans.png)

**Figure explanation:** Adapted from Figure 7 of Vauclare et al. (2024), [Stress-induced nucleoid remodeling in Deinococcus radiodurans is associated with major changes in Heat Unstable (HU) protein dynamics](https://doi.org/10.1093/nar/gkae379). The figure illustrates how *D. radiodurans* reorganizes its DNA in response to nutrient limitation and ultraviolet radiation. Following sublethal radiation exposure, the nucleoid initially becomes compact and subsequently expands as surviving cells repair DNA damage and resume growth and division. Following lethal radiation exposure, DNA organization progressively deteriorates, preventing cellular recovery. The nucleoid and its associated proteins, particularly HU, influence DNA organization, accessibility, and gene expression. This provides complementary biological context for our trilogy of experiments: ChIP-Seq identifies where DdrO binds to DNA, RNA-Seq measures changes in gene expression, and motif analysis characterizes the regulatory DNA sequences associated with DdrO binding. Together, these studies illustrate the importance of both gene regulation and physical genome organization in the extraordinary stress resistance of *D. radiodurans*. Our computational experiments, however, do not directly measure nucleoid remodeling.

### The Reference Study

Our trilogy of experiments is based on the research paper:

**[Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses](https://doi.org/10.3390/cells10102536).**

The investigators combined genome sequencing, ChIP-Seq, RNA-Seq, and regulatory motif analysis to characterize the DdrO regulon. Their approach demonstrates the importance of integrating multiple sources of biological evidence rather than relying on a single genomic experiment.

The investigators resequenced their laboratory strain of *D. radiodurans* R1 ATCC 13939 to provide an accurate reference genome for their analyses. This same reference genome was used throughout our three exercises.

| Reference Information | Accession |
|---|---|
| NCBI BioProject | PRJNA734175 |
| GEO | GSE175875 |
| Chromosome 1 | CP068791 |
| Chromosome 2 | CP068792 |
| Megaplasmid | CP068793 |
| Plasmid | CP068794 |
| Total genome size | 3,279,219 bp |

The availability of sequencing data, genome annotations, and published analytical results provides an opportunity to partially reproduce a scientific investigation using publicly available data and open-source bioinformatics software.

### The Trilogy of Experiments

Our three experiments address complementary questions concerning the regulation of the Radiation and Desiccation Response in *D. radiodurans*.

| Experiment | Biological Question | Primary Evidence |
|---|---|---|
| ChIP-Seq | Where does DdrO bind? | Protein-DNA interactions |
| RNA-Seq and functional enrichment | Which genes and biological processes respond to altered DdrO regulation? | Differential gene expression |
| Motif analysis | What DNA sequence patterns are associated with DdrO binding? | Regulatory DNA sequence patterns |

#### Experiment 1: ChIP-Seq

The first experiment investigated the physical interaction between DdrO and the *D. radiodurans* genome using Chromatin Immunoprecipitation Sequencing (ChIP-Seq).

DNA fragments associated with DdrO were isolated, sequenced, and aligned to the reference genome. The resulting genomic coverage was compared with an Input control, and MACS3 was used to identify regions of statistically significant enrichment known as peaks.

The computational workflow incorporated BWA for sequence alignment, SAMtools for alignment processing, bamCoverage for coverage visualization, MACS3 for peak calling, and IGV for genomic inspection.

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
        BWA
         |
         v
        BAM
         |
         +------------------+
         |                  |
         v                  v
     bamCoverage          MACS3
         |                  |
         v                  v
      BigWig           Binding peaks
         |                  |
         +--------+---------+
                  |
                  v
                 IGV
~~~

ChIP-Seq established candidate genomic locations where DdrO interacts with DNA. However, identifying these locations does not establish the exact DNA sequence recognized by DdrO or demonstrate the transcriptional consequences of binding.

#### Experiment 2: RNA-Seq and Functional Enrichment

The second experiment investigated how gene expression changes following alteration of DdrO regulation.

The original study examined 36 RNA-Seq samples representing two experimental conditions, six time points, and three biological replicates per condition and time point. Our recreation focused on the 8-hour time point, providing a manageable experiment consisting of three treatment and three control biological replicates.

The 8-hour time point was selected as an intermediate stage at which a measurable transcriptional response could be expected while potentially limiting the influence of later secondary biological responses.

The computational workflow incorporated genome alignment, gene counting, gene annotation, differential expression analysis, Principal Component Analysis (PCA), heatmap visualization, and functional enrichment.

~~~text
      Cellular RNA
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
           v
      featureCounts
           |
           v
      Gene counts
           |
           v
  Annotated count matrix
           |
           v
    edgeR and DESeq2
           |
           v
  Differential expression
           |
           +-------------------+
           |                   |
           v                   v
     PCA / Heatmap       GO enrichment
           |                   |
           +---------+---------+
                     |
                     v
          Biological interpretation
~~~

Functional enrichment extended our investigation beyond individual genes to identify potentially coordinated biological processes. Three enrichment methods were evaluated: Overrepresentation Analysis (ORA), Gene Set Enrichment Analysis (GSEA), and topGO. GSEA using signed p-value ranking was selected for incorporation into our automated workflow.

The results suggested biological responses associated with environmental stress, DNA damage response, and DNA repair, accompanied by reduced expression associated with several growth-related processes. However, none of the evaluated Gene Ontology terms achieved statistical significance after multiple-testing correction. These observations therefore remain exploratory biological hypotheses.

RNA-Seq provided evidence of the transcriptional response associated with altered DdrO regulation. However, it could not independently distinguish direct DdrO regulation from indirect downstream responses.

#### Experiment 3: Regulatory Motif Analysis

The third and final experiment investigates the DNA sequence patterns associated with DdrO binding.

Whereas ChIP-Seq identifies candidate binding regions and RNA-Seq identifies transcriptional responses, motif analysis investigates the sequence characteristics that may explain why a regulatory protein binds to particular genomic locations.

This experiment returns to the ChIP-Seq datasets and examines DNA sequences extracted from the identified DdrO-binding peaks. Computational motif discovery algorithms are used to identify recurring nucleotide patterns that may represent the DNA recognition sequence of DdrO.

The objective is to determine whether we can independently recover a motif resembling the previously characterized Radiation and Desiccation Response Motif (RDRM) and demonstrate its association with DdrO-binding regions throughout the genome.

### What Is a DNA Motif?

A DNA motif is a recurring nucleotide sequence pattern associated with a particular biological function. Regulatory DNA motifs frequently represent recognition sequences for transcription factors and other DNA-binding proteins.

Transcription factors generally do not require every binding site to have an identical nucleotide sequence. Instead, they recognize a combination of conserved and variable nucleotide positions. Consequently, a regulatory motif is often represented as a consensus sequence or a nucleotide probability matrix rather than a single exact DNA sequence.

For example:

~~~text
Site 1: TTATGCTTTAACATAAT
Site 2: TTATGTTTTAAGGTAAT
Site 3: TTATGCTTTAAGCTAAT
              |
              v
     Shared sequence pattern
              |
              v
        DNA binding motif
~~~

These illustrative sequences demonstrate how related binding sites may contain both conserved and variable nucleotide positions.

A motif can be represented in several ways:

- **Exact sequence:** A specific arrangement of nucleotides.
- **Degenerate consensus:** A sequence containing IUPAC ambiguity codes representing alternative nucleotides.
- **Position Probability Matrix (PPM):** The probability of observing each nucleotide at each motif position.
- **Position Weight Matrix (PWM):** A scoring representation used to evaluate how closely a DNA sequence matches a motif.
- **Sequence logo:** A graphical representation of nucleotide preferences and sequence conservation at each motif position.

Motif discovery is the computational process of identifying recurring sequence patterns without necessarily specifying the expected pattern beforehand. This is referred to as **de novo motif discovery**.

Motif scanning is a complementary process in which an existing motif model is used to search DNA sequences for potential matches.

An important distinction is that finding a motif in a DNA sequence does not, by itself, demonstrate that a protein physically binds to that sequence. Motif analysis provides computational evidence that can be evaluated alongside experimental binding and gene-expression evidence.

### The Radiation and Desiccation Response Motif (RDRM)

The Radiation and Desiccation Response Motif is a regulatory DNA sequence pattern associated with DdrO binding and the regulation of genes involved in the stress response of *D. radiodurans*.

The RDRM has an approximately palindromic structure with conserved nucleotide positions separated by more variable positions. This sequence variability makes identifying all potential binding sites through exact sequence matching difficult.

Our motif investigation therefore progresses through three complementary approaches:

1. Identification of a previously characterized RDRM sequence associated with the *ddrC* gene.
2. De novo motif discovery using DNA sequences extracted from DdrO ChIP-Seq peaks.
3. Genome-wide scanning using a statistical model of the discovered motif.

The known *ddrC* regulatory motif provides an initial biological reference for evaluating our computational approach. The published study also provides 38 RDRM sequences from which a reference motif model can be reconstructed.

Comparing our independently discovered motif models with this reconstructed reference allows us to evaluate whether our computational analysis recovers the sequence characteristics described in the original research.

Because these reference sequences and ChIP-Seq datasets originate from the same published study, their comparison represents a computational reproduction of published findings rather than independent experimental validation.

### ChIP-Seq Experimental Design

The motif analysis uses three DdrO ChIP-Seq biological replicates and a shared Input genomic DNA control.

| SRA Run | Sample | Experimental Role |
|---|---|---|
| SRR14698470 | DdrO_rep1 | DdrO immunoprecipitation replicate 1 |
| SRR14698471 | DdrO_rep2 | DdrO immunoprecipitation replicate 2 |
| SRR14698472 | DdrO_rep3 | DdrO immunoprecipitation replicate 3 |
| SRR14698473 | Input_rep1 | Input genomic DNA control |

As with our RNA-Seq experiment, sequencing depth is restricted to one million paired-end spots per sample to reduce computational and storage requirements while retaining biological replication.

The three biological replicates provide an opportunity to determine whether independently analyzed ChIP-Seq datasets produce similar regulatory motifs.

Rather than discovering a motif from a single pooled dataset, our approach discovers motifs separately from each biological replicate and subsequently evaluates their similarity.

### Motif Analysis Methodology

Our motif analysis uses the MEME Suite, a collection of computational tools for discovering, comparing, and locating biological sequence motifs.

| Tool | Purpose |
|---|---|
| SeqKit | DNA sequence extraction, searching, and characterization |
| BEDTools | Genomic interval manipulation and overlap analysis |
| MEME-ChIP | Integrated motif discovery and characterization |
| MEME | Statistical de novo motif discovery |
| STREME | Discriminative motif discovery |
| CentriMo | Positional enrichment of motifs |
| SpaMo | Investigation of motif spacing |
| Tomtom | Statistical comparison of motif models |
| FIMO | Identification of individual motif occurrences |
| Logomaker | Comparative sequence logo visualization |
| IGV | Genomic visualization of binding peaks and motif locations |

An important component of our investigation is sensitivity testing. Motif discovery results can be influenced by the number of input sequences, sequence length, sequence composition, peak selection, and the portion of each sequence examined.

Our sensitivity experiments investigate:

- A baseline analysis using sequences extending 50 bp on either side of peak summits.
- Extended sequences encompassing 150 bp on either side of peak summits.
- Motif discovery using the full extended sequences.
- Selection of the 100 strongest ChIP-Seq peaks based on signal value.
- Sequence complexity filtering of the selected peak sequences.

These experiments allow us to evaluate alternative analytical configurations before selecting a methodology for application across all three biological replicates.

The discovered motif models are subsequently compared using Tomtom, evaluated against the reconstructed published RDRM, and used to identify potential binding sequences throughout the reference genome using FIMO.

Genome-wide motif enrichment is evaluated by comparing the proportion of predicted motif occurrences overlapping ChIP-Seq peaks with the proportion of the genome occupied by those peaks.

### Motif Analysis Computational Pipeline

The complete capstone workflow combines ChIP-Seq processing, motif discovery, sensitivity testing, statistical comparison, genome-wide evaluation, and scientific visualization.

~~~text
           Reference genome
                  +
          ChIP-Seq FASTQ files
                  |
                  v
           BWA alignment
                  |
                  v
        BAM sorting and indexing
                  |
                  +----------------------+
                  |                      |
                  v                      v
              BigWig               MACS3 peak calling
              coverage                   |
                  |                      v
                  |               Peaks and summits
                  |                      |
                  |                      v
                  |              Known motif search
                  |                      |
                  |                      v
                  |              Sequence extraction
                  |                      |
                  |                      v
                  |               Sensitivity testing
                  |                      |
                  |                      v
                  |              Methodology selection
                  |                      |
                  |                      v
                  |               MEME-ChIP discovery
                  |                      |
                  |       +--------------+--------------+
                  |       |              |              |
                  |       v              v              v
                  |   Replicate 1    Replicate 2    Replicate 3
                  |       |              |              |
                  |       +--------------+--------------+
                  |                      |
                  |                      v
                  |              Tomtom comparison
                  |                      |
                  |                      v
                  |              Replicate consistency
                  |                      |
                  |                      +----------------------+
                  |                      |                      |
                  |                      v                      v
                  |                FIMO scanning       Published RDRM
                  |                      |              reconstruction
                  |                      |                      |
                  |                      |                      v
                  |                      |              Tomtom comparison
                  |                      |                      |
                  |                      v                      v
                  |              Genome-wide motif      Comparative
                  |                 enrichment         sequence logos
                  |                      |                      |
                  +----------------------+----------------------+
                                         |
                                         v
                              Visualization and reporting
                                         |
                          +--------------+--------------+
                          |              |              |
                          v              v              v
                      IGV figure    Motif logos    Enrichment plot
                          |              |              |
                          +--------------+--------------+
                                         |
                                         v
                              Consolidated results report
~~~

The workflow is automated using a Makefile, with supporting Python scripts for scientific visualization. The workflow retains the individual sensitivity experiments so that the analytical decisions leading to the selected motif discovery methodology can be reproduced.

### Integrating the Trilogy of Experiments

The three experiments provide complementary perspectives on the molecular mechanisms of DdrO regulation.

~~~text
                    DdrO REGULATORY SYSTEM
                              |
          +-------------------+-------------------+
          |                   |                   |
          v                   v                   v
       ChIP-Seq            RNA-Seq          Motif analysis

    Where does DdrO      Which genes       What DNA sequence
          bind?          respond?          patterns are found?
          |                   |                   |
          v                   v                   v
    Binding peaks       Differential        RDRM sequence
                         expression             models
          |                   |                   |
          |                   v                   |
          |               Functional              |
          |               enrichment              |
          |                   |                   |
          +-------------------+-------------------+
                              |
                              v
                  Integrated biological evidence
                              |
                              v
                  Candidate directly regulated
                           RDR genes
                              |
                              v
                    Understanding the Radiation
                     and Desiccation Response
                              |
                              v
                    Survival under extreme
                     environmental conditions
~~~

The strongest evidence of direct DdrO regulation would involve a gene that satisfies three complementary criteria:

- A DdrO ChIP-Seq binding peak is located within an associated regulatory region.
- A recognizable RDRM sequence is present within that binding region.
- The gene exhibits a transcriptional response following alteration of DdrO regulation.

No single analysis provides all three types of evidence. ChIP-Seq establishes candidate physical interactions, RNA-Seq establishes transcriptional responses, and motif analysis provides sequence-specific evidence associated with transcription factor binding.

This capstone completes the development of the three individual computational workflows. A subsequent integrative analysis can combine their results at the individual gene level to identify candidate members of the DdrO regulon and compare them with those described in the published research.

### Scientific Reproducibility

An important objective of this capstone is to demonstrate that a complex bioinformatics investigation can be conducted reproducibly using publicly available scientific data, open-source computational tools, and a personal computer.

Our approach incorporates several principles of reproducible computational research:

- Use of publicly accessible sequencing datasets.
- Use of a common, documented reference genome.
- Explicit experimental design and biological replication.
- Documented analytical parameters.
- Sensitivity testing before methodology selection.
- Comparison of results across biological replicates.
- Comparison with published scientific findings.
- Automated workflow execution using GNU Make.
- Automated generation of figures and consolidated results.
- End-to-end computational reproducibility testing.
- Documentation of analytical limitations and uncertainties.

The objective is not necessarily to reproduce every figure, numerical result, or analytical procedure from the original publication. Rather, it is to determine whether a computationally manageable recreation can recover the principal biological patterns and regulatory sequence characteristics described in the study.

### Reference

Eugénie, L., et al. (2021). [Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses](https://doi.org/10.3390/cells10102536). *Cells*, 10(10), 2536.

- BioProject: PRJNA734175
- GEO: GSE175875
- GenBank: CP068791–CP068794

### Motif Capstone Assignment

Develop a reproducible computational workflow to investigate the Radiation and Desiccation Response Motif associated with DdrO binding in *Deinococcus radiodurans* using the ChIP-Seq datasets from the reference study.

The assignment consists of the following tasks:

1. Download and process the three DdrO ChIP-Seq biological replicates and the Input genomic DNA control.

2. Align sequencing reads to the reference genome, generate genomic coverage files, and identify DdrO-binding peaks using MACS3.

3. Identify the known RDRM sequence associated with the *ddrC* gene and evaluate its overlap with ChIP-Seq peaks across all three biological replicates.

4. Investigate the limitations of exact and degenerate consensus sequence searching.

5. Conduct motif discovery sensitivity experiments to evaluate sequence length, discovery window, peak selection, and sequence complexity filtering.

6. Select an effective motif discovery methodology based on the sensitivity experiments.

7. Perform de novo motif discovery independently for each of the three biological replicates using MEME-ChIP.

8. Evaluate motif similarity across the biological replicates using Tomtom.

9. Perform genome-wide motif scanning using FIMO and evaluate motif enrichment within DdrO ChIP-Seq peaks.

10. Reconstruct a reference motif model using the 38 published RDRM sequences and compare it with the independently discovered motifs.

11. Generate comparative sequence logos, a motif enrichment visualization, and an IGV snapshot demonstrating the relationship between DdrO binding and motif location at the *ddrC* locus.

12. Add supporting visualization code to the `src` directory.

13. Create a Makefile that automates the complete computational workflow, including sensitivity testing, motif discovery, validation, visualization, and reporting.

14. Conduct an end-to-end reproducibility test and evaluate the consistency of the results.

15. Summarize and interpret the principal findings in `README.md`, including their relationship to the published research and the limitations of our computational analysis.

The completed capstone should demonstrate how ChIP-Seq, RNA-Seq, functional enrichment, and regulatory motif analysis provide complementary evidence for understanding the molecular mechanisms contributing to the extraordinary radiation and desiccation resistance of *Deinococcus radiodurans*.

## Analysis

Run make help to view the DdrO ChIP-Seq and motif study workflow options:

```bash
make help
```

```
DdrO ChIP-Seq and motif study
  make check        Verify software
  make data         Download and process base data
  make sensitivity  Run exploratory motif experiments
  make motif        Run selected motif analysis
  make results      Generate plots and save/display text report
  make plots        Regenerate the two Python figures only
  make all          Run complete workflow including IGV (must be running)
  make igv          Restore saved IGV session (or load tracks)
  make igv_snapshot Save current IGV view as PNG
  make view         Open existing HTML reports (optional)
  make clean        Remove derived outputs; preserve sources
  N=1000000, THREADS=2, JOBS=2
  Individual ex* targets remain available.
```

Run the complete DdrO ChIP-Seq and motif study and log the run to workflow.log:

```bash
set -o pipefail
make all 2>&1 | tee workflow.log```
```

## Results

### Sensitivity Testing and Methodology Selection

Five sensitivity experiments were conducted using the first DdrO ChIP-Seq biological replicate to determine an effective methodology for recovering the Radiation and Desiccation Response Motif (RDRM). The experiments evaluated sequence length, motif discovery window, peak selection, and sequence complexity filtering. The baseline analysis recovered an RDRM-like motif as the third-ranked MEME motif. Extending the sequences to 301 bp while restricting discovery to the central 100 bp improved its ranking to first. Searching the entire 301 bp sequence failed to recover an RDRM-like motif among the three reported MEME motifs. Selecting the 100 strongest ChIP-Seq peaks produced a strong RDRM-like motif with substantially reduced computational requirements. Additional sequence complexity filtering removed only one sequence and produced comparable results.

| Experiment | Sequences | Sequence Length | Discovery Window | RDRM Rank | Width | Sites | MEME E-value |
|---|---:|---:|---:|---:|---:|---:|---:|
| Baseline | 383 | 101 bp | 100 bp | 3 | 19 | 22 | 8.1e-19 |
| Extended sequences | 383 | 301 bp | 100 bp | 1 | 25 | 30 | 2.2e-26 |
| Full extended sequences | 383 | 301 bp | 301 bp | Not recovered | NA | NA | NA |
| Top 100 peaks | 100 | 301 bp | 100 bp | 1 | 20 | 23 | 4.8e-34 |
| Top 100 with complexity filtering | 99 | 301 bp | 100 bp | 1 | 21 | 22 | 1.1e-33 |

**Table explanation:** Sequence length represents the DNA extracted around each ChIP-Seq peak summit, while the discovery window represents the portion examined by MEME. RDRM rank indicates the position of the RDRM-like motif among the three reported motifs. Width represents the length of the discovered motif, sites indicates the number of contributing motif occurrences, and the E-value provides a measure of statistical significance. E-values obtained from different input datasets should be compared cautiously.

#### Selected Methodology

Based on the sensitivity experiments, the following methodology was selected:

- Select the 100 strongest ChIP-Seq peaks based on MACS3 signal value.
- Extract sequences extending 150 bp on either side of each peak summit, producing 301 bp sequences.
- Restrict primary motif discovery to the central 100 bp.
- Search for motifs between 10 and 25 nucleotides in length.
- Retain sequences without additional complexity filtering.
- Apply the same methodology independently to all three biological replicates.

The sensitivity experiments demonstrate that increasing the amount of input sequence data does not necessarily improve motif discovery. Selecting informative genomic regions and restricting the discovery window can improve recovery of a biologically relevant motif while reducing computational requirements.

### Biological Replicate Validation

The selected motif discovery methodology was applied independently to all three DdrO ChIP-Seq biological replicates. Each replicate recovered an RDRM-like motif as its highest-ranked MEME motif, with similar motif widths and numbers of contributing sites. Tomtom comparisons demonstrated strong similarity among the discovered motifs. A reference RDRM model was reconstructed using the 38 regulatory sequences reported in Table 2 of the published research paper. All three discovered motifs demonstrated strong similarity to this reconstructed reference, providing evidence that our methodology consistently recovered the regulatory sequence pattern described in the original study.

#### Independently Discovered Motifs

| Source | Consensus Sequence | Width | Sites | MEME E-value |
|---|---|---:|---:|---:|
| DdrO replicate 1 | `TDTTAYGYTATKWRCRTAAT` | 20 | 23 | 4.8e-34 |
| DdrO replicate 2 | `YTDTTAYGYTNTTRRCATAAY` | 21 | 23 | 8.4e-38 |
| DdrO replicate 3 | `TRTTAYGYTNTKDRCRTAA` | 19 | 22 | 3.2e-34 |
| Published RDRM reconstruction | `TTATGYYHTTARCRKAAY` | 18 | 38 | 1.2e-176 |

**Table explanation:** Consensus sequences use IUPAC ambiguity codes to represent conserved and variable nucleotide positions. Although the discovered motifs differ slightly in length and composition, they share a recognizable sequence pattern. The reconstructed published RDRM was generated from previously identified regulatory sequences using a different analytical configuration, so its E-value is not directly comparable with those of the discovered motifs.

#### Cross-Replicate Motif Comparison

| Comparison | Overlapping Positions | P-value | Q-value | Orientation |
|---|---:|---:|---:|---|
| Replicate 1 vs. replicate 2 | 20 | 4.17e-21 | 2.50e-20 | Forward |
| Replicate 1 vs. replicate 3 | 19 | 9.01e-26 | 5.41e-25 | Forward |

**Table explanation:** Tomtom compares nucleotide probability matrices rather than exact consensus sequences. The extensive overlap and small p-values indicate strong similarity between the discovered motifs, supporting the reproducibility of motif discovery across biological replicates.

#### Comparison with the Published RDRM

| Comparison | Overlapping Positions | P-value | Q-value | Orientation |
|---|---:|---:|---:|---|
| Replicate 1 vs. published RDRM | 18 | 3.57e-13 | 7.14e-13 | Forward |
| Replicate 2 vs. published RDRM | 18 | 2.12e-14 | 4.24e-14 | Forward |
| Replicate 3 vs. published RDRM | 17 | 2.11e-14 | 4.22e-14 | Forward |

**Table explanation:** Each discovered motif was compared with the reconstructed published RDRM using Tomtom. The alignments span nearly the entire 18-nucleotide reference motif, demonstrating substantial agreement with the regulatory sequence pattern described in the original research.

#### Scientific Limitations

Tomtom reported warnings concerning the small target motif databases, so the precise statistical significance estimates should be interpreted cautiously. Additionally, the ChIP-Seq datasets and reconstructed reference motif originate from the same published study, and the three biological replicates share an Input control. These results demonstrate computational reproducibility and agreement with published findings rather than independent experimental validation.

### Comparative Sequence Logos

Comparative sequence logos were generated to visualize the nucleotide preferences and sequence conservation of the three independently discovered DdrO-binding motifs alongside the reconstructed published Radiation and Desiccation Response Motif (RDRM). All three biological replicates exhibit a consistent pattern of conserved nucleotide positions, particularly T2, A3, G5, C13, A16, and A17, separated by regions of greater sequence variability. Position 8 exhibits particularly low information content across all four motifs. The strong visual agreement between the independently discovered motifs and the reconstructed published RDRM supports the Tomtom comparison results and demonstrates that our selected motif discovery methodology successfully recovered the principal sequence characteristics of the published regulatory motif.

![Annotated Comparative DdrO Binding Motifs](results/motif_logos_annotated.png)

**Figure explanation:** The four sequence logos represent the three independently discovered DdrO-binding motifs and the reconstructed published RDRM. The horizontal axis represents nucleotide positions aligned relative to the published motif, while the vertical axis represents information content in bits, calculated using a uniform nucleotide background. Taller letter stacks indicate greater sequence conservation, with a theoretical maximum of 2 bits per position. Individual letter heights reflect nucleotide probabilities within each stack. Nucleotides are represented by green (A), blue (C), orange (G), and red (T). The green annotations highlight shared conserved nucleotide preferences, while the amber annotation identifies the variable central position. The close correspondence among the four sequence logos provides visual evidence of biological replicate consistency and agreement with the published RDRM, although sequence similarity alone does not establish functional binding at every predicted motif occurrence.

### Genome-Wide Motif Enrichment

Genome-wide motif scanning using FIMO identified 704 predicted occurrences of the RDRM-like motif across the 3.28 million base pair genome of *Deinococcus radiodurans*, of which 31 satisfied an FDR threshold of 0.05. Approximately 33% of the 704 predicted motif occurrences overlapped DdrO ChIP-Seq peaks, even though these peaks occupied only 6–7% of the genome. The resulting motif enrichment values were 4.93-fold, 5.22-fold, and 5.19-fold for the three biological replicates, respectively, with an average enrichment of 5.11-fold. This consistent enrichment provides computational evidence that the discovered motif is preferentially associated with DdrO-binding regions rather than uniformly distributed throughout the genome. These findings support the biological relevance of the recovered RDRM-like motif, although predicted motif occurrences do not necessarily represent functional binding sites.

![Annotated Genome-Wide RDRM Motif Enrichment](results/motif_enrichment_annotated.png)

**Figure explanation:** The bar chart displays the fold enrichment of predicted RDRM occurrences within DdrO ChIP-Seq peaks for each biological replicate. The horizontal axis identifies the three replicates, while the vertical axis represents fold enrichment. Annotation 1 identifies the dashed horizontal reference line representing the expected enrichment of 1 under a uniform genomic distribution. Annotation 2 highlights the consistent approximately fivefold enrichment across all three biological replicates. Annotation 3 explains the disproportionate concentration of predicted motif occurrences within a relatively small fraction of the genome. Fold enrichment was calculated by dividing the percentage of predicted motif occurrences overlapping ChIP-Seq peaks by the percentage of the genome occupied by those peaks. The analysis used the motif discovered in replicate 1 to evaluate all three replicates, introducing a potential discovery bias for replicate 1. The enrichment values are descriptive measures rather than formal tests of statistical significance.

### Genomic Visualization of the ddrC Regulatory Region

The Integrative Genomics Viewer (IGV) was used to examine the relationship between DdrO binding and the Radiation and Desiccation Response Motif (RDRM) associated with the *ddrC* gene. All three DdrO ChIP-Seq biological replicates exhibit pronounced localized coverage enrichment, while the Input control displays minimal background signal. The MACS3 binding peaks overlap substantially across all three replicates, with closely aligned peak summits. The previously characterized *ddrC* regulatory motif and the computationally predicted FIMO motif coincide visually within all three binding regions. These observations provide complementary experimental and computational evidence supporting the association between the recovered RDRM-like motif and DdrO binding at a biologically relevant genomic location.

![Annotated IGV Visualization of the ddrC Regulatory Region](results/igv_ddrC_motif_annotated.png)

**Figure explanation:** The IGV screenshot displays the genomic region surrounding the *ddrC* regulatory motif on chromosome CP068791.1. Annotation 1 highlights the localized DdrO ChIP-Seq coverage enrichment across all three biological replicates. Annotation 2 identifies the minimal background coverage of the Input control, displayed using the same coverage scale. Annotation 3 identifies the overlapping MACS3 binding peaks (dark blue) and their summits (cyan). Annotation 4 identifies the previously characterized *ddrC* RDRM sequence (red) at genomic positions 4267–4286. Annotation 5 identifies the computationally predicted motif occurrence (orange) detected by FIMO using the motif discovered in replicate 1. The spatial agreement between the experimental binding regions, the known regulatory motif, and the computational prediction supports the biological relevance of our motif discovery methodology. However, ChIP-Seq does not establish protein-DNA binding at single-nucleotide resolution.

### Summary

The Motif Capstone successfully developed and tested a reproducible computational workflow for discovering and characterizing the Radiation and Desiccation Response Motif (RDRM) associated with DdrO binding in *Deinococcus radiodurans*. Five sensitivity experiments established an effective motif discovery methodology based on selecting the 100 strongest ChIP-Seq peaks, extracting 301 bp sequences centered on peak summits, and restricting primary motif discovery to the central 100 bp. Application of this methodology independently to three biological replicates recovered highly similar RDRM-like motifs, each demonstrating strong agreement with a reconstructed reference motif derived from 38 published regulatory sequences. Genome-wide FIMO scanning identified 704 predicted motif occurrences, including 31 satisfying an FDR threshold of 0.05, with an average descriptive enrichment of 5.11-fold within DdrO-binding regions. IGV visualization further demonstrated agreement between experimental binding evidence, the previously characterized *ddrC* regulatory motif, and our computational motif prediction. The complete workflow, including sensitivity testing, motif discovery, validation, visualization, and reporting, was automated using GNU Make and successfully tested for computational reproducibility.

This capstone completes our trilogy of experiments designed to partially reproduce the findings of Eugénie et al. (2021), [Characterization of the Radiation Desiccation Response Regulon of the Radioresistant Bacterium Deinococcus radiodurans by Integrative Genomic Analyses](https://doi.org/10.3390/cells10102536). ChIP-Seq identified candidate genomic locations of DdrO binding, RNA-Seq characterized transcriptional responses following altered DdrO regulation, and motif analysis recovered the principal sequence characteristics of the RDRM. Our RNA-Seq analysis identified 794 significantly differentially expressed genes common to edgeR and DESeq2, while functional enrichment suggested biological responses associated with environmental stress and DNA repair, although these enrichment results did not achieve statistical significance after multiple-testing correction. Despite using reduced sequencing depth and a single RNA-Seq time point, our three experiments successfully reproduced several principal biological findings of the published study. This represents a successful partial computational reproduction rather than a complete replication or independent experimental validation of the original research. The individual workflows now provide a reproducible foundation for our next investigation in spring 2027, integrating ChIP-Seq binding evidence, differential gene expression, and regulatory motif predictions at the individual gene level to reconstruct and evaluate the DdrO regulon.