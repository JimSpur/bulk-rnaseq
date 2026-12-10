# Decisions

<!-- Claude Code adds entries as decisions are made. Newest first. -->

Entries dated 2026-12-01 were made in the v0.1 repo (`bulk-rnaseq-v01`, archived) and carried over on 2026-12-04.

## Learned tasks (Claude may automate)

None yet. Add a task here when the user says they can do it themselves.

## 2026-12-10: Benchmark file formats

- Decision: Tab-separated text without quotes or row names, IDs as a named first column (`geneID`, `runID`): counts gzipped (`gse_counts.tsv.gz`), sample table plain. Provenance in `gse_metadata.tsv` as `key`/`value` rows, with every value taken from the object or the script's variables, not typed in. Provenance fields: GENCODE source, release, genome; Salmon and tximeta versions; index SHA-256; count type; source URL; `airway` and Bioconductor versions; tarball MD5; fetch date. Counts keep versioned gene IDs; versions are stripped when matching (see below). Chosen by the user.
- Why: readable by eye, by R and by other tools; gzip keeps counts at about 0.8 MB. Named ID columns avoid the one-column-short header that `write.table()` writes with row names.
- Alternatives rejected: `.rds` (R only, unreadable on GitHub); CSV (no advantage); the whole `metadata(gse)` (large, mostly per-sample Salmon internals, recoverable from the tarball via URL and MD5).

## 2026-12-10: Benchmark files committed under `benchmarks/`

- Decision: The `gse` counts, sample table and provenance file are committed under `benchmarks/airway/` (counts as gzipped text, about 0.8 MB at 3 decimals, measured 2026-12-10). The Himes 2014 supporting tables can go in `benchmarks/himes2014/`. Each folder gets a README with source, attribution and license: `airway` 1.30.0 `DESCRIPTION` says `License: LGPL` (no version), author Michael Love; the Himes paper is CC BY. The top-level README notes that `benchmarks/` holds third-party data under its own licenses, not the repo's MIT license. Chosen by the user.
- Why: CI and every run use the same fixed numbers with no run-time dependency on Bioconductor; a benchmark is a small test fixture, not input data, so it stays out of the ignored `data/`.
- Alternatives rejected: fetching at run time (24 MB per run and in CI, fails if Bioconductor is down, would reverse the 2026-12-08 decision); un-ignoring a subfolder of `data/` (blurs the never-commit rule).

## 2026-12-10: Check the tarball MD5 against Bioconductor's `PACKAGES` index

- Decision: The benchmark script downloads `PACKAGES` from the same Bioconductor 3.22 `contrib/` folder into `tempdir()`, reads `Package`, `Version` and `MD5sum` with `read.dcf()`, and stops before `untar()` if the `airway` version or MD5 differs from `airway_version` and `tools::md5sum(tarball_path)`. The MD5 is stored in a variable before `untar()` and written to the provenance file from there. The script also stops if `airway` is missing from the index. Written by the user; all checks written and run 2026-12-10.
- Why: the published MD5 shows the download is complete and is the released file; recording it pins the source of the counts.
- Alternatives rejected: reading `PACKAGES` straight from a `url()` connection (no saved copy); the `curl` package (nothing here needs it); comparing the hashes by eye.

## 2026-12-10: Benchmark against `gse`, matched on unversioned gene IDs

- Decision: The benchmark uses the `gse` object from `airway` 1.30.0 (Salmon 0.14.1, GENCODE 29, GRCh38, tximeta; confirmed from `metadata(gse)`). Genes are matched to the pipeline's GENCODE 50 output on Ensembl gene IDs with the version suffix removed. Chosen by the user.
- Why: `gse` is newer and closer to `star_salmon` (Salmon, GRCh38, GENCODE) than the `airway` object. Checked 2026-12-10: `gse` has no `_PAR_Y` rows, and stripping versions gives no duplicate IDs. Genes added, retired or merged between GENCODE 29 and 50 will not match; count them when comparing.
- Alternatives rejected: the `airway` object (integer counts, older aligner and annotation, provenance not checked).

## 2026-12-09: `airway` 1.30.0 from the Bioconductor 3.22 URL

- Decision: The benchmark script fetches `airway` 1.30.0 from `https://bioconductor.org/packages/3.22/data/experiment/src/contrib/airway_1.30.0.tar.gz` (URL checked: HTTP 200 on 2026-12-09) and loads the `.rda` files from the untarred source without installing the package. Version and Bioconductor release are set in variables, and the tarball MD5 is recorded with the output.
- Why: Bioconductor 3.22 matches the environment (R 4.5, DESeq2 1.50), so the stored `SummarizedExperiment` objects load with the classes they were saved with. A versioned URL keeps fetching the same file; the `/release/` URL changes at each Bioconductor release.
- Alternatives rejected: `airway` 1.34.0 (Bioconductor 3.24, current; newer than the environment); the `/release/` URL.

