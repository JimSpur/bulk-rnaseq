# Himes et al. 2014: published results to benchmark against

Created 2026-12-01.

Himes BE et al. RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function in airway smooth muscle cells. PLoS One 2014;9(6):e99625. PMID 24926665, PMC4057123, DOI 10.1371/journal.pone.0099625. Open access (CC BY). Sources: PubMed metadata and PMC full text (read 2026-12-01), Table 1 page from PMC (supplied by the author), Seqout project summary for SRP033351.

## Their methods (summary)

- 4 primary ASM cell lines (white male donors), 1 µM dex or vehicle for 18 h. TruSeq, ERCC Mix 1 spike-ins, 75 bp paired-end, HiSeq 2000. Mean 58.9 M raw reads per sample (44.2 to 71.3 M).
- Trimming with FASTX Toolkit 0.0.13; alignment with TopHat 2.0.4 to hg19 (Illumina iGenomes) plus ERCC sequences, with reads constrained to known transcripts. Mean 83.36% of reads aligned (81.94 to 84.34%).
- Quantification with Cufflinks 2.0.2 against hg19 RefSeq (iGenomes); DE with Cuffdiff 2.0.2 (bias correction), dex vs untreated. No donor term: Cuffdiff compares the two groups without pairing.
- 316 genes significant at Benjamini-Hochberg adjusted p < 0.05. Table 1 lists those with Q < 1E-10.
- ERCC dose-response curves were made for the three samples that contained spike-ins.
- GO: DAVID functional annotation clustering, Homo sapiens background, default options; clusters with enrichment score > 1.5 reported.
- Pipeline described at https://github.com/blancahimes/taffeta (from the GEO/SRA description).

## Supporting files

| File | Contents | Use here |
|---|---|---|
| Table S1 (DOCX) | Read types per sample in millions (mapped, unmapped, and so on) | Compare with nf-core/rnaseq mapping stats |
| Table S2 (DOCX) | Percentage of mapped bases by hg19 refFlat base type | Compare with RSeQC/Qualimap or Picard RnaSeqMetrics output |
| Table S3 (DOCX) | The 316 significant DE genes | Main DE benchmark |
| Table S4 (DOCX) | DAVID functional annotation clusters (EASE scores) | Pathway/GO benchmark |

Figures S1 to S11 are supporting plots (coverage, qRT-PCR, CRISPLD2 follow-up); not benchmarks.

## Table 1: top genes (Q < 1E-10)

The column headed "Ln[Fold Change]" equals log2(mean FPKM dex / mean FPKM control) for all 17 rows (checked 2026-12-01 by recomputing; largest difference 0.01, from rounding). So the values are log2, not natural log, and compare directly with DESeq2/limma log2 fold changes. The text also quotes "Ln of fold-change" for CEBPD (1.47); treat that as log2 too.

| Gene | Mean FPKM control | Mean FPKM dex | log2 FC (as published) | Q-value |
|---|---|---|---|---|
| C7 | 3.76 | 38.41 | 3.35 | <1E-16 |
| CCDC69 | 6.24 | 47.39 | 2.92 | <1E-16 |
| DUSP1 | 18.26 | 144.96 | 2.99 | <1E-16 |
| FKBP5 | 3.43 | 53.05 | 3.95 | <1E-16 |
| GPX3 | 45.18 | 613.37 | 3.76 | <1E-16 |
| KLF15 | 0.86 | 20.46 | 4.58 | <1E-16 |
| MAOA | 4.41 | 43.24 | 3.29 | <1E-16 |
| SAMHD1 | 17.27 | 245.78 | 3.83 | <1E-16 |
| SERPINA3 | 13.78 | 139.89 | 3.34 | <1E-16 |
| SPARCL1 | 1.07 | 27.88 | 4.70 | <1E-16 |
| C13orf15 | 10.00 | 96.35 | 3.27 | 2.5E-13 |
| TSC22D3 | 9.69 | 93.26 | 3.27 | 2.5E-13 |
| CRISPLD2 | 7.89 | 51.17 | 2.70 | 6.9E-13 |
| PER1 | 1.49 | 13.69 | 3.20 | 3.6E-12 |
| KCTD12 | 31.25 | 5.43 | -2.52 | 1.1E-11 |
| ERRFI1 | 13.48 | 72.70 | 2.43 | 1.1E-10 |
| STEAP4 | 0.20 | 6.35 | 4.99 | 5.3E-10 |

## Points for the comparison

- Gene symbols are from 2014 RefSeq. C13orf15 is an old symbol (current symbol believed to be RGCC; confirm against `gencode.v50.metadata.HGNC` or HGNC previous symbols). Map all Table S3 symbols through HGNC previous/alias symbols before matching.
- Table 1 loci are hg19 coordinates (for example DUSP1 at chr5:172.19 Mb); match on symbols, not coordinates.
- Expected differences: donor blocking should give more power than Cuffdiff's unpaired test; gene-level counts vs FPKM; GENCODE vs RefSeq gene models; DAVID clusters vs whatever enrichment method is chosen here.
