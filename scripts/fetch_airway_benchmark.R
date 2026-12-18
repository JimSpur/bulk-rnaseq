# Download Script for Fetching the Airway Benchmark Data Source Tar Ball
# Run this R session from the repo root. Script will download airway package v 1.30.0 tarball 
# from Bioconductor v3.22 and check the MD5sum, then extract the gse.rda file to generate counts, coldata and metadata files for benchmarking.
library(SummarizedExperiment)

if (!file.exists("pixi.toml")) {
  stop("R session must run from the repo root")
}

download_dir <- tempdir()
outDir <- file.path("benchmarks", "airway")

if (!dir.exists(outDir)) {
  dir.create(outDir, recursive = TRUE)
}

pkgs_base_url <- "https://bioconductor.org/packages/"
pkgs_src_url <- "/data/experiment/src/contrib/"

bioc_version <- "3.22"
airway_version <- "1.30.0"

tarball <- paste0("airway_", airway_version, ".tar.gz")
tarball_url <- paste0(pkgs_base_url, bioc_version, pkgs_src_url, tarball)
tarball_path <- file.path(download_dir, tarball)

pkg_index <- paste0(bioc_version, "_PACKAGES")
pkg_index_url <- paste0(pkgs_base_url, bioc_version, pkgs_src_url, "PACKAGES")
pkg_index_path <- file.path(download_dir, pkg_index)

download.file(url = tarball_url, tarball_path)
download.file(url = pkg_index_url, pkg_index_path)

pkg_index_dcf <- read.dcf(pkg_index_path, fields = c("Package", "Version", "MD5sum"))
pkg_index_airway <- pkg_index_dcf[pkg_index_dcf[, "Package"]== "airway", c("Version", "MD5sum")]

actual_airway_version <- unname(pkg_index_airway["Version"])
expected_airway_version <- airway_version

if (is.na(actual_airway_version)) {
  stop("No airway package version found")
}

actual_MD5sum <- unname(tools::md5sum(tarball_path))
expected_MD5sum <- unname(pkg_index_airway["MD5sum"])

if (actual_airway_version != expected_airway_version) {
  stop("Airway package version mismatch: expected ", expected_airway_version, ", got ", actual_airway_version)
}

if (actual_MD5sum != expected_MD5sum) {
  stop("Airway package MD5sum mismatch: expected ", expected_MD5sum, ", got ", actual_MD5sum)
}

untar(tarball_path, exdir = download_dir)

load(file = file.path(download_dir, "airway", "data", "gse.rda"))

gse_counts <- assay(gse, "counts")
gse_counts <- data.frame(geneID = rownames(gse_counts), gse_counts, row.names = NULL)

gse_coldata <- colData(gse)[, c("donor", "condition")]
gse_coldata <- as.data.frame(gse_coldata)
gse_coldata <- data.frame(runID = rownames(gse_coldata), gse_coldata, row.names = NULL)

gse_metadata <- c(
  source = metadata(gse)$txomeInfo$source,
  release = metadata(gse)$txomeInfo$release,
  genome = metadata(gse)$txomeInfo$genome,
  quant = unique(metadata(gse)$quantInfo$salmon_version),
  tximetaVersion = as.character(metadata(gse)$tximetaInfo$version),
  indexSHA = metadata(gse)$txomeInfo$sha256,
  countsInfo = "non-integer, tx2gene",
  sourceURL = tarball_url,
  airwayVersion = actual_airway_version,
  biocVersion = bioc_version,
  MD5sum = actual_MD5sum,
  date = as.character(Sys.Date())
)
gse_metadata <- data.frame(key = names(gse_metadata), value = unname(gse_metadata), row.names = NULL)

counts_tsv <- gzfile(file.path(outDir, "gse_counts.tsv.gz"), open = "w")
write.table(gse_counts, file = counts_tsv, sep = "\t", col.names = TRUE, row.names = FALSE, quote = FALSE)
close(counts_tsv)

coldata_tsv <- file.path(outDir, "gse_coldata.tsv")
write.table(gse_coldata, file = coldata_tsv, sep = "\t", col.names = TRUE, row.names = FALSE, quote = FALSE)

metadata_tsv <- file.path(outDir, "gse_metadata.tsv")
write.table(gse_metadata, file = metadata_tsv, sep = "\t", col.names = TRUE, row.names = FALSE, quote = FALSE)

message("Done: counts, coldata and metadata files written to ", outDir)