## 2026-12-09: Script folders

- Decision: One-off scripts the user runs by hand go in `scripts/` (first: `scripts/fetch_airway_benchmark.R`). Functions the `targets` pipeline calls go in `R/`. Scripts called by a workflow rule, process or Pixi task go in `workflow/scripts/`. The GENCODE reference download script is a pipeline stage, not a one-off. Proposed by Claude; the user put the `airway` script in `scripts/`.
- Why: Split by who runs the script. `_targets.R` sources `R/` by default, and Snakemake's docs recommend `workflow/scripts/`.
- Alternatives rejected: `src/`, which usually means an importable package.
- Cross-phase candidate: the hub `conventions.md` layout lists no script folders.

## 2026-12-09: Native osx-arm64 R stage via a source-built `r-base64url`

- Decision: Bring the `analysis` environment back to osx-arm64, so the R stage and Positron run natively on the Macs through Pixi. Build `r-base64url` 1.4 for osx-arm64 only from its CRAN source with Pixi's preview `pixi-build-r` backend, as a path source dependency; every other package comes from conda-forge and bioconda as before. linux-64 (CI, the project image, release) keeps conda-forge's `r-base64url`. When this is in the repo, it replaces the `ubuntu-pc` Remote SSH route below for day-to-day work, and the 2026-12-06 "native, container, compare, CI" order returns: native osx-arm64 results are compared with the amd64 image within tolerance. Proposed by the user; brought into the repo on 2026-12-09 (user said "apply").
- Evidence (scratch spike on the Studio, 2026-12-09, Pixi 0.85.0): a workspace with `preview = ["pixi-build"]` and `r-base64url = { path = "pkgs/base64url" }`; the package folder holds the CRAN `base64url_1.4.tar.gz` source plus a `pixi.toml` naming `pixi-build-r` and `[package.host-dependencies] r-base = "4.5.*"`. Without that pin the backend built against R 4.6 and the solve failed. Pixi preferred the source package over conda-forge's broken build. `targets`, `tarchetypes`, `quarto`, `tximport`, `DESeq2` and `limma` all load on `aarch64-apple-darwin20.0.0`, and Quarto 1.11.9 runs. Every R and Bioconductor version in the spike lock matches the repo's linux-64 lock (R 4.5.3, targets 1.12.1, DESeq2 1.50.2, limma 3.68.5, tximport 1.38.2, tarchetypes 0.14.2, r-quarto 1.5.1, secretbase 1.4.0).
- In the repo (`9d2d727`): `vendor/r-base64url/` holds the unmodified CRAN source (all files match its `MD5` list; no `.o`/`.so`) plus a Pixi package manifest; `vendor/SOURCE.md` gives source, GPL-3 licence (`vendor/GPL-3.txt`) and removal steps. `pixi.toml` sets `preview = ["pixi-build"]`, drops the linux-64-only limit on the `analysis` feature and adds `r-base64url = { path = "vendor/r-base64url" }` under `[feature.analysis.target.osx-arm64.dependencies]`. After `pixi lock`, the `default` environments and `analysis` linux-64 are package-for-package unchanged, and all 118 R, Bioconductor and Quarto packages in `analysis` match between osx-arm64 and linux-64 except the source-built `r-base64url`.
- Found in the trial: `pixi install --locked` fails ("lock file not up-to-date") when the vendored folder is missing, for any environment and platform, because the lock records the source package; with the folder present a linux-64 install needs no build. So `.dockerignore` adds `!vendor` and `containers/Dockerfile` copies `vendor/` before `pixi install`. CI's whitespace check failed on CRAN's vignette HTML, so `.gitattributes` exempts `vendor/**` to keep the source byte-for-byte.
- Checked by the user on the Studio, 2026-12-09: `pixi install --locked -e analysis` builds the package, and `library(targets)` and `library(DESeq2)` load on `aarch64-apple-darwin20.0.0`; Positron's Pixi `analysis` R 4.5.3 console reports the same platform; `docker build --platform linux/amd64` passes; CI green on `9d2d727`. Still open: the native-versus-container tolerance check, once the R stage has outputs.
- Cost: `pixi-build` is a preview feature and may change between Pixi versions; the Pixi pin (`requires-pixi`, CI `pixi-version`) protects against surprise changes. A vendored copy of third-party source.
- Alternatives rejected: the `ubuntu-pc` Remote SSH route as the long-term setup (works, but means developing in a second clone on another machine); waiting for a conda-forge fix (still worth reporting upstream); a linux-aarch64 image (no `r-secretbase` build).

