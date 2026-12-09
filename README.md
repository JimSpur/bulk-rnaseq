# Bulk RNA-seq

## **Status:** under early development

A reproducible pipeline for the bulk-rnaseq analysis using pixi, nextflow/nf-core and Docker/Apptainer.  

## Background and Aims

- Study the biological effect of dexamethasone treatment on gene expression in airway smooth muscle cells, using donor blocking in a paired design. Data from Himes et al. 2014 [pubmed link goes here]

This mini study answers the following questions:

1. How closely do the pipeline results replicate Himes et al published mapping statistics, differential expression (DE) and gene ontology results? And the count data from the Bioconductor airway package?
	- Agreement is expected in principle not exactly. Himes et al. Used TopHat and Cufflinks/Cuffdiff on hg19 with RefSeq annotation and no donor blocking. This study uses STAR/Salmon, DESeq2/limma and Gencode reference and annotations.
2. Can a single documented command take a sample sheet of accessions through data download, raw QC to exploratory data analysis, DE and pathway analysis reproducibly? Reproducibility is defined here as producing the same result re-run on the same data and reuse on a wide range of bulk rnaseq datasets.
	- Given the scope, a sensible minimum for the project was testing at least one other paired-end human or mouse dataset by changing only ```config/```

## Requirements
- Requires pixi version `>=0.85.0`
	- [pixi install docs](https://pixi.prefix.dev/latest/installation/)
- For running amd64 docker images on Mac osx-arm64, use OrbStack for Rosetta emulation.
	- [OrbStack install docs](https://docs.orbstack.dev/quick-start)
- Linux systems use Docker Engine and Apptainer:
	- [Docker Engine install docs](https://docs.docker.com/engine/install/)
	- [Apptainer install docs](https://apptainer.org/docs/admin/main/installation.html#install-unprivileged-from-pre-built-binaries)

## Quick Start

Clone the bulk-rnaseq repository then, from the repo root:  

1. Install required packages with `pixi install --locked`
2. Build the pipeline Docker image with `docker build --platform linux/amd64 -f containers/Dockerfile -t bulk-rnaseq:dev .`
3. Then run the built-in pipeline test:

### Pipeline test (under development)

- The pipeline will include a built-in test that runs every stage of the pipeline from a single command using a tiny dataset.
- A single command of the form ```pixi run test-pipeline``` run from the repo root:

	1. Run the nf-core/fetchngs pipeline using the bundled test.config to query the ENA api and download a tiny dataset with MD5 checksum.
	2. Run the nf-core/rnaseq pipeline on a test.config. This will download a tiny subsample of the Himes et al dataset from a URL and run it through the full pipeline.
	3. Run the downstream pipeline on the Salmon count data produced in step 2. 

## Repository structure

1. Layout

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
│   ├── context
│   │   ├── brief.md
│   │   ├── decisions.md
│   │   └── status.md
│   └── notes
│       └── himes-2014-benchmarks.md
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
	- `data/` may be kept outside the repo or symlinked, its path is set in `config/config.yaml`

## Platform specific notes

- For deploying on Mac arm64 and Linux x86 pixi.toml includes `platforms = ['osx-arm64', 'linux-64']` under `[workspace]`.
- When running `docker build` on Apple silicon specify `--platform linux/amd64` to build amd64 images. Run under Rosetta emulation with Orbstack. A docker platform mismatch warning is expected.
- The pipeline sets no apptainer cache directory. By default, apptainer called by nextflow caches images in `<work-dir>/singularity`.
- Cleaning work/ will delete cached images. To choose a custom cache directory add: `export NXF_APPTAINER_CACHEDIR=~/<cache-dir>/nxf-cache` to shell startup file.

## Data download
- Optional: The pipeline uses [nf-core fetchngs](https://nf-co.re/fetchngs/1.13.0/) for downloading accessions via the ENA api if required.

## Fastq to count data
- Unmodified [nf-core/rnaseq](https://nf-co.re/rnaseq/3.28.0) pipeline: all settings through ```config/```

## Downstream analysis
- DEA, EDA, pathway and Himes benchmark
- Built around a custom containerised R targets and Quarto workflow

## Running the end to end pipeline
- Single pixi tasks that calls ```datadownload``` -> ```nf-core/rnaseq``` -> ```downstream```
- Tasks include error handling, halting on failed steps and resume from previous step.
- Real pipeline runs should be launched from a scratch folder with work/ set using -w.

## Coding agent workflow notes
- This project involved the use of an agentic workflow. 
- Standing instructions, context and knowledge are stored in concisely written markdown documents.
- docs/context contains these agent files. CLAUDE.md contains the necessary agent instructions for using and managing them.
- Run /handoff at the end to write current context to docs.

## License

Distributed under the MIT license. See [LICENSE](LICENSE) for more information.
