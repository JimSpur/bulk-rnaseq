# bio-project-template
[![CI](https://github.com/JimSpur/bio-project-template/actions/workflows/ci.yml/badge.svg)](https://github.com/JimSpur/bio-project-template/actions/workflows/ci.yml)

A template repository for reproducible bioinformatics projects and workflows on Linux and macOS using pixi, Docker/Apptainer, Nextflow and Snakemake, tested in CI.

- Requires pixi version `>=0.85.0`
	- [pixi install docs](https://pixi.prefix.dev/latest/installation/)
- For running amd64 docker images on Mac osx-arm64, use OrbStack for Rosetta emulation.
	- [OrbStack install docs](https://docs.orbstack.dev/quick-start)
- Linux systems use Docker Engine:
	- [Docker Engine install docs](https://docs.docker.com/engine/install/)
- Optional: nf-core/demo uses Apptainer profile on Linux:
	- [Apptainer install docs](https://apptainer.org/docs/admin/main/installation.html#install-unprivileged-from-pre-built-binaries)

## Quick Start

Clone the template repository then, from the repo root:  

1. Install required packages with `pixi install --locked`
2. Build the template image for Nextflow with `docker build --platform linux/amd64 -t bio-project-template:dev containers/`
3. Then 'pixi run test' to run a Hello World test with Snakemake, and Nextflow using -profile test,docker.

## Create a new project from template

1. On GitHub, click **Use this template** > **Create a new repository**. Clone the new repository, then run `pixi install --locked` and `docker build` as above.
2. Rename the template docker image from `bio-project-template:dev` in:
	- `.github/workflows/ci.yml`
	- `workflow/nextflow.config`

	And the project name in:
	- `pixi.toml`
	- `containers/Dockerfile`

3. Replace template README with project README

4. Layout

```text
.
├── .claude
│   └── commands
│       └── handoff.md
├── .editorconfig
├── .gitattributes
├── .github
│   └── workflows
│       └── ci.yml
├── .gitignore
├── CLAUDE.md
├── config
│   └── config.yaml
├── containers
│   └── Dockerfile
├── docs
│   └── context
│       ├── brief.md
│       ├── decisions.md
│       └── status.md
├── LICENSE
├── pixi.lock
├── pixi.toml
├── README.md
└── workflow
    ├── main.nf
    ├── nextflow.config
    └── Snakefile
```
- `results/`, `work/` and `data/` are in `.gitignore`
	- `results/` is written out by workflows/pipelines
	- `work/` is created by test run. Real runs use `-w` with a scratch folder
	- `data/` is kept outside the repo, its path is set in `config/config.yaml`

## Platform specific notes

- For deploying on Mac arm64 and Linux x86 ensure `platforms = ['osx-arm64', 'linux-64']` is set under `[workspace]` in pixi.toml.
- When running `docker build` on Apple silicon specify `--platform linux/amd64` to build amd64 images. Run under Rosetta emulation with Orbstack. A docker platform mismatch warning is expected.
- HPC/cloud/CI is x86. Release images should always be built for linux/amd64.
- The template sets no apptainer cache directory. By default, apptainer called by nextflow caches images in `<work-dir>/singularity`.
- Cleaning work/ will delete cached images. Add to shell startup file: `export NXF_APPTAINER_CACHEDIR=~/<cache-dir>/nxf-cache`.

## NF-Core demo

- Run the nf-core demo to ensure nextflow correctly pulls required images for pipeline workflows.
- Do not launch nf-core runs from the repo root: Nextflow writes `work/` and `.nextflow*` into the folder it is launched from. Launch from a scratch folder and set `-w`.
- Set output path: `--outdir`, working directory: `-w`, pipeline version: `-r`, point pixi to the project manifest: `-m`
- Example launch command on mac: `pixi run -m ~/pathTo/repo nextflow run nf-core/demo -profile test,docker,emulate_amd64 --outdir ~/pathTo/results -w ~/pathTo/work -r 1.2.0`
- Example launch command on Linux with Apptainer: `pixi run -m ~/pathTo/repo nextflow run nf-core/demo -profile test,apptainer --outdir ~/pathTo/results -w ~/pathTo/work -r 1.2.0`

## Coding agent workflow notes
- For ongoing projects using agentic workflows, store standing instructions, context and knowledge in consicely written markdown documents.
- docs/context contains these agent files. CLAUDE.md contains the necessary agent instructions for storing and managing them.
- Run /handoff at the end to write current context to docs.

## License

Distributed under the MIT license. See [LICENSE](LICENSE) for more information.
