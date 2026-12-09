# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-09, machine: Studio, commit: 0e6b02b. CI green for `dc38b5b` (user, 2026-12-09): first native linux-64 build of the image and `analysis` environment.

## Done

- Repo created from `bio-project-template` v0.2 and renamed to `bulk-rnaseq` (`568231d`).
- Pipeline design decided (`decisions.md`, 2026-12-05 and 2026-12-06): `nf-core/fetchngs` plus a reference script; `nf-core/rnaseq`; R `targets` downstream with the Quarto report; Pixi tasks chain the stages; CI on Himes-derived test data; benchmarks optional per dataset.
- 2026-12-08 decisions (`decisions.md`): `nf-core/rnaseq` 3.28.0 with `--aligner star_salmon`; `nf-core/fetchngs` 1.13.0; GENCODE 50 primary-assembly reference; repo stays public with a README status line; the R stage runs only in the amd64 project image (on the Macs too); `airway` counts become a benchmark file, not a Pixi package.
- Third unsuffixed FASTQ in SRR1039513, 516, 520 and 521: ENA lists it first, so fetchngs keeps only `_1`/`_2` (`decisions.md`).
- Environment and image (`dc38b5b`): `pixi.toml` has a host `default` environment (Nextflow 26.10, Snakemake 9.27, Python 3.13) and a linux-64-only `analysis` environment (R 4.5.3, DESeq2 1.50.2, limma, tximport, targets 1.12.1, tarchetypes, r-quarto, Quarto 1.11.9). Two-stage `containers/Dockerfile` (Pixi 0.85.0 build stage, `ubuntu:24.04` final) with a repo-root `.dockerignore`; build from the repo root with `-f containers/Dockerfile .` (CI, `CLAUDE.md`, README, `nextflow.config` updated). On the Studio (user, 2026-12-09): image builds in about 2 minutes, R 4.5.3, `targets` and DESeq2 load in it, `pixi run test` passes.
- Interactive R in Positron (`decisions.md`, 2026-12-09): Remote SSH to `ubuntu-pc`, whose clone has `pixi install --locked -e analysis`. Positron's Pixi discovery finds R 4.5.3 once the session is restarted after the install. `library(targets)` loads and `R.version$platform` is `x86_64-conda-linux-gnu` (user, 2026-12-09). The Mac routes failed: the amd64 image as a dev container under Rosetta (R kernel freezes), native osx-arm64 (`r-base64url` broken), and a linux-aarch64 image (no `r-secretbase` build). No repo files changed for this.
- `nf-core/rnaseq` 3.28.0 `arm64` profile tested on the Studio (`decisions.md`, 2026-12-09): `-profile test,docker,arm64` and `-profile test,docker,emulate_amd64` both completed; `salmon.merged.gene_counts.tsv` identical; STAR_ALIGN 20 to 30% faster per sample on arm64. Development runs on the Studio use `-profile docker,arm64`.
- Native osx-arm64 R spike passed (`decisions.md`, 2026-12-09): `r-base64url` 1.4 built from CRAN source with Pixi's preview `pixi-build-r` (path source, host `r-base = "4.5.*"`); the full `analysis` stack loads natively on the Studio, and every R and Bioconductor version matches the linux-64 lock. Brought into the repo 2026-12-09, uncommitted: `vendor/r-base64url/`, `pixi.toml` (osx-arm64 source dependency, `preview = ["pixi-build"]`), relocked `pixi.lock`, `.dockerignore` and `containers/Dockerfile` (copy `vendor/`), `.gitattributes` (`vendor/**` exempt from the whitespace check). Lock checked (`pixi lock --check`); native build, Docker build and CI not yet run.
- README (user's): status line, build command, pipeline-test section marked under development, release links (fetchngs 1.13.0, rnaseq 3.28.0).

## In progress

- README placeholders: PubMed link (line 9) and CI badge (once CI runs real stages).
- The `test-pipeline` Pixi task described in the README is not built yet.

## Blocked

- None.

## Deviations from the brief

- None outstanding. Scope changes this session (container-only R stage, `airway` as a benchmark file) were agreed and written into `brief.md`.

## Results

| Output | Host | Path | Produced by (command, commit) |
|---|---|---|---|
| nf-core/rnaseq test profile, arm64 (outputs and trace) | studio | `~/scratch/rnaseq-test-arm64` | `nextflow run nf-core/rnaseq -r 3.28.0 -profile test,docker,arm64` (launched from the repo root, outputs moved to scratch afterwards; no repo code involved) |
| nf-core/rnaseq test profile, amd64 | studio | `~/scratch/rnaseq-test-amd64` | `nextflow run nf-core/rnaseq -r 3.28.0 -profile test,docker,emulate_amd64` (no repo code involved) |

## Next

1. Check the native osx-arm64 R stage (user, on the Studio): `pixi install --locked -e analysis`; `pixi run -e analysis Rscript -e 'library(targets); library(DESeq2); R.version$platform'` should print `aarch64-apple-darwin20.0.0`; `docker build --platform linux/amd64 -f containers/Dockerfile -t bulk-rnaseq:dev .`; then commit, push and confirm CI. Later: compare native and container R outputs within tolerance.
2. Write the one-off script that fetches the `airway` counts and sample table into a small compressed benchmark file (with source, version and MD5), and use it to check the 8 runs against the `airway` sample table.
3. Write the GENCODE 50 primary-assembly reference download script, to cold storage on `ubuntu-pc`.
4. Draft `config/rnaseq/` (params.yaml, params-test.yaml, nextflow.config without `process.container`) when setting up the nf-core/rnaseq run; same pattern for `config/fetchngs/` later.
5. Decide whether to add ERCC sequences to the reference for QC (last open choice in `brief.md` after the `airway` check).
6. Raise OrbStack memory on the Studio to about 48 GB (STAR needs about 38 GB for a human genome, per nf-core docs) before the first full `nf-core/rnaseq` run; not confirmed done.
7. Open an issue on the conda-forge `r-base64url` feedstock about the broken R 4.5 osx-arm64 build (`r45hbe92478_1008`), citing the source-build workaround. When it is fixed, drop the vendored source.
8. Consider `ENV LANG=C.UTF-8` in `containers/Dockerfile`: the image has no locales, so R falls back to the C locale (warnings seen 2026-12-09).
9. Report cross-phase items to the hub `docs/progress.md`: Pixi tasks chain stages with R `targets` downstream; R stage container-only for CI and release, with native osx-arm64 development planned via a source-built package (updates the 2026-12-06 container-layout note in the hub `docs/notes.md`); `pixi-build-r` as a workaround for a broken conda-forge build; repos public during development with a README status line; prefer native arm64 on the Macs (for example nf-core's `arm64` profile), then OrbStack amd64, never QEMU.
