# Brief

<!-- Claude Code keeps this current. Change scope only after the user agrees, and record why in decisions.md. -->

Created 2026-12-01 in the v0.1 repo (now `bulk-rnaseq-v01`, archived). Carried over 2026-12-04 to this repo, made from template v0.2.

## Question

The project asks two questions.

1. **Biology.** How does dexamethasone change gene expression in human airway smooth muscle cells, with donor-to-donor variation handled by blocking on donor in a paired design? Do the results reproduce what Himes et al. 2014 published: mapping statistics, the full differential expression results, and the Gene Ontology clusters? Agreement is expected in principle, not exactly. Himes et al. used TopHat and Cufflinks/Cuffdiff on hg19 with RefSeq annotation and compared dex with untreated without a donor term, so gene-level counts, the reference and the model all differ here. The comparison is on direction, size and ranking of effects and on overlap of gene sets, and differences are explained rather than forced away.
2. **Pipeline engineering.** Can one documented command (if possible) take raw FASTQ through QC, exploratory analysis, differential expression and pathway analysis, reproducibly? Reproducibility includes reuse: the pipeline should run on a wide range of bulk RNA-seq datasets. Agreed minimum for this phase: a new paired-end human or mouse dataset runs by changing `config/` only.

## Data

| Dataset | Source | Location (see config/) | Notes |
|---|---|---|---|
| Himes airway, dex vs untreated subset (8 runs: SRR1039508, 509, 512, 513, 516, 517, 520, 521) | Himes et al. 2014 (PMID 24926665, DOI 10.1371/journal.pone.0099625). GEO GSE52778, SRA SRP033351, BioProject PRJNA229998 | Path key to be set. Internal NVMe on `studio` during the phase, cold storage at close | 4 donors × 2 conditions (1 µM dex for 18 h, or vehicle). Illumina TruSeq, 75 bp paired-end, HiSeq 2000. About 25.0 GB FASTQ (Seqout, 2026-11-19). Public. Use only `_1`/`_2` files; SRR1039513, 516, 520 and 521 also list a third unsuffixed file (probably orphan reads). ERCC Mix 1 spike-ins: the paper says only three samples contained them, and the `ercc_mix` flag differs between samples; check in QC. Run list to be confirmed against the `airway` sample table. |
| GENCODE Release 50, GRCh38.p14: genome FASTA, matching GTF, `gencode.v50.metadata.HGNC` | GENCODE (same gene set as Ensembl 116) | Path key to be set. Master copy in cold storage, NVMe copy for runs | UCSC-style names (`chr1`, ...). Primary assembly (decided 2026-12-08, see `decisions.md`). No ERCC sequences: whether to add them for QC is open. `SOURCE.md` and `md5sums.txt` alongside. Exact file names checked at download. |
| Himes et al. 2014 published results (benchmark) | Paper Table 1 and supporting Tables S1 to S4 (DOCX), PMC4057123 | `docs/notes/himes-2014-benchmarks.md` for methods and Table 1; supporting tables to be downloaded and converted into `benchmarks/himes2014/`, with a README giving the source and CC BY attribution (decided 2026-12-10) | S1: read counts and mapping per sample. S2: mapped bases by annotation type. S3: the 316 DE genes (BH-adjusted p < 0.05). S4: DAVID functional annotation clusters. hg19 coordinates and older gene symbols: match on current symbols. Open access (CC BY). |
| The `gse` object from Bioconductor `airway` 1.30.0 (Salmon, GENCODE 29, GRCh38): counts and sample table | Bioconductor | Fetched once into a small benchmark file in the repo, with source and MD5 (decided 2026-12-08; `gse` chosen 2026-12-10) | Validation of the counting step: counts for what appear to be the same 8 runs, matched on unversioned Ensembl gene IDs. |

## Scope

