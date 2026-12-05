# Decisions

<!-- Claude Code adds entries as decisions are made. Newest first. -->

Entries dated 2026-12-01 were made in the v0.1 repo (`bulk-rnaseq-v01`, archived) and carried over on 2026-12-04.

## Learned tasks (Claude may automate)

None yet. Add a task here when the user says they can do it themselves.

## 2026-12-05: Pixi tasks chain the pipeline stages

- Decision: The one documented command is a Pixi task (`pixi run all`, name to be set), which chains stage tasks with `depends-on`: FASTQ download (fetchngs, optional), reference download, `nf-core/rnaseq`, downstream (`targets`). There is no separate shell wrapper unless a stage needs argument handling that Pixi tasks cannot provide.
- Why: Pixi already runs the environment and the `test` task chain. Pixi stops a chain at the first failing task and returns that task's exit code. Checked on 2026-12-05 with Pixi 0.85.0 in a scratch workspace: a task that exited 3 stopped the chain, the dependent task did not run, and `pixi run` exited 3. Each stage resumes itself (Nextflow `-resume`, `targets` skips targets that are up to date), so the chain does not need its own resume logic.
- Alternatives rejected: a bash wrapper function with `set -euo pipefail` and a resume flag (duplicates what Pixi and the stage tools already do); Snakemake or Nextflow as the outer orchestrator (adds a layer around nf-core/rnaseq for little gain).

## 2026-12-05: `targets` runs the downstream analysis and the Quarto report

- Decision: Everything after counts (EDA, DESeq2 and limma, pathways and GO, comparison with Himes et al. and `airway`) is an R `targets` pipeline, with the Quarto report rendered as a target (`tarchetypes::tar_quarto()`). This settles where EDA sits in the one-command pipeline (open choice 4 in `brief.md`).
- Why: `targets` caches each step and re-runs only what changed, which suits iterative analysis code and makes the downstream part reproducible on its own.
- Alternatives rejected: a small Nextflow workflow calling R scripts (one tool fewer, but clumsier caching and iteration for analysis code); plain R scripts run in order (no caching or dependency tracking).

## 2026-12-05: nf-core/fetchngs downloads the FASTQ; a custom script downloads the reference

- Decision: FASTQ files come from `nf-core/fetchngs` (release to be decided), given a list of accessions from `config/`. Its MD5 checks and metadata serve as the data manifest for the reads, and its samplesheet output feeds `nf-core/rnaseq`. The GENCODE 50 reference is downloaded by a script the user writes, with `SOURCE.md` and MD5 verification. The download stage is optional, so a dataset with local FASTQ can start at `nf-core/rnaseq`.
- Why: fetchngs takes accessions in, checks checksums, and writes an rnaseq-ready samplesheet, which matches the accession-to-results command in the README. It does not fetch references, so the reference still needs a script. Agreed by the user; this narrows the brief's "download scripts for the reference and the FASTQ" to the reference only.
- To check: how fetchngs handles the third unsuffixed FASTQ file in SRR1039513, 516, 520 and 521.
- Alternatives rejected: a custom FASTQ download script (more learning about the ENA API, but duplicates a maintained tool).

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
