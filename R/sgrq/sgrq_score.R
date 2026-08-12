# =============================================================================
# SGRQ scoring (St George's Respiratory Questionnaire — original / general)
# =============================================================================
#
# Source of truth (document this version in any derived analysis):
#   Instrument : SGRQ (original / general, ~50 items)
#   Manual     : SGRQ Manual, Version 2.4, March 2022
#   Authors    : Paul W. Jones / Yvonne Forde, St George's, University of London
#   Sections   : §7 Item weights; §8 Scoring algorithm
#   See also   : VERSIONS.md in the repository root
#
# This is the original ~50-item SGRQ (NOT the COPD-specific SGRQ-C).
# For SGRQ-C scoring see: ../sgrq_c/sgrq_c_score.R
#
# Component structure:
#   Symptoms = Questions 1-8
#   Activity = Questions 11 + 15
#   Impacts  = Questions 9-10, 12-14, 16-17
#   Total    = all positive responses
#
# Component maxima (no missing):
#   Symptoms 662.5 | Activity 1209.1 | Impacts 2117.8 | Total 3989.4
#
# Missing-item limits (§8):
#   Symptoms max 2 | Activity max 4 | Impacts max 6
#   Missed item maximum weight is subtracted from component and Total denominators.
#
# Multiple responses on single-choice items: average weights (as in Excel calculator).
#
# Expected input (wide; one row per questionnaire):
#   Single-choice: q1-q10, q17 as letters a/b/c/... or 1-based integers or NA
#   True/False:    q11a-g, q12a-f, q13a-h, q14a-d, q15a-i, q16a-e
#                  as TRUE/FALSE, 1/0, "True"/"False", or NA
#
# Notes:
#   - Q6 may be skipped if Q5 = no attacks; code as NA (counts toward Symptoms missing).
#   - Q14 (medication) may be skipped if no medication; code those items NA.
#   - Front-page global health rating is NOT part of SGRQ scoring.
# =============================================================================

# ---- Official weights --------------------------------------------------------

#' Official SGRQ response weights (Manual March 2022)
#' @export
SGRQ_WEIGHTS <- list(
  # Part 1 - Symptoms
  q1 = c(a = 80.6, b = 63.2, c = 29.3, d = 28.1, e = 0.0),   # cough
  q2 = c(a = 76.8, b = 60.0, c = 34.0, d = 30.2, e = 0.0),   # phlegm
  q3 = c(a = 87.2, b = 71.4, c = 43.7, d = 35.7, e = 0.0),   # SOB
  q4 = c(a = 86.2, b = 71.0, c = 45.6, d = 36.4, e = 0.0),   # wheeze
  q5 = c(a = 86.7, b = 73.5, c = 60.3, d = 44.2, e = 0.0),   # severe attacks
  q6 = c(a = 89.7, b = 73.5, c = 58.8, d = 41.9),            # worst attack duration
  q7 = c(a = 93.3, b = 76.6, c = 61.5, d = 15.4, e = 0.0),   # good days
  q8 = c(a = 0.0, b = 62.0),                                  # morning wheeze no/yes

  # Part 2
  q9  = c(a = 83.2, b = 82.5, c = 34.6, d = 0.0),             # describe chest
  q10 = c(a = 88.9, b = 77.6, c = 0.0),                       # employment

  # Q11 Activity - breathless activities
  q11a = 90.6, q11b = 82.8, q11c = 80.2, q11d = 81.4,
  q11e = 76.1, q11f = 75.1, q11g = 72.1,

  # Q12 Impacts - cough / breathlessness
  q12a = 81.1, q12b = 79.1, q12c = 84.5, q12d = 76.8,
  q12e = 87.9, q12f = 84.0,

  # Q13 Impacts - other effects
  q13a = 74.1, q13b = 79.1, q13c = 87.7, q13d = 90.1,
  q13e = 82.3, q13f = 89.9, q13g = 75.7, q13h = 84.5,

  # Q14 Impacts - medication
  q14a = 88.2, q14b = 53.9, q14c = 81.1, q14d = 70.3,

  # Q15 Activity - activities affected
  q15a = 74.2, q15b = 81.0, q15c = 71.7, q15d = 70.6,
  q15e = 71.6, q15f = 72.3, q15g = 74.5, q15h = 71.4, q15i = 63.5,

  # Q16 Impacts - daily life
  q16a = 64.8, q16b = 79.8, q16c = 81.0, q16d = 79.1, q16e = 94.0,

  # Q17 Impacts - overall effect
  q17 = c(a = 0.0, b = 42.0, c = 84.2, d = 96.7)
)

