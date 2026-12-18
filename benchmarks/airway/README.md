# Airway Benchmark RNAseq Count Data

This directory contains files from the Bioconductor `airway` package version 1.30.0 (Michael Love, LGPL) and Himes et al, 2014.
Airway count data is used by the pipeline for external validation of count data obtained from a full pipeline run.
Running `scripts/fetch_airway_benchmark.R` downloads: https://bioconductor.org/packages/3.22/data/experiment/src/contrib/airway_1.30.0.tar.gz  
The script decompresses the source and writes three files to `benchmarks/airway`:

- `gse_coldata.tsv`: contains the SRR run ID's and condition labels
- `gse_counts.tsv.gz`: the full gene level count matrix
- `gse_metadata.tsv`: describes the reference genome and quantification method 
