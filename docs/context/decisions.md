# Decisions

<!-- Claude Code adds entries as decisions are made. Newest first. -->

Entries dated 2026-12-01 were made in the v0.1 repo (`bulk-rnaseq-v01`, archived) and carried over on 2026-12-04.

## Learned tasks (Claude may automate)

None yet. Add a task here when the user says they can do it themselves.

## 2026-12-04: Restart from template v0.2

- Decision: The v0.1 repo was renamed `bulk-rnaseq-v01` and archived on GitHub. This repo was created from `bio-project-template` v0.2. The brief, the decisions below and `docs/notes/himes-2014-benchmarks.md` were carried over.
- Why: the v0.1 repo had no code beyond the template, only design notes, and its `CLAUDE.md` and context files used the old split of ownership between Claude Code and a Claude Project. Starting from v0.2 was simpler than migrating.
- Alternatives rejected: migrating the v0.1 repo file by file; deleting it (archiving keeps the history and can be undone).

## 2026-12-01: Remote execution follows the machine plan (closed 2026-12-04)

- Decision: Pipeline runs happen on `studio`, launched locally or over SSH, with raw FASTQ, intermediates and `work/` on its internal NVMe. `ubuntu-pc` runs native amd64 tests of the pipeline and containers, and holds cold storage.
- Why: the v0.1 template `CLAUDE.md` said large data and `work/` stay on the PC, which no longer matched the machine plan.
- Closed: template v0.2 no longer says where data lives; its `CLAUDE.md` gives only the general steps for runs on another machine. Nothing left to propose.
- Alternatives rejected: running the pipeline on the PC as the v0.1 template described.

## 2026-12-01: Exploratory data analysis is in scope

- Decision: The phase includes exploratory data analysis before differential expression: library sizes, sample distances, PCA, donor and treatment effects, and outliers. The Quarto report covers it alongside QC, DE and pathways. How EDA fits into the one-command pipeline is still open.
- Why: In a paired design, EDA shows whether donor or treatment drives most of the variation and catches outlier samples before they distort the model. It is standard practice ahead of DE.
- Alternatives rejected: Leaving EDA implicit in QC (MultiQC covers read and alignment quality, not sample-level structure in the counts).

## 2026-12-01: Generality level for "any bulk RNA-seq dataset"

- Decision: For this phase, a new paired-end human or mouse dataset must run by changing `config/` only. Single-end data, other organisms and complex designs are listed as limitations.
- Why: Covers the most common public bulk RNA-seq datasets and keeps the phase within budget. Agreed by the user.
- Alternatives rejected: Himes-only pipeline (fails the design goal of reuse); full generality across library layouts, organisms and designs (too large for the budget).

## 2026-12-01: Benchmark the biology against Himes et al. 2014's published results

- Decision: The results should reproduce, in principle, the published mapping statistics (Table S1), DE genes (Table 1, Table S3) and GO clusters (Table S4). The comparison is on direction, size, ranking and overlap, not exact values. The `airway` counts remain the check on the counting step.
- Why: The paper is the scientific reference for this dataset. Exact agreement is not expected because the tools (TopHat/Cufflinks/Cuffdiff vs nf-core/rnaseq with DESeq2/limma), reference (hg19 RefSeq vs GENCODE 50 on GRCh38) and model (no donor term vs donor blocking) all differ. Details in `docs/notes/himes-2014-benchmarks.md`.
- Alternatives rejected: Validating only against the `airway` counts (checks counting, not the biological conclusions).

## 2026-12-01: Two-part project question

- Decision: The brief asks a biology question (dex response in ASM cells with donor blocking, compared with Himes et al. 2014) and a pipeline-engineering question (one documented command where possible, reusable across bulk RNA-seq datasets).
- Why: The phase has both a scientific and a portfolio-engineering purpose, and each needs its own success criteria.
- Alternatives rejected: A single combined question.