#' Maximum weight per item (for missing-item denominator adjustment)
#' @export
SGRQ_ITEM_MAX <- c(
  q1 = 80.6, q2 = 76.8, q3 = 87.2, q4 = 86.2, q5 = 86.7, q6 = 89.7,
  q7 = 93.3, q8 = 62.0,
  q9 = 83.2, q10 = 88.9,
  q11a = 90.6, q11b = 82.8, q11c = 80.2, q11d = 81.4,
  q11e = 76.1, q11f = 75.1, q11g = 72.1,
  q12a = 81.1, q12b = 79.1, q12c = 84.5, q12d = 76.8,
  q12e = 87.9, q12f = 84.0,
  q13a = 74.1, q13b = 79.1, q13c = 87.7, q13d = 90.1,
  q13e = 82.3, q13f = 89.9, q13g = 75.7, q13h = 84.5,
  q14a = 88.2, q14b = 53.9, q14c = 81.1, q14d = 70.3,
  q15a = 74.2, q15b = 81.0, q15c = 71.7, q15d = 70.6,
  q15e = 71.6, q15f = 72.3, q15g = 74.5, q15h = 71.4, q15i = 63.5,
  q16a = 64.8, q16b = 79.8, q16c = 81.0, q16d = 79.1, q16e = 94.0,
  q17 = 96.7
)

#' Component maxima when no items are missing
#' @export
SGRQ_COMPONENT_MAX <- c(
  symptoms = 662.5,
  activity = 1209.1,
  impacts = 2117.8,
  total = 3989.4
)

#' Maximum permitted missing items per component
#' @export
SGRQ_MAX_MISSING <- c(
  symptoms = 2L,
  activity = 4L,
  impacts = 6L
)

SYMPTOMS_ITEMS <- c("q1", "q2", "q3", "q4", "q5", "q6", "q7", "q8")
ACTIVITY_ITEMS <- c(
  "q11a", "q11b", "q11c", "q11d", "q11e", "q11f", "q11g",
  "q15a", "q15b", "q15c", "q15d", "q15e", "q15f", "q15g", "q15h", "q15i"
)
IMPACTS_ITEMS <- c(
  "q9", "q10",
  "q12a", "q12b", "q12c", "q12d", "q12e", "q12f",
  "q13a", "q13b", "q13c", "q13d", "q13e", "q13f", "q13g", "q13h",
  "q14a", "q14b", "q14c", "q14d",
  "q16a", "q16b", "q16c", "q16d", "q16e",
  "q17"
)
SINGLE_CHOICE_ITEMS <- c("q1", "q2", "q3", "q4", "q5", "q6", "q7", "q8", "q9", "q10", "q17")
BINARY_ITEMS <- setdiff(
  c(SYMPTOMS_ITEMS, ACTIVITY_ITEMS, IMPACTS_ITEMS),
  SINGLE_CHOICE_ITEMS
)

DEFAULT_SGRQ_COLS <- stats::setNames(
  c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS),
  c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS)
)


# ---- Helpers -----------------------------------------------------------------

.as_letter_code <- function(x) {
  if (length(x) == 0L) return(character())
  if (is.factor(x)) x <- as.character(x)
  if (is.numeric(x)) {
    return(ifelse(is.na(x), NA_character_, letters[as.integer(x)]))
  }
  x <- trimws(as.character(x))
  x[x %in% c("", "NA", "N/A", "na", "n/a", ".")] <- NA_character_
  x <- tolower(gsub("[^a-z0-9].*$", "", x))
  num <- suppressWarnings(as.integer(x))
  is_num <- !is.na(num) & grepl("^[0-9]+$", x)
  x[is_num] <- letters[num[is_num]]
  x
}

