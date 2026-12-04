# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-04, machine: Studio, commit: a6f2770 (plus uncommitted carry-over)

## Done

- Repo created from `bio-project-template` v0.2. Brief, decisions and Himes benchmark notes carried over from `bulk-rnaseq-v01` (archived).

## In progress

- None.

## Blocked

- None.

## Deviations from the brief

- None.

## Results

| Output | Host | Path | Produced by (command, commit) |
|---|---|---|---|

## Hours

<!-- One row per session. Ask the user; never estimate. Write "unknown" if they do not know. -->

| Date | Session hours | Cumulative | Notes |
|---|---|---|---|

## Next

1. Rename the template image and project name: `bio-project-template` → `bulk-rnaseq` in `.github/workflows/ci.yml`, `workflow/nextflow.config`, `pixi.toml` and `containers/Dockerfile` (README "Create a new project" step 2). Plumbing: Claude drafts.
2. Replace the template `README.md` with a project README. Docs: the user writes it.
3. Choose the `nf-core/rnaseq` release and aligner route.
4. Confirm primary-assembly rather than ALL-regions reference files.
5. Confirm that the 8 runs match the `airway` samples.
6. Write the GENCODE 50 download script, to cold storage on `ubuntu-pc`.
