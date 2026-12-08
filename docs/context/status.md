# Status

<!-- Rewritten by /handoff at the end of each session. -->

Last updated: 2026-12-08, machine: Studio, commit: 0c85d47. `main` matches `origin/main` as of the last pull. Uncommitted: `CLAUDE.md`, `README.md`, `docs/context/brief.md`, `decisions.md`, `status.md`.

## Done

- Repo created from `bio-project-template` v0.2 and renamed to `bulk-rnaseq` (`568231d`). `pixi install --locked` passes on the Studio.
- Pipeline design decided (`decisions.md`, 2026-12-05 and 2026-12-06): `nf-core/fetchngs` plus a reference script; `nf-core/rnaseq`; R `targets` downstream with the Quarto report; Pixi tasks chain the stages; CI on Himes-derived test data; R stage in the project image; benchmarks optional per dataset.
- 2026-12-08: `nf-core/rnaseq` pinned at 3.28.0 with `--aligner star_salmon`. Repo stays public with a README status line. All in `decisions.md`; the open choice was removed from `brief.md`, and the "to be decided" note was removed from `CLAUDE.md` with the user's approval.
- README (user's): fixes from the 2026-12-08 review are in (uncommitted): status line, pipeline-test section marked under development, fetchngs link 1.13.0, rnaseq link 3.28.0, `targets` named, `-w` guidance restored.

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

1. Commit the README and context files.
2. On the Studio: rebuild `bulk-rnaseq:dev` (`docker build --platform linux/amd64 -t bulk-rnaseq:dev containers/`), then `pixi run test`. Not run since the rename.
3. Choose the `nf-core/fetchngs` release (1.13.0 is the latest, checked 2026-12-08; the README already links it) and check how it handles the third unsuffixed FASTQ file in SRR1039513, 516, 520 and 521.
4. Confirm primary-assembly rather than ALL-regions reference files.
5. Confirm that the 8 runs match the `airway` samples.
6. Write the GENCODE 50 reference download script, to cold storage on `ubuntu-pc`.
7. Report the cross-phase decision to the hub `docs/progress.md`: Pixi tasks chain pipeline stages, with R `targets` downstream.