.as_binary_true <- function(x) {
  if (is.logical(x)) return(x)
  if (is.numeric(x)) {
    out <- rep(NA, length(x))
    out[x %in% c(1, 1L)] <- TRUE
    out[x %in% c(0, 0L)] <- FALSE
    return(out)
  }
  x <- trimws(tolower(as.character(x)))
  out <- rep(NA, length(x))
  out[x %in% c("true", "t", "yes", "y", "1")] <- TRUE
  out[x %in% c("false", "f", "no", "n", "0")] <- FALSE
  out[x %in% c("", "na", "n/a", ".")] <- NA
  out
}

.resolve_single_choice <- function(response, weights) {
  if (is.null(response) || length(response) == 0L || all(is.na(response))) {
    return(list(weight = NA_real_, status = "missing"))
  }
  if (length(response) == 1L && is.character(response) && grepl("[,;/|]", response)) {
    response <- unlist(strsplit(response, "[,;/|]+"))
  }
  codes <- unique(.as_letter_code(response))
  codes <- codes[!is.na(codes) & nzchar(codes)]
  if (length(codes) == 0L) {
    return(list(weight = NA_real_, status = "missing"))
  }
  if (any(!codes %in% names(weights))) {
    bad <- codes[!codes %in% names(weights)]
    stop(
      "Invalid response code(s): ", paste(bad, collapse = ", "),
      ". Allowed: ", paste(names(weights), collapse = ", "),
      call. = FALSE
    )
  }
  vals <- unname(weights[codes])
  if (length(vals) == 1L) {
    if (is.na(vals)) return(list(weight = NA_real_, status = "missing"))
    return(list(weight = vals, status = "ok"))
  }
  # Manual: averaging multiple responses is acceptable
  if (any(is.na(vals))) return(list(weight = NA_real_, status = "missing"))
  list(weight = mean(vals), status = "multi_avg")
}

.resolve_binary <- function(response, weight_if_true) {
  if (is.null(response) || length(response) == 0L || all(is.na(response))) {
    return(list(weight = NA_real_, status = "missing"))
  }
  tf <- .as_binary_true(response)
  tf <- tf[!is.na(tf)]
  if (length(tf) == 0L) return(list(weight = NA_real_, status = "missing"))
  if (length(unique(tf)) > 1L) return(list(weight = NA_real_, status = "missing"))
  list(weight = if (isTRUE(tf[1L])) weight_if_true else 0, status = "ok")
}

.get_cell <- function(row, colname) {
  if (is.null(colname) || is.na(colname) || !nzchar(colname)) return(NA)
  if (!colname %in% names(row)) stop("Column not found in data: ", colname, call. = FALSE)
  row[[colname]]
}

.pct_score <- function(sum_weights, denom) {
  if (is.na(sum_weights) || is.na(denom) || denom <= 0) return(NA_real_)
  100 * sum_weights / denom
}


# ---- Core scoring ------------------------------------------------------------

