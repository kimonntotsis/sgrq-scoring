# Example: score original SGRQ (Manual v2.4, March 2022)
#
# Usage (from repo root):
#   setwd("R/sgrq")
#   source("sgrq_score.R")
#   source("example_sgrq.R")

source("sgrq_score.R")

# -----------------------------------------------------------------------------
# 1) Demo data
# -----------------------------------------------------------------------------
demo <- sgrq_demo_data(n = 5)
print(demo[, c("participant_id", "visit", "q1", "q3", "q5", "q9", "q17")])

scored <- score_sgrq(demo, id_cols = c("participant_id", "visit"))
print(scored)

# -----------------------------------------------------------------------------
# 2) Best / worst health checks
# -----------------------------------------------------------------------------
best <- list(
  q1 = "e", q2 = "e", q3 = "e", q4 = "e", q5 = "e", q6 = NA, q7 = "e", q8 = "a",
  q9 = "d", q10 = "c", q17 = "a",
  q11a = F, q11b = F, q11c = F, q11d = F, q11e = F, q11f = F, q11g = F,
  q12a = F, q12b = F, q12c = F, q12d = F, q12e = F, q12f = F,
  q13a = F, q13b = F, q13c = F, q13d = F, q13e = F, q13f = F, q13g = F, q13h = F,
  q14a = F, q14b = F, q14c = F, q14d = F,
  q15a = F, q15b = F, q15c = F, q15d = F, q15e = F, q15f = F, q15g = F, q15h = F, q15i = F,
  q16a = F, q16b = F, q16c = F, q16d = F, q16e = F
)
worst <- list(
  q1 = "a", q2 = "a", q3 = "a", q4 = "a", q5 = "a", q6 = "a", q7 = "a", q8 = "b",
  q9 = "a", q10 = "a", q17 = "d",
  q11a = T, q11b = T, q11c = T, q11d = T, q11e = T, q11f = T, q11g = T,
  q12a = T, q12b = T, q12c = T, q12d = T, q12e = T, q12f = T,
  q13a = T, q13b = T, q13c = T, q13d = T, q13e = T, q13f = T, q13g = T, q13h = T,
  q14a = T, q14b = T, q14c = T, q14d = T,
  q15a = T, q15b = T, q15c = T, q15d = T, q15e = T, q15f = T, q15g = T, q15h = T, q15i = T,
  q16a = T, q16b = T, q16c = T, q16d = T, q16e = T
)

b <- score_sgrq_one(best, return_details = TRUE)
w <- score_sgrq_one(worst)
cat("\nBEST (Q6 skipped/NA; expect symptoms/activity/impacts near 0):\n")
print(unlist(b[c("symptoms", "activity", "impacts", "total", "symptoms_n_missing")]))
cat("Symptoms denom (662.5 - 89.7 if Q6 missing):", b$symptoms_denom, "\n")

cat("\nWORST (expect 100):\n")
print(unlist(w[c("symptoms", "activity", "impacts", "total")]))

# -----------------------------------------------------------------------------
# 3) Custom column names
# -----------------------------------------------------------------------------
renamed <- demo
names(renamed)[names(renamed) == "q1"] <- "SGRQ_Q1"
cols <- sgrq_column_template()
cols[["q1"]] <- "SGRQ_Q1"
scored_custom <- score_sgrq(renamed, cols = cols, id_cols = c("participant_id", "visit"))
cat("\nCustom column mapping:\n")
print(scored_custom[, c("participant_id", "symptoms", "activity", "impacts", "total")])

# -----------------------------------------------------------------------------
# 4) Your own data
# -----------------------------------------------------------------------------
# scored <- score_sgrq(
#   your_data,
#   cols = sgrq_column_template(),  # edit names to match your export
#   id_cols = c("participant_id", "visit")
# )
# write.csv(scored, "sgrq_scored.csv", row.names = FALSE)
