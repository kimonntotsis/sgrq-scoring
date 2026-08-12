# SGRQ-C scoring in R

Score the **St George’s Respiratory Questionnaire for COPD (SGRQ-C)** from raw item responses.

## Source version (this implementation)

| Field | Value |
|-------|-------|
| **Manual** | SGRQ-C Manual |
| **Version** | **1.4** |
| **Date** | **January 2023** |
| **Institution** | St George’s, University of London (P.W. Jones) |
| **Sections used** | §5 Item weights; §6 Scoring algorithm (incl. missing items §6.3, multiple responses §6.4, SGRQ-comparable conversion §6.5) |

> For the **original / general SGRQ** (~50 items; Manual **v2.4, March 2022**), see [`../sgrq/`](../sgrq/).

Official PDF manuals/questionnaires are **not** included in this repository (copyright). Obtain them from SGUL.

## Files

| File | Purpose |
|------|---------|
| `sgrq_c_score.R` | Weights, missing-item rules, `score_sgrq_c()` / `score_sgrq_c_one()` |
| `example_sgrq_c.R` | Worked examples (official + optional non-standard booklet mode) |
| `README.md` | This documentation |

## Quick start

```r
setwd("R/sgrq_c")   # from repo root
source("sgrq_c_score.R")

demo <- sgrq_c_demo_data(5)
scored <- score_sgrq_c(
  demo,
  id_cols = c("participant_id", "visit"),
  booklet = "official",
  convert_to_sgrq = TRUE
)
scored
```

Or: `source("example_sgrq_c.R")`

## Required data layout

One row = one completed questionnaire.

### Single-choice items (Q1–Q8, Q14)

Letter codes **`a`/`b`/`c`/…** (case-insensitive), or **1-based integers**, or `NA`.

| Item | Official options |
|------|------------------|
| `q1` cough | a most days, b several days, c only with chest infections, d not at all |
| `q2` phlegm | a most days, b several days, c only with chest infections, d not at all |
| `q3` SOB | a most days, b several days, **c not at all** |
| `q4` wheeze | a most days, b several days, c a few days a month, d only with chest infections, e not at all |
| `q5` attacks last year | a ≥3, b 1–2, c none |
| `q6` good days | a none, b a few, c most good, d every day good |
| `q7` morning wheeze | a no, b yes |
| `q8` chest condition | a most important problem, b a few problems, c no problem |
| `q14` effect on life | a none, b one or two things, c most things, d everything |

### True/False items

`q9a`…`q9e`, `q10a`…`q10f`, `q11a`…`q11g`, `q12a`…`q12h`, `q13a`…`q13e`  
Accepted: `TRUE`/`FALSE`, `1`/`0`, `"True"`/`"False"`, or `NA`.

### Custom column names

```r
cols <- sgrq_c_column_template()
cols["q1"] <- "SGRQ_Cough"
score_sgrq_c(your_data, cols = cols, id_cols = c("id", "visit"))
```

## Outputs

| Column | Meaning |
|--------|---------|
| `symptoms` / `activity` / `impacts` / `total` | 0–100 component scores |
| `*_n_missing` | Missing item counts |
| `*_sgrq` | Optional SGRQ-comparable scores (§6.5) |

Component maxima (no missing): Symptoms **566.2**, Activity **982.9**, Impacts **1652.8**, Total **3201.9**.

### Missing-item limits (§6.3)

| Component | Max missing |
|-----------|-------------|
| Symptoms | 1 |
| Activity | 3 |
| Impacts | 5 |

Missed-item **maximum weight** is subtracted from the denominator. Exceeding the limit → component and Total = `NA`.

### Multiple ticks (§6.4)

2–3 responses → average weights; >3 → missing.

## Optional non-standard booklet mode

Some study booklets differ from the official form on Q3/Q4. For that coding use:

```r
score_sgrq_c(data, booklet = "mint", mint_q3 = "not_at_all")  # primary-style
score_sgrq_c(data, booklet = "mint", mint_q3 = "missing")     # §6.3 sensitivity
```

Default remains `booklet = "official"`.

## Dependencies

Base R only.

## Disclaimer

Research implementation of Manual v1.4 (January 2023). Confirm against the official SGUL calculator for regulated use. Instrument copyright: P.W. Jones / SGUL (see repo `NOTICE`).
