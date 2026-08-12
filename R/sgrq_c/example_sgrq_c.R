# Example: score SGRQ-C (Manual v1.4, January 2023)
#
# Usage (from repo root):
#   setwd("R/sgrq_c")
#   source("sgrq_c_score.R")
#   source("example_sgrq_c.R")

source("sgrq_c_score.R")

# -----------------------------------------------------------------------------
# 1) Official booklet coding — demo data
# -----------------------------------------------------------------------------
demo <- sgrq_c_demo_data(n = 5)
print(demo[, c("participant_id", "visit", "q1", "q3", "q4", "q8", "q14")])

scored <- score_sgrq_c(
  demo,
  id_cols = c("participant_id", "visit"),
  booklet = "official",
  convert_to_sgrq = TRUE
)
print(scored)

# -----------------------------------------------------------------------------
# 2) Single questionnaire with full detail
# -----------------------------------------------------------------------------
one <- score_sgrq_c_one(demo[1, , drop = FALSE], return_details = TRUE)
cat("\nSymptoms / Activity / Impacts / Total:\n")
print(unlist(one[c("symptoms", "activity", "impacts", "total")]))
cat("\nPer-item weights (first 10):\n")
print(head(one$item_weight, 10))

# -----------------------------------------------------------------------------
# 3) MINT booklet Q3/Q4 handling (sensitivity pair)
# -----------------------------------------------------------------------------
# Simulate a MINT-coded row: Q3 = "c" (invalid "only with chest infections"),
# Q4 = "c" (means "only with chest infections" in MINT = official weight 36.4)

mint_row <- demo[1, , drop = FALSE]
mint_row$q3 <- "c"
mint_row$q4 <- "c"

primary <- score_sgrq_c(
  mint_row,
  booklet = "mint",
  mint_q3 = "not_at_all",
  id_cols = c("participant_id", "visit")
)

sens_missing <- score_sgrq_c(
  mint_row,
  booklet = "mint",
  mint_q3 = "missing",
  id_cols = c("participant_id", "visit")
)

cat("\nMINT Q3='c' primary (recode -> not at all / weight 0):\n")
print(primary[, c("participant_id", "symptoms", "total", "mint_q3")])

cat("\nMINT Q3='c' sensitivity (treat as missing item):\n")
print(sens_missing[, c("participant_id", "symptoms", "total", "mint_q3")])

# -----------------------------------------------------------------------------
# 4) Custom column names
# -----------------------------------------------------------------------------
renamed <- demo
names(renamed)[names(renamed) == "q1"] <- "SGRQ_Q1"
names(renamed)[names(renamed) == "q3"] <- "SGRQ_Q3"

cols <- sgrq_c_column_template()
cols[["q1"]] <- "SGRQ_Q1"
cols[["q3"]] <- "SGRQ_Q3"

scored_custom <- score_sgrq_c(
  renamed,
  cols = cols,
  id_cols = c("participant_id", "visit")
)
cat("\nCustom column mapping still scores:\n")
print(scored_custom[, c("participant_id", "symptoms", "activity", "impacts", "total")])

# -----------------------------------------------------------------------------
# 5) Your own data
# -----------------------------------------------------------------------------
# scored <- score_sgrq_c(
#   your_data,
#   cols = sgrq_c_column_template(),   # edit names to match your data
#   booklet = "mint",                  # or "official"
#   mint_q3 = "not_at_all",            # primary; also try "missing"
#   convert_to_sgrq = TRUE,
#   id_cols = c("participant_id", "visit")
# )
# write.csv(scored, "sgrq_c_scored.csv", row.names = FALSE)
