# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-10 (evening), machine: Studio, commit: a8fb5a7, plus untracked `scripts/` and `benchmarks/` and uncommitted `docs/context/`. CI green for `9d2d727` (user, 2026-12-09): native osx-arm64 R stage added; image and CI unaffected.

## Done

- Repo created from `bio-project-template` v0.2 and renamed to `bulk-rnaseq` (`568231d`).
- Pipeline design decided (`decisions.md`, 2026-12-05 and 2026-12-06): `nf-core/fetchngs` plus a reference script; `nf-core/rnaseq`; R `targets` downstream with the Quarto report; Pixi tasks chain the stages; CI on Himes-derived test data; benchmarks optional per dataset.
- 2026-12-08 decisions (`decisions.md`): `nf-core/rnaseq` 3.28.0 with `--aligner star_salmon`; `nf-core/fetchngs` 1.13.0; GENCODE 50 primary-assembly reference; repo stays public with a README status line; the R stage runs only in the amd64 project image (on the Macs too); `airway` counts become a benchmark file, not a Pixi package.
- Third unsuffixed FASTQ in SRR1039513, 516, 520 and 521: ENA lists it first, so fetchngs keeps only `_1`/`_2` (`decisions.md`).
- Environment and image (`dc38b5b`): `pixi.toml` has a host `default` environment (Nextflow 26.10, Snakemake 9.27, Python 3.13) and a linux-64-only `analysis` environment (R 4.5.3, DESeq2 1.50.2, limma, tximport, targets 1.12.1, tarchetypes, r-quarto, Quarto 1.11.9). Two-stage `containers/Dockerfile` (Pixi 0.85.0 build stage, `ubuntu:24.04` final) with a repo-root `.dockerignore`; build from the repo root with `-f containers/Dockerfile .` (CI, `CLAUDE.md`, README, `nextflow.config` updated). On the Studio (user, 2026-12-09): image builds in about 2 minutes, R 4.5.3, `targets` and DESeq2 load in it, `pixi run test` passes.
- Interactive R in Positron, fallback route (`decisions.md`, 2026-12-09): Remote SSH to `ubuntu-pc`, whose clone has `pixi install --locked -e analysis`. Positron's Pixi discovery finds R 4.5.3 once the session is restarted after the install. `library(targets)` loads and `R.version$platform` is `x86_64-conda-linux-gnu` (user, 2026-12-09). The Mac routes failed: the amd64 image as a dev container under Rosetta (R kernel freezes), native osx-arm64 (`r-base64url` broken), and a linux-aarch64 image (no `r-secretbase` build). No repo files changed for this.
- `nf-core/rnaseq` 3.28.0 `arm64` profile tested on the Studio (`decisions.md`, 2026-12-09): `-profile test,docker,arm64` and `-profile test,docker,emulate_amd64` both completed; `salmon.merged.gene_counts.tsv` identical; STAR_ALIGN 20 to 30% faster per sample on arm64. Development runs on the Studio use `-profile docker,arm64`.
- Native osx-arm64 R stage (`9d2d727`, `decisions.md`, 2026-12-09): `r-base64url` 1.4 built from vendored CRAN source (`vendor/r-base64url/`) with Pixi's preview `pixi-build-r`, osx-arm64 only; linux-64 unchanged. User checks on the Studio: native `pixi install --locked -e analysis`, `targets` and DESeq2 load on `aarch64-apple-darwin20.0.0`, Positron's Pixi `analysis` console runs natively, `docker build` passes; CI green on `9d2d727`. Replaces the `ubuntu-pc` Remote SSH route for day-to-day R work.
- `scripts/fetch_airway_benchmark.R` (user's, untracked; checked by Claude 2026-12-10): stops unless run from the repo root (`pixi.toml`); downloads `airway` 1.30.0 and the Bioconductor 3.22 `PACKAGES` index into `tempdir()`; stops if `airway` is missing from the index, or if its version or the tarball MD5 differs; extracts `gse`; writes counts, sample table and key/value provenance as tab-separated files without quotes to `benchmarks/airway/`; prints a done message.
- Positron MCP server connected (2026-12-10): Claude reads the R console history and evaluates read-only checks in the user's Pixi `analysis` session.
- README (user's): status line, build command, pipeline-test section marked under development, release links (fetchngs 1.13.0, rnaseq 3.28.0).

## In progress

- README placeholders: PubMed link (line 9) and CI badge (once CI runs real stages).
- The `test-pipeline` Pixi task described in the README is not built yet.
- Benchmark folder not yet committed: `benchmarks/airway/` still needs a README (source, author Michael Love, Himes et al. 2014, LGPL from the `airway` `DESCRIPTION`, not under the repo's MIT license), and the top-level README needs one line saying `benchmarks/` holds third-party data under its own licenses. Then commit `scripts/` and `benchmarks/` together.
- `airway.Rd` and `gse.Rd` are in the tarball's `man/` (read with `tools::Rd2txt()`); not read yet. The `airway` object's provenance (TopHat2, GRCh37) is still unchecked, but `gse` was chosen, so it no longer blocks anything.

## Blocked

- None.

## Deviations from the brief

- None outstanding. Scope changes this session (container-only R stage, `airway` as a benchmark file) were agreed and written into `brief.md`.

## Results

| Output | Host | Path | Produced by (command, commit) |
|---|---|---|---|
| nf-core/rnaseq test profile, arm64 (outputs and trace) | studio | `~/scratch/rnaseq-test-arm64` | `nextflow run nf-core/rnaseq -r 3.28.0 -profile test,docker,arm64` (launched from the repo root, outputs moved to scratch afterwards; no repo code involved) |
| `gse` benchmark: `gse_counts.tsv.gz` (801 KB; 58294 genes × 8 runs, `geneID` column), `gse_coldata.tsv` (`runID`, `donor`, `condition`), `gse_metadata.tsv` (12 key/value rows: GENCODE 29, GRCh38, Salmon 0.14.1, tximeta 1.3.36, index SHA-256, URL, versions, MD5 `84a066da3b1ce2f3f1d0fc88ce57f29e`, date) | studio | `benchmarks/airway/` in the repo (untracked) | `source("scripts/fetch_airway_benchmark.R")` in Positron, Pixi `analysis`, 2026-12-10 18:17; script untracked, on top of `a8fb5a7`. Files checked by Claude: 9 fields on all 58295 lines, no quotes |
| nf-core/rnaseq test profile, amd64 | studio | `~/scratch/rnaseq-test-amd64` | `nextflow run nf-core/rnaseq -r 3.28.0 -profile test,docker,emulate_amd64` (no repo code involved) |

## Next

1. Compare native osx-arm64 and container R outputs within tolerance once the R stage produces results (2026-12-06 order: native, container, compare, CI).
2. Write the `benchmarks/airway/` README and the top-level README line (see In progress), then commit `scripts/` and `benchmarks/`. Then check the 8 runs in `brief.md` against `gse_coldata.tsv`.
3. Write the GENCODE 50 primary-assembly reference download script, to cold storage on `ubuntu-pc`.
4. Draft `config/rnaseq/` (params.yaml, params-test.yaml, nextflow.config without `process.container`) when setting up the nf-core/rnaseq run; same pattern for `config/fetchngs/` later.
5. Decide whether to add ERCC sequences to the reference for QC (last open choice in `brief.md` after the `airway` check).
6. Raise OrbStack memory on the Studio to about 48 GB (STAR needs about 38 GB for a human genome, per nf-core docs) before the first full `nf-core/rnaseq` run; not confirmed done.
7. Open an issue on the conda-forge `r-base64url` feedstock about the broken R 4.5 osx-arm64 build (`r45hbe92478_1008`), citing the source-build workaround. When it is fixed, drop the vendored source.
8. Consider `ENV LANG=C.UTF-8` in `containers/Dockerfile`: the image has no locales, so R falls back to the C locale (warnings seen 2026-12-09).
9. Report cross-phase items to the hub `docs/progress.md`: Pixi tasks chain stages with R `targets` downstream; R stage container-only for CI and release, with native osx-arm64 development via a source-built package (`9d2d727`) (updates the 2026-12-06 container-layout note in the hub `docs/notes.md`); `pixi-build-r` as a workaround for a broken conda-forge build; repos public during development with a README status line; prefer native arm64 on the Macs (for example nf-core's `arm64` profile), then OrbStack amd64, never QEMU.
10. Claude Code in Positron's secondary side bar: check whether `/resume` there lists sessions started in the terminal (not checked).
