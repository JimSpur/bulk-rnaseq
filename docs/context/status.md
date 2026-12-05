# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-05, machine: Studio, commit: 568231d (plus uncommitted README and context edits). `main` is 1 commit ahead of `origin/main`: not pushed.

## Done

- Repo created from `bio-project-template` v0.2. Brief, decisions and Himes benchmark notes carried over from `bulk-rnaseq-v01` (archived).
- Template renamed to `bulk-rnaseq`: image tag `bulk-rnaseq:dev` in `workflow/nextflow.config`, `.github/workflows/ci.yml`, `containers/Dockerfile` and `CLAUDE.md`; Pixi workspace name in `pixi.toml`. `pixi install --locked` passes on the Studio with no lockfile change. Commit `568231d`.
- Pipeline design decided (see `decisions.md`, 2026-12-05): `nf-core/fetchngs` for FASTQ plus a reference download script; R `targets` for everything downstream of counts, ending in the Quarto report; Pixi tasks chain the stages. Pixi stopping on a failed task was checked with Pixi 0.85.0 in a scratch workspace.
- `brief.md` scope and approach updated for those decisions, with the user's agreement.

## In progress

- Project `README.md` (the user writes it; uncommitted). Intro, the two questions, requirements, quick start and repo tree are drafted. Still to do:
  - "Data download" (line 92) still reads as an open question: update it to fetchngs plus a reference script, and say the stage is optional.
  - "Downstream analysis" still says "{target}": name the R `targets` package.
  - "Running the end to end pipeline" says the tasks include `--resume`: resume belongs to each stage (Nextflow `-resume`, `targets` skipping targets that are up to date), not to the Pixi chain.
  - Line 13 names "STAR/Salmon", but the aligner route is not decided yet.
  - CI badge and PubMed link placeholders.

## Blocked

- None.

## Deviations from the brief

- None outstanding. The FASTQ download change (fetchngs instead of a custom script) was agreed and written into `brief.md`.

## Results

| Output | Host | Path | Produced by (command, commit) |
|---|---|---|---|

## Hours

<!-- One row per session. Ask the user; never estimate. Write "unknown" if they do not know. -->

| Date | Session hours | Cumulative | Notes |
|---|---|---|---|
| 2026-12-05 | 2.5 | 2.5 | Template rename, README draft, pipeline design decisions. |

## Next

1. Finish the README sections listed under In progress, then commit the README and context files. Push `568231d` along with them.
2. Rebuild the local image as `bulk-rnaseq:dev` (`docker build --platform linux/amd64 -t bulk-rnaseq:dev containers/`), then run `pixi run test` on the Studio. Not run since the rename.
3. Choose the `nf-core/rnaseq` release and aligner route.
4. Choose the `nf-core/fetchngs` release, and check how it handles the third unsuffixed FASTQ file in SRR1039513, 516, 520 and 521.
5. Confirm primary-assembly rather than ALL-regions reference files.
6. Confirm that the 8 runs match the `airway` samples.
7. Write the GENCODE 50 reference download script, to cold storage on `ubuntu-pc`.
8. Report the cross-phase decision to the hub `docs/progress.md`: Pixi tasks chain pipeline stages, with R `targets` downstream.