- In scope:
  - FASTQ download with `nf-core/fetchngs` from a list of accessions in `config/` (optional stage), and a reference download script written in this phase. Both keep a data manifest (accessions, URLs, sizes, MD5) and verify checksums. Changed 2026-12-05, see `decisions.md`.
  - `nf-core/rnaseq` with `-profile test`, then on the 8-sample subset (release and aligner route to be decided).
  - QC, including the ERCC spike-in check.
  - Exploratory data analysis: library sizes, sample distances, PCA, donor and treatment effects, outliers. EDA runs in the `targets` downstream pipeline.
  - Differential expression with DESeq2 and limma, with donor in the model.
  - Pathway and Gene Ontology analysis.
  - Comparison with the Himes published results (mapping statistics, DE genes, GO clusters) and with the `airway` counts. The comparison code is generic and switched on per dataset in `config/` (`benchmarks`, off by default). Changed 2026-12-06.
  - A Quarto report.
  - Generality: dataset-specific settings (samplesheet, sample metadata, design and contrasts, reference paths) in `config/`, with no accessions, sample names or paths in the code. A new paired-end human or mouse dataset must run by changing `config/` only.
  - Containers with pinned images: the R stage runs in the amd64 project image for CI and release (changed 2026-12-08); interactive development runs in Positron on `ubuntu-pc` over Remote SSH, in the same linux-64 `analysis` environment (changed 2026-12-09). CI tests every stage on small Himes-derived test data; the full Himes run is the check before each tagged release. Changed 2026-12-06.
- Out of scope:
  - Controlled-access data.
  - The rest of GSE52778 beyond the dex vs untreated subset.
  - Single-end data, other organisms and complex designs. These are listed in the report as limitations.
  - Variant calling and a custom workflow (later projects).

## Approach

Stages, chained by Pixi tasks (`decisions.md`, 2026-12-05): FASTQ download (`nf-core/fetchngs`, optional) and reference download (script) → `nf-core/rnaseq` → downstream R `targets` pipeline (EDA, DE, pathways, benchmarks) ending in the Quarto report.

Open choices, in the order they block work:

1. The 8 runs checked against the `airway` sample table.
2. Whether to add ERCC sequences to the reference for QC.

Steps. Mark each one **[user]** (logic, which the user writes) or **[Claude drafts]** (plumbing, which the user reviews):

1. <step [user | Claude drafts]: inputs → outputs, tool. Check: <how we know it worked>>

## Success criteria

- One documented command reproduces the results from raw data (or counts). If one command proves impractical, the fewest documented commands, with the reason recorded in `decisions.md`.
- A second paired-end human or mouse dataset could be run by changing `config/` only.
- A Quarto report covers QC, EDA, DE and pathways, compares results with Himes et al. 2014 and the `airway` counts, and explains decisions, differences and limitations.
- A data manifest with accessions and checksums, and download scripts that verify MD5s.
- Every stage passes in CI on small test data, with pinned containers. The full Himes run, recorded in `status.md` with host and commit, is the check before each tagged release.
- A README with question, data source and accessions, how to run, and a results summary.
- A tagged release, a one-page write-up of method choices, and a short write-up for the portfolio site.

## Risks

- Third unsuffixed FASTQ file in 4 runs: use only `_1`/`_2`, and record it in the manifest.
- ERCC spike-ins in only some samples: check in QC before they affect normalisation.
- Gene symbols differ between hg19 RefSeq and GENCODE 50: match on current symbols when comparing with Himes et al.
- amd64 images under Rosetta on the Macs: a Rosetta failure means the job runs on `ubuntu-pc`.

## Portfolio notes

This project should show sound experimental design (blocking on donor in a paired design), standard bulk RNA-seq practice from raw reads to pathways, and the habit of checking results against a published study and an independent reference, explaining where and why they differ. It should also show reproducible, reusable engineering: config-driven runs, a lockfile, containers, CI and documented data provenance. It formalises earlier GTEx RNA-seq work in R (GLM-NB, SVA) in a public, reproducible form.
