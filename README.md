# SGRQ / SGRQ-C scoring (R)

Research implementation of the **St George’s Respiratory Questionnaire** scoring algorithms in base R.

| Instrument | Folder | Manual version used in this repo |
|------------|--------|----------------------------------|
| **SGRQ-C** (40-item, COPD-specific) | [`R/sgrq_c/`](R/sgrq_c/) | **SGRQ-C Manual, Version 1.4, January 2023** (P.W. Jones / SGUL) |
| **SGRQ** (original / general, ~50 items) | [`R/sgrq/`](R/sgrq/) | **SGRQ Manual, Version 2.4, March 2022** (P.W. Jones / SGUL) |

These versions are also stated at the top of each `*_score.R` file and instrument README.

## Why one repository?

One repo with both instruments is intentional: they share the same family, people often need both, and SGRQ-C scores can optionally be converted to SGRQ-comparable units (SGRQ-C Manual §6.5). Separate tiny repos would duplicate docs and make version tracking harder.

## Quick start

```r
# SGRQ-C
setwd("R/sgrq_c")
source("sgrq_c_score.R")
score_sgrq_c(sgrq_c_demo_data(3), convert_to_sgrq = TRUE)

# Original SGRQ
setwd("../sgrq")
source("sgrq_score.R")
score_sgrq(sgrq_demo_data(3))
```

See each folder’s README for column layouts, missing-item rules, and examples.

## Source manuals (not bundled)

This repository **does not** redistribute the copyrighted questionnaires or PDF manuals. Obtain them from St George’s, University of London:

- https://www.sgul.ac.uk/research/research-operations/research-administration/st-georges-respiratory-questionnaire

Implementation is based on the published item weights and scoring algorithms in the manuals named above.

## Important notes

- Front-page global health rating is **not** part of SGRQ / SGRQ-C scoring.
- Optional `booklet = "mint"` in SGRQ-C is for a known non-standard booklet variant (extra Q3 option / missing Q4 option); default is `"official"`.
- For regulatory or commercial use, cross-check against the official SGUL Excel calculator (`sgrq@sgul.ac.uk`).

## Citation (instruments)

Jones PW, Quirk FH, Baveystock CM. The St George's Respiratory Questionnaire. *Respir Med* 1991;85(Suppl B):25–31.

Meguro M, Barley EA, Spencer S, Jones PW. Development and validation of an improved COPD-specific version of the St George's Respiratory Questionnaire. *Chest* 2006;132:456–463.

## License / copyright

- **R code in this repository:** see [`LICENSE`](LICENSE) (MIT for the scoring code contribution).
- **SGRQ / SGRQ-C instruments, manuals, and weights:** copyright Professor P.W. Jones / St George’s, University of London. See [`NOTICE`](NOTICE).
