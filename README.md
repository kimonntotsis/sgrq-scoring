# SGRQ / SGRQ-C scoring (R)

Base-R scoring for the St George’s Respiratory Questionnaire.

| Instrument | Folder | Manual |
|------------|--------|--------|
| **SGRQ-C** (40-item, COPD) | [`R/sgrq_c/`](R/sgrq_c/) | Version 1.4, January 2023 |
| **SGRQ** (~50-item, general) | [`R/sgrq/`](R/sgrq/) | Version 2.4, March 2022 |

## Quick start

```r
# SGRQ-C
setwd("R/sgrq_c")
source("sgrq_c_score.R")
score_sgrq_c(sgrq_c_demo_data(3), convert_to_sgrq = TRUE)

# SGRQ
setwd("../sgrq")
source("sgrq_score.R")
score_sgrq(sgrq_demo_data(3))
```

Column layouts and missing-item rules are in each folder’s README.

## Manuals

Questionnaires and PDF manuals are not included here (copyright SGUL). Get them from:

https://www.sgul.ac.uk/research/research-operations/research-administration/st-georges-respiratory-questionnaire

Weights and scoring follow the manuals listed above. For regulated use, check against the official SGUL Excel calculator (`sgrq@sgul.ac.uk`).

The front-page global health rating is not part of SGRQ/SGRQ-C scoring. In SGRQ-C, `booklet = "mint"` is optional handling for a non-standard booklet; default is `"official"`.

## Citation

Jones PW, Quirk FH, Baveystock CM. The St George's Respiratory Questionnaire. *Respir Med* 1991;85(Suppl B):25–31.

Meguro M, Barley EA, Spencer S, Jones PW. Development and validation of an improved COPD-specific version of the St George's Respiratory Questionnaire. *Chest* 2006;132:456–463.

## License

R code: [`LICENSE`](LICENSE) (MIT).  
Instruments/manuals/weights: copyright P.W. Jones / St George’s, University of London — see [`NOTICE`](NOTICE).
