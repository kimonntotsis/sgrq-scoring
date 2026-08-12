# Original SGRQ scoring in R (general / ~50-item)

Score the **original St George’s Respiratory Questionnaire (SGRQ)** from raw item responses.

## Source version (this implementation)

| Field | Value |
|-------|-------|
| **Manual** | St George’s Respiratory Questionnaire Manual |
| **Version** | **2.4** |
| **Date** | **March 2022** |
| **Institution** | St George’s, University of London (P.W. Jones) |
| **Sections used** | §7 Item weights; §8 Scoring algorithm (incl. missing items) |

> For the **COPD-specific SGRQ-C** (Manual **v1.4, January 2023**), see [`../sgrq_c/`](../sgrq_c/).

Official PDF manuals/questionnaires are **not** included in this repository (copyright). Obtain them from SGUL.

## Files

| File | Purpose |
|------|---------|
| `sgrq_score.R` | Weights, missing-item rules, `score_sgrq()` / `score_sgrq_one()` |
| `example_sgrq.R` | Worked examples + best/worst checks |
| `README.md` | This documentation |

## Quick start

```r
setwd("R/sgrq")   # from repo root
source("sgrq_score.R")

demo <- sgrq_demo_data(5)
scored <- score_sgrq(demo, id_cols = c("participant_id", "visit"))
scored
```

## Components

| Score | Items | Max weight | Max missing |
|-------|-------|------------|-------------|
| Symptoms | Q1–Q8 | 662.5 | 2 |
| Activity | Q11 + Q15 | 1209.1 | 4 |
| Impacts | Q9–Q10, Q12–Q14, Q16–Q17 | 2117.8 | 6 |
| Total | All | 3989.4 | (all components must be valid) |

```text
score = 100 × (sum of positive weights) / (component max − max weights of missed items)
```

## Data layout

One row = one questionnaire.

### Single-choice (`q1`–`q10`, `q17`)

Letters `a`/`b`/… or 1-based integers, or `NA`.

| Item | Options (high → low impairment) |
|------|----------------------------------|
| `q1`–`q4` | a most days … e not at all (5 levels) |
| `q5` | a >3 attacks … e none |
| `q6` | a ≥1 week … d <1 day *(may be NA if no attacks)* |
| `q7` | a no good days … e every day good |
| `q8` | a no, b yes (morning wheeze) |
| `q9` | a most important problem … d no problem |
| `q10` | a stopped work … c does not affect work |
| `q17` | a does not stop me … d stops everything |

### True/False items

`q11a–g`, `q12a–f`, `q13a–h`, `q14a–d`, `q15a–i`, `q16a–e`.

### Common legitimate misses

- **Q6** skipped when Q5 = no attacks → `NA` (within Symptoms limit of 2).
- **Q14a–d** skipped if no medication → `NA` (within Impacts limit of 6).

## SGRQ vs SGRQ-C

| | **SGRQ** (this folder) | **SGRQ-C** (`../sgrq_c/`) |
|--|------------------------|---------------------------|
| Manual | **v2.4, March 2022** | **v1.4, January 2023** |
| Items | ~50 | 40 |
| Symptoms max | 662.5 | 566.2 |
| Total max | 3989.4 | 3201.9 |
| Function | `score_sgrq()` | `score_sgrq_c()` |

Item coding is not interchangeable between the two instruments.

## Dependencies

Base R only.

## Disclaimer

Research implementation of Manual v2.4 (March 2022). Confirm against the official SGUL calculator for regulated use. Instrument copyright: P.W. Jones / SGUL (see repo `NOTICE`).
