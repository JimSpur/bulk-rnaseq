# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-09, machine: Studio, commit: 15d1bc2. CI green for `dc38b5b` (user, 2026-12-09): first native linux-64 build of the image and `analysis` environment.

## Done

- Repo created from `bio-project-template` v0.2 and renamed to `bulk-rnaseq` (`568231d`).
- Pipeline design decided (`decisions.md`, 2026-12-05 and 2026-12-06): `nf-core/fetchngs` plus a reference script; `nf-core/rnaseq`; R `targets` downstream with the Quarto report; Pixi tasks chain the stages; CI on Himes-derived test data; benchmarks optional per dataset.
- 2026-12-08 decisions (`decisions.md`): `nf-core/rnaseq` 3.28.0 with `--aligner star_salmon`; `nf-core/fetchngs` 1.13.0; GENCODE 50 primary-assembly reference; repo stays public with a README status line; the R stage runs only in the amd64 project image (on the Macs too); `airway` counts become a benchmark file, not a Pixi package.
- Third unsuffixed FASTQ in SRR1039513, 516, 520 and 521: ENA lists it first, so fetchngs keeps only `_1`/`_2` (`decisions.md`).
- Environment and image (`dc38b5b`): `pixi.toml` has a host `default` environment (Nextflow 26.10, Snakemake 9.27, Python 3.13) and a linux-64-only `analysis` environment (R 4.5.3, DESeq2 1.50.2, limma, tximport, targets 1.12.1, tarchetypes, r-quarto, Quarto 1.11.9). Two-stage `containers/Dockerfile` (Pixi 0.85.0 build stage, `ubuntu:24.04` final) with a repo-root `.dockerignore`; build from the repo root with `-f containers/Dockerfile .` (CI, `CLAUDE.md`, README, `nextflow.config` updated). On the Studio (user, 2026-12-09): image builds in about 2 minutes, R 4.5.3, `targets` and DESeq2 load in it, `pixi run test` passes.
- Interactive R in Positron (`decisions.md`, 2026-12-09): Remote SSH to `ubuntu-pc`, whose clone has `pixi install --locked -e analysis`. Positron's Pixi discovery finds R 4.5.3 once the session is restarted after the install. `library(targets)` loads and `R.version$platform` is `x86_64-conda-linux-gnu` (user, 2026-12-09). The Mac routes failed: the amd64 image as a dev container under Rosetta (R kernel freezes), native osx-arm64 (`r-base64url` broken), and a linux-aarch64 image (no `r-secretbase` build). No repo files changed for this.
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

## Next

1. Write the one-off script that fetches the `airway` counts and sample table into a small compressed benchmark file (with source, version and MD5), and use it to check the 8 runs against the `airway` sample table.
2. Write the GENCODE 50 primary-assembly reference download script, to cold storage on `ubuntu-pc`.
3. Draft `config/rnaseq/` (params.yaml, params-test.yaml, nextflow.config without `process.container`) when setting up the nf-core/rnaseq run; same pattern for `config/fetchngs/` later.
4. Decide whether to add ERCC sequences to the reference for QC (last open choice in `brief.md` after the `airway` check).
5. Open an issue on the conda-forge `r-base64url` feedstock about the broken R 4.5 osx-arm64 build (`r45hbe92478_1008`). When it is fixed, revisit native R on the Macs.
6. Consider `ENV LANG=C.UTF-8` in `containers/Dockerfile`: the image has no locales, so R falls back to the C locale (warnings seen 2026-12-09).
7. Report cross-phase items to the hub `docs/progress.md`: Pixi tasks chain stages with R `targets` downstream; R stage container-only (updates the 2026-12-06 container-layout note in the hub `docs/notes.md`); repos public during development with a README status line; the hub `conventions.md` says Positron runs natively through Pixi, which is not true for R here (Positron uses `ubuntu-pc` over Remote SSH).
