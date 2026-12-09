# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-08, machine: Studio, commit: 0e27dd8. `main` matches `origin/main`.

## Done

- Repo created from `bio-project-template` v0.2 and renamed to `bulk-rnaseq` (`568231d`). `pixi install --locked` passes on the Studio.
- Pipeline design decided (`decisions.md`, 2026-12-05 and 2026-12-06): `nf-core/fetchngs` plus a reference script; `nf-core/rnaseq`; R `targets` downstream with the Quarto report; Pixi tasks chain the stages; CI on Himes-derived test data; R stage in the project image; benchmarks optional per dataset.
- 2026-12-08: `nf-core/rnaseq` pinned at 3.28.0 with `--aligner star_salmon`. Repo stays public with a README status line. All in `decisions.md`; the open choice was removed from `brief.md`, and the "to be decided" note was removed from `CLAUDE.md` with the user's approval.
- 2026-12-08: image `bulk-rnaseq:dev` rebuilt and `pixi run test` passed on the Studio at `0e27dd8` (Snakemake and Nextflow hello-world, exit 0; reported by the user).
- README (user's): fixes from the 2026-12-08 review are in (`0e27dd8`): status line, pipeline-test section marked under development, fetchngs link 1.13.0, rnaseq link 3.28.0, `targets` named, `-w` guidance restored.

- 2026-12-08: `nf-core/fetchngs` pinned at 1.13.0; the third unsuffixed FASTQ in SRR1039513, 516, 520 and 521 is listed first by ENA, so fetchngs drops it (`decisions.md`).
- 2026-12-08: GENCODE 50 primary-assembly reference files chosen (`decisions.md`).
- 2026-12-08: R added to `pixi.toml` as a linux-64-only `analysis` feature (R 4.5.3, DESeq2 1.50.2, limma, tximport, targets 1.12.1, tarchetypes, Quarto 1.11.9); host `default` environment is Nextflow, Snakemake and Python only. `pixi.lock` regenerated and checked up to date; `pixi install` and `pixi run test` pass on the Studio (user, 2026-12-08). Uncommitted.

## In progress

- README placeholders: PubMed link (line 9) and CI badge (once CI runs real stages).
- The `test-pipeline` Pixi task described in the README is not built yet.

## Blocked

- None.

## Deviations from the brief

- None outstanding.

## Results

| Output | Host | Path | Produced by (command, commit) |
|---|---|---|---|

## Next

1. Two-stage image (uncommitted: `containers/Dockerfile`, `.dockerignore`, CI and `nextflow.config` build commands) built on the Studio 2026-12-09 in about 2 minutes, no errors (user). In the image R 4.5.3, `targets` and DESeq2 load, and `pixi run test` passes (user, 2026-12-09). Build command updated in `CLAUDE.md` and README. To commit.
2. Write the one-off script that fetches the `airway` counts and sample table into a benchmark file, and use it to check the 8 runs.
3. Write the GENCODE 50 primary-assembly reference download script, to cold storage on `ubuntu-pc`.
4. Report the cross-phase decision to the hub `docs/progress.md`: Pixi tasks chain pipeline stages, with R `targets` downstream.
