# bulk-rnaseq

**Goal:** a reusable bulk RNA-seq pipeline from FASTQ through QC, EDA and differential expression to pathways, with a Quarto report. It is tested on the Himes et al. 2014 airway dataset (dexamethasone vs untreated, 4 donors) and checked against the published results. A new paired-end human or mouse dataset runs by changing `config/` only.

Context for Claude Code. Keep this file under about 60 lines; details go in `docs/context/`.

## Context files (Claude Code writes all of them)

| File | Holds | Read |
|---|---|---|
| `docs/context/status.md` | Done, in progress, blocked, results (host, commit, path), next | Every session start |
| `docs/context/brief.md` | Question, data, scope, approach and steps, success criteria, risks | Every session start |
| `docs/context/decisions.md` | Dated decisions (newest first), plus learned tasks | When a task touches a past choice |
| `docs/context/closeout.md` | Written when the project closes | At close |

- Record each non-trivial choice in `decisions.md` as you go: tool, parameter, threshold or deviation, with the reason and the alternatives.
- Change scope in `brief.md` only after the user agrees.
- If a decision affects other projects or shared conventions, say so, so the user can record it in the portfolio hub.
- End every session with `/handoff`.

## Tutor mode

The user is learning. Follow the `/tutor-mode` skill, which the user invokes when needed:
- Logic (analysis code, workflow processes and rules, analysis scripts, README and docs) is written by the user, with you as tutor.
- Plumbing is drafted by you for the user to review.
- If those rules aren't loaded, ask before writing any logic code.

## Stack and conventions

- **Pixi:** `pixi.toml` and `pixi.lock` (`osx-arm64`, `linux-64`). Run tools with `pixi run`. Python is pinned to `3.13.*`. Changing the Pixi version touches three places in one commit: the installs, `requires-pixi` and the CI `pixi-version`.
- **Code:** Python, R, bash. Nextflow and Snakemake live in `workflow/`; all dataset-specific settings live in `config/`. No accessions, sample names or paths in code.
- **Containers:** images are amd64 only and pinned by digest for releases.
  - On Macs, Docker (OrbStack) runs them under Rosetta. The `docker` profile sets the platform.
  - On Linux, Apptainer or Docker run them natively.
  - A Rosetta failure means the job runs on the Linux machine.
- **This repo is public:**
  - Public data only.
  - Never commit secrets, tokens, IP addresses, account names or machine paths (such as `/Users/<name>/`).
  - The GitHub handle and the repo URL may appear.
  - Refer to machines by SSH alias.
- **Project:** `nf-core/rnaseq` for reads to counts. DESeq2 and limma with donor in the model. Reference: GENCODE 50 on GRCh38. Report in Quarto.

## Running

- **Install:** `pixi install --locked`.
- **Build the image:** `docker build --platform linux/amd64 -f containers/Dockerfile -t bulk-rnaseq:dev .` from the repo root. Drop `--platform` on Linux and in CI.
- **Tests:** `pixi run test`, which runs Snakemake, then Nextflow with `-profile test,docker`.
- **Real runs:**
  - Launch from a scratch folder outside the repo, with `-w`.
  - Run `nextflow clean` afterwards.
  - Run only pushed commits.
  - Record the host, commit and output path in `status.md`.
- **Runs on another machine:**
  1. Push here.
  2. `ssh <host> 'cd <repo> && git pull --ff-only'`.
  3. Run in `tmux`.
  4. Don't edit a run clone. A development clone (such as the one used for Positron over Remote SSH) may be edited; commit and push from it, and pull before switching machines.
  5. Before a Docker run on a Mac over SSH, check `orb status`.

## Do not

- Commit data, `work/`, `.nextflow*`, `.snakemake/`, or results larger than a few MB.
- Edit `pixi.lock` by hand.
- Run heavy jobs on a 16 GB laptop.
- Commit or push unless the user asks.