#' Score one original SGRQ questionnaire
#'
#' @param row Named list or 1-row data.frame of responses.
#' @param cols Named character vector mapping canonical item names -> data columns.
#' @param return_details Logical; include per-item weights if TRUE.
#' @return List with symptoms, activity, impacts, total (0-100).
#' @export
score_sgrq_one <- function(row,
                           cols = DEFAULT_SGRQ_COLS,
                           return_details = FALSE) {
  if (is.data.frame(row)) {
    if (nrow(row) != 1L) stop("`row` data.frame must have exactly 1 row.", call. = FALSE)
    row <- as.list(row)
  }
  if (!is.list(row)) stop("`row` must be a list or 1-row data.frame.", call. = FALSE)

  needed <- c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS)
  missing_map <- setdiff(needed, names(cols))
  if (length(missing_map)) {
    stop("cols is missing mappings for: ", paste(missing_map, collapse = ", "), call. = FALSE)
  }

  item_weight <- stats::setNames(rep(NA_real_, length(needed)), needed)
  item_status <- stats::setNames(rep(NA_character_, length(needed)), needed)

  for (item in SINGLE_CHOICE_ITEMS) {
    resp <- .get_cell(row, cols[[item]])
    resolved <- .resolve_single_choice(resp, SGRQ_WEIGHTS[[item]])
    item_weight[[item]] <- resolved$weight
    item_status[[item]] <- resolved$status
  }
  for (item in BINARY_ITEMS) {
    resp <- .get_cell(row, cols[[item]])
    resolved <- .resolve_binary(resp, SGRQ_WEIGHTS[[item]])
    item_weight[[item]] <- resolved$weight
    item_status[[item]] <- resolved$status
  }

  score_component <- function(items, component_name) {
    ww <- item_weight[items]
    miss <- is.na(ww)
    n_miss <- sum(miss)
    max_allowed <- SGRQ_MAX_MISSING[[component_name]]
    if (n_miss > max_allowed) {
      return(list(
        score = NA_real_, sum_weights = NA_real_, denom = NA_real_,
        n_missing = n_miss, valid = FALSE
      ))
    }
    denom <- SGRQ_COMPONENT_MAX[[component_name]] -
      sum(SGRQ_ITEM_MAX[items][miss], na.rm = TRUE)
    sum_w <- sum(ww[!miss], na.rm = TRUE)
    list(
      score = .pct_score(sum_w, denom),
      sum_weights = sum_w,
      denom = denom,
      n_missing = n_miss,
      valid = TRUE
    )
  }

  sym <- score_component(SYMPTOMS_ITEMS, "symptoms")
  act <- score_component(ACTIVITY_ITEMS, "activity")
  imp <- score_component(IMPACTS_ITEMS, "impacts")

  if (isTRUE(sym$valid) && isTRUE(act$valid) && isTRUE(imp$valid)) {
    total_sum <- sym$sum_weights + act$sum_weights + imp$sum_weights
    total_denom <- sym$denom + act$denom + imp$denom
    total_score <- .pct_score(total_sum, total_denom)
    total_n_miss <- sym$n_missing + act$n_missing + imp$n_missing
  } else {
    total_sum <- total_denom <- total_score <- NA_real_
    total_n_miss <- NA_integer_
  }

  out <- list(
    symptoms = sym$score,
    activity = act$score,
    impacts = imp$score,
    total = total_score,
    symptoms_n_missing = sym$n_missing,
    activity_n_missing = act$n_missing,
    impacts_n_missing = imp$n_missing,
    total_n_missing = total_n_miss
  )

  if (isTRUE(return_details)) {
    out$item_weight <- item_weight
    out$item_status <- item_status
    out$symptoms_sum <- sym$sum_weights
    out$symptoms_denom <- sym$denom
    out$activity_sum <- act$sum_weights
    out$activity_denom <- act$denom
    out$impacts_sum <- imp$sum_weights
    out$impacts_denom <- imp$denom
  }
  out
}


#' Score original SGRQ responses in a data frame
#'
#' @param data Data frame; one row per completed questionnaire.
#' @param cols Column mapping (see [sgrq_column_template()]).
#' @param id_cols Optional ID columns to retain.
#' @return data.frame of component scores.
#' @export
score_sgrq <- function(data,
                       cols = DEFAULT_SGRQ_COLS,
                       id_cols = NULL) {
  if (!is.data.frame(data)) stop("`data` must be a data.frame.", call. = FALSE)
  if (nrow(data) == 0L) stop("`data` has 0 rows.", call. = FALSE)
  if (!is.null(id_cols)) {
    miss_id <- setdiff(id_cols, names(data))
    if (length(miss_id)) stop("id_cols not found: ", paste(miss_id, collapse = ", "), call. = FALSE)
  }

  scored <- lapply(seq_len(nrow(data)), function(i) {
    res <- score_sgrq_one(data[i, , drop = FALSE], cols = cols, return_details = FALSE)
    res[vapply(res, function(z) length(z) == 1L, logical(1))]
  })
  out <- do.call(rbind.data.frame, c(scored, list(stringsAsFactors = FALSE)))
  rownames(out) <- NULL
  if (!is.null(id_cols)) out <- cbind(data[id_cols], out)
  out
}