## 2026-12-09: Development runs of nf-core/rnaseq on the Studio use the arm64 profile

- Decision: On the Studio, development runs of `nf-core/rnaseq` 3.28.0 use `-profile docker,arm64`, which runs native ARM containers (Seqera Wave community images) for every step of the `star_salmon` route, with no Rosetta. CI and the release run stay amd64. The full Himes run gets its own arm64-versus-amd64 comparison before arm64 results are trusted for it. Agreed by the user.
- Why: on the pipeline's `test` profile (Studio, 2026-12-09), `star_salmon/salmon.merged.gene_counts.tsv` was identical between `-profile test,docker,arm64` and `-profile test,docker,emulate_amd64` (empty `diff`), and STAR_ALIGN was 20 to 30% faster per sample on arm64 (for example 53.7 s against 1 min 7 s for WT_REP1). Running natively avoids Rosetta failures like the frozen Positron R kernel. The user's rule: prefer native, then OrbStack amd64.
- Caveats: nf-core calls the arm64 profile experimental and only tested by hand (3.28.0 usage docs). The test data is tiny yeast data, so the timings are mostly startup cost. ARM containers still run inside OrbStack's virtual machine, so its memory limit applies: STAR needs about 38 GB for a human genome (nf-core docs), so OrbStack on the Studio needs about 48 GB.
- Alternatives rejected: amd64 containers under Rosetta for development (slower, and Rosetta can fail); QEMU (slow).
- Cross-phase candidate: prefer native arm64 (for example nf-core's `arm64` profile) for development on the Macs, then OrbStack amd64 under Rosetta; never QEMU.

## 2026-12-09: Interactive R in Positron runs on `ubuntu-pc` over Remote SSH

Superseded the same day for day-to-day work by the native osx-arm64 R stage (entry above); the `ubuntu-pc` route remains a fallback.

- Decision: For interactive R work in Positron, use a clone of the repo on `ubuntu-pc` with the `analysis` Pixi environment installed natively (`pixi install --locked -e analysis`), and connect from the Mac with Positron's Remote SSH. The project image, CI and release are unchanged (linux-64 only). Agreed by the user.
- Why: every route that keeps R on the Mac failed (checked 2026-12-09, Positron 2026.11.1):
  - amd64 image as a Positron dev container under Rosetta (OrbStack): Positron found R 4.5.3, but its R kernel (ark 0.1.252) froze right after the handshake (no CPU time, empty kernel log, marked offline for a lost heartbeat). Plain `R` and `ark --version` worked in the same container. Probably Rosetta; not confirmed.
  - Native osx-arm64: the only R 4.5 osx-arm64 build of `r-base64url` (needed by `targets`) is still the broken `r45hbe92478_1008`.
  - A linux-aarch64 image: `pixi lock` fails because `r-secretbase` (needed by `targets` 1.12) has no linux-aarch64 build on conda-forge.
- Cost: development happens in a second clone on another machine, which differs from the "don't edit that clone" rule for run clones.
- Alternatives rejected: the amd64 image under QEMU instead of Rosetta (slow); waiting for conda-forge fixes.
- To do: open an issue on the conda-forge `r-base64url` feedstock about the osx-arm64 build. When it is fixed, revisit native R on the Macs.
- Cross-phase candidate: the hub conventions say Positron runs natively through Pixi, which is not true for R in this phase.

## 2026-12-08: airway counts are a benchmark file, not a Pixi package

- Decision: Drop `bioconductor-airway` from the environment. Fetch the `airway` counts and sample table once, with a one-off script, into a small compressed benchmark file in the repo, with its source, version and MD5 recorded. The pipeline's benchmark inputs point to that file. Agreed by the user.
- Why: Bioconda data packages download their data in a post-link script, which Pixi skips unless `run-post-link-scripts` is enabled (a security setting, and needed again in CI and the image). The counts are expected to be small (8 samples, about 60,000 genes, likely about 1 MB compressed; to be checked when fetched).
- Alternatives rejected: enabling post-link scripts for the workspace, CI and image.

## 2026-12-08: The R stage runs only in the amd64 project image, on the Macs too

- Decision: The `analysis` Pixi feature (R, Bioconductor, `targets`, Quarto) is linux-64 only and installs only in the `analysis` environment, used by the project image and CI. On the Macs the R stage runs in that image under Rosetta (OrbStack). The host `default` environment has only the `orchestration` feature (Nextflow, Snakemake, Python). This replaces the 2026-12-06 order "native osx-arm64 first, then container, then compare". Agreed by the user.
- Why: conda-forge's only osx-arm64 build of `r-base64url` 1.4 for R 4.5 (`r45hbe92478_1008`), a dependency of `targets`, ships unbuilt source (no `Meta/` or `libs/`), so `targets` won't load natively (checked 2026-12-08). Waiting for a fixed build could take long. Running in the image also removes the native-vs-container comparison step. R is pinned to 4.5 because `r-quarto` has no R 4.6 build yet.
- Cost: R work on the Macs is slower under Rosetta than native.
- Alternatives rejected: installing base64url from the CRAN archive with a macOS-only Pixi task (unlocked workaround); waiting for a feedstock fix; R 4.4 (older Bioconductor).
- Cross-phase candidate: the 2026-12-06 container-layout note in the hub `docs/notes.md` assumed native-first development; it should now say the R stage is container-only.

## 2026-12-08: GENCODE 50 primary-assembly reference files

- Decision: Use the GENCODE 50 primary-assembly genome FASTA (`GRCh38.primary_assembly.genome.fa`) with its matching primary-assembly GTF, not the ALL-regions (CHR plus patches, haplotypes and scaffolds) files. Exact file names to be checked at download. Agreed by the user.
- Why: The ALL-regions files add alternative haplotypes and patches that largely duplicate primary-chromosome sequence. Reads from those regions become multi-mappers: STAR can't place them uniquely, and Salmon splits them across copies, which lowers counts for the affected genes. GENCODE and nf-core recommend the primary assembly for alignment.
- Alternatives rejected: ALL regions (inflated multi-mapping without an alt-aware aligner); the CHR-only files (drop unplaced scaffolds that some reads genuinely come from).

## 2026-12-08: Pin nf-core/fetchngs 1.13.0

- Decision: Download FASTQ with `nf-core/fetchngs` 1.13.0 (`-r 1.13.0`), the latest release (15 Sep 2026, checked on GitHub 2026-12-08). Agreed by the user.
- Why: A pinned release makes the download stage reproducible.
- Alternatives rejected: unpinned or `dev`.
- Third unsuffixed FASTQ file: `bin/sra_runinfo_to_ftp.py` (line 70) keeps the last two entries of ENA `fastq_ftp`, then asserts they end in `_1`/`_2`. For all four affected runs (SRR1039513, 516, 520, 521) ENA lists the unsuffixed file first (ENA `filereport` queries, 2026-12-08, by the user and confirmed by Claude for SRP033351), so it is dropped and each run downloads as paired. The other four runs in the subset list only `_1` and `_2`. If ENA ever listed the unsuffixed file last, the asserts would stop the run rather than mis-download it.

## 2026-12-08: Repo stays public during development

- Decision: Keep the repo public while it is built, with a status line at the top of the README ("under early development"). Agreed by the user.
- Why: The commit history shows how the work was done, which is part of the portfolio. GitHub Actions minutes are unlimited on public repos. The no-secrets and no-machine-paths rules apply whether the repo is public or private.
- Alternatives rejected: private until the first release tag (hides the build history and limits CI minutes).

## 2026-12-08: Pin nf-core/rnaseq 3.28.0

- Decision: Run `nf-core/rnaseq` at release 3.28.0 (`-r 3.28.0`), the latest release (12 Nov 2026, checked on GitHub 2026-12-08). Agreed by the user.
- Why: Pinning the release makes runs reproducible; the latest release has the current tool versions and fixes, and it keeps `star_salmon` as the default route.
- Alternatives rejected: an older release (no reason to start behind); `dev` or unpinned (not reproducible).

## 2026-12-08: nf-core/rnaseq aligner route is STAR + Salmon (`--aligner star_salmon`)

- Decision: STAR aligns to the genome; Salmon quantifies from the STAR transcriptome BAM. Gene-level counts are imported into R with `tximport`. This is the pipeline default (`aligner = 'star_salmon'`, checked in the 3.28.0 `nextflow.config` on 2026-12-08). Agreed by the user.
- Why: STAR's genome BAMs feed the alignment QC (mapping rates, RSeQC/Qualimap read distribution) needed to compare with Himes Tables S1 and S2. Salmon handles multi-mapping reads statistically and gives counts plus effective lengths for `tximport`, which DESeq2 and limma use. It is the nf-core recommended route, so it is the best tested.
- Alternatives rejected: Salmon pseudo-alignment only (fast, but no BAM, so no mapping statistics for the Himes comparison); `star_rsem` (similar result, slower); HISAT2 (lower memory, but no quantification in this route).
- Cost: the STAR GRCh38 index needs about 32 GB RAM to build (guide, not checked here). Build it on the Studio, never on the 16 GB laptop.

## 2026-12-06: CI tests every stage on small test data; the full run is the release check

- Decision: Every stage is green in CI. `nf-core/fetchngs` is tested on its own: a check that the ENA API answers, then a fetchngs run on one tiny public run. `nf-core/rnaseq` and the R stage run on small Himes-derived test data (downsampled, or reads from a small region such as chr22 plus known dex-responsive loci) with a matching small reference, read through a samplesheet of URLs from a test-data repo or a cloud bucket (which one is open) and checked against MD5s. `nf-core/rnaseq` runs with this repo's own config and params on top of the test inputs, so CI tests the project's configuration. The full Himes run is not in CI: it runs on the Studio and is recorded in `status.md` (host, commit) before each tagged release. Made in a chat on 2026-12-06 and agreed by the user.
- Why: A full human index can't be built on a CI runner, and tiny human paired-design datasets are rare. Himes-derived test data keeps the paired design and the benchmarks testable, and passes through the same import, DE and report code as the real run. Layering the project's config on the test run catches config errors in minutes.
- Alternatives rejected: end to end on a design-matched public dataset (rare, and still needs a small reference); nf-core's built-in test profiles plus an `airway` subset for the R stage (leaves the Salmon-to-`tximport` import untested and tests nf-core's config, not this repo's); the full dataset in CI (too large and slow for a free runner).
- Cross-phase candidate: every phase tests every stage in CI on test data derived from its own data, hosted outside git (see the hub `docs/notes.md`).

## 2026-12-06: The R stage runs in the project image for CI and release

- Decision: The R stage (`targets` + Quarto) runs on the host through Pixi during development (`pixi run downstream`) and inside the amd64 project image for CI and the tagged release (`pixi run downstream-container`). Development order on the Mac: run natively on osx-arm64; build the amd64 image and run the stage in it under Rosetta; compare native and container outputs within tolerance (same significant gene sets, statistics within about 1e-6); then CI. The image is built from a Pixi `analysis` environment (R, Bioconductor, `targets`, Quarto) without Nextflow and Java; the host `default` environment is `analysis` plus `orchestration` (Nextflow), in one solve group. The Dockerfile builds from the repo root (`-f containers/Dockerfile`, with `.dockerignore`): `pixi install --locked` in a build stage, copied into an `ubuntu:24.04` final stage. `nf-core/rnaseq` keeps its own images. Made in a chat on 2026-12-06 and agreed by the user.
- Why: Otherwise nothing in the pipeline is containerised, and the conventions ask for pinned containers. Host runs keep everyday work fast. Comparing native and container outputs on the Mac covers the osx-arm64 versus linux-64 difference that Linux CI can't see. Leaving Nextflow out keeps Java out of an image where no task runs Nextflow; one solve group keeps host and image on the same versions.
- Alternatives rejected: Pixi only for the R stage (system-level differences untested, containers rule not met); the R stage always in the container (an image rebuild for every package change, slow under emulation); a macOS CI runner; the whole `default` environment in the image; separate solve groups; Nextflow itself in a container (revisit for the cloud phase).
- Cross-phase candidate: the Pixi feature split, the Dockerfile layout and the native, container, compare, CI order for `bio-project-template` and the conventions (see the hub `docs/notes.md`).

## 2026-12-06: Benchmarks are optional, set per dataset in config

- Decision: The comparisons with published results (Himes et al. 2014) and reference counts (`airway`) are generic, optional parts of the R stage. Each dataset's config names the inputs (file, ID column, fold-change and adjusted-p columns, reference count source) or sets `benchmarks: null`, the default for a new dataset. `_targets.R` adds the benchmark targets only when `benchmarks` is set; the report's benchmark section is a child document included only when results exist. Converting the Himes supporting tables (DOCX) to clean CSVs, with updated gene symbols, is a one-off step outside the pipeline. CI runs the R stage twice on the test data: with benchmarks on, and with `benchmarks: null`. Made in a chat on 2026-12-06 and agreed by the user.
- Why: The Himes comparison must run in the real Himes analysis, so a test flag would switch it off where it matters most. Generic code and config inputs let other datasets with published results use it, and datasets without them get a clean report. The second CI run checks the "new dataset by `config/` only" criterion directly.
- Alternatives rejected: a test-profile flag; Himes-specific code in the main pipeline; skipping targets at run time with `tar_skip()`.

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