#' Default column-name template for original SGRQ
#' @export
sgrq_column_template <- function() DEFAULT_SGRQ_COLS


#' Small demo data set with valid original SGRQ coding
#' @param n Number of rows.
#' @export
sgrq_demo_data <- function(n = 3L) {
  set.seed(20260812)
  one <- function() {
    as.data.frame(list(
      q1 = sample(letters[1:5], 1),
      q2 = sample(letters[1:5], 1),
      q3 = sample(letters[1:5], 1),
      q4 = sample(letters[1:5], 1),
      q5 = sample(letters[1:5], 1),
      q6 = sample(letters[1:4], 1),
      q7 = sample(letters[1:5], 1),
      q8 = sample(letters[1:2], 1),
      q9 = sample(letters[1:4], 1),
      q10 = sample(letters[1:3], 1),
      q11a = sample(c(TRUE, FALSE), 1),
      q11b = sample(c(TRUE, FALSE), 1),
      q11c = sample(c(TRUE, FALSE), 1),
      q11d = sample(c(TRUE, FALSE), 1),
      q11e = sample(c(TRUE, FALSE), 1),
      q11f = sample(c(TRUE, FALSE), 1),
      q11g = sample(c(TRUE, FALSE), 1),
      q12a = sample(c(TRUE, FALSE), 1),
      q12b = sample(c(TRUE, FALSE), 1),
      q12c = sample(c(TRUE, FALSE), 1),
      q12d = sample(c(TRUE, FALSE), 1),
      q12e = sample(c(TRUE, FALSE), 1),
      q12f = sample(c(TRUE, FALSE), 1),
      q13a = sample(c(TRUE, FALSE), 1),
      q13b = sample(c(TRUE, FALSE), 1),
      q13c = sample(c(TRUE, FALSE), 1),
      q13d = sample(c(TRUE, FALSE), 1),
      q13e = sample(c(TRUE, FALSE), 1),
      q13f = sample(c(TRUE, FALSE), 1),
      q13g = sample(c(TRUE, FALSE), 1),
      q13h = sample(c(TRUE, FALSE), 1),
      q14a = sample(c(TRUE, FALSE), 1),
      q14b = sample(c(TRUE, FALSE), 1),
      q14c = sample(c(TRUE, FALSE), 1),
      q14d = sample(c(TRUE, FALSE), 1),
      q15a = sample(c(TRUE, FALSE), 1),
      q15b = sample(c(TRUE, FALSE), 1),
      q15c = sample(c(TRUE, FALSE), 1),
      q15d = sample(c(TRUE, FALSE), 1),
      q15e = sample(c(TRUE, FALSE), 1),
      q15f = sample(c(TRUE, FALSE), 1),
      q15g = sample(c(TRUE, FALSE), 1),
      q15h = sample(c(TRUE, FALSE), 1),
      q15i = sample(c(TRUE, FALSE), 1),
      q16a = sample(c(TRUE, FALSE), 1),
      q16b = sample(c(TRUE, FALSE), 1),
      q16c = sample(c(TRUE, FALSE), 1),
      q16d = sample(c(TRUE, FALSE), 1),
      q16e = sample(c(TRUE, FALSE), 1),
      q17 = sample(letters[1:4], 1)
    ), stringsAsFactors = FALSE)
  }
  rows <- lapply(seq_len(n), function(i) one())
  df <- do.call(rbind, rows)
  df$participant_id <- paste0("DEMO-", seq_len(n))
  df$visit <- 1L
  df[, c("participant_id", "visit", names(DEFAULT_SGRQ_COLS))]
}
