# =============================================================================
# SGRQ-C scoring (St George's Respiratory Questionnaire for COPD)
# =============================================================================
#
# Source of truth (document this version in any derived analysis):
#   Instrument : SGRQ-C (40-item, COPD-specific)
#   Manual     : SGRQ-C Manual, Version 1.4, January 2023
#   Authors    : Paul W. Jones / Yvonne Forde, St George's, University of London
#   Sections   : §5 Item weights; §6 Scoring algorithm
#   See also   : VERSIONS.md in the repository root
#
# What this file provides:
#   - Official item weights and component maxima
#   - score_sgrq_c(): score one row or a data frame of SGRQ-C responses
#   - Optional handling for the MINT-COPD booklet Q3/Q4 transcription error
#   - Optional conversion of SGRQ-C scores to SGRQ-comparable units
#
# Expected input coding (wide format, one row per questionnaire):
#   Single-choice items (Q1-Q8, Q14):
#     letter codes "a","b","c",... OR 1-based integers OR NA
#   True/False items (Q9a-e, Q10a-f, Q11a-g, Q12a-h, Q13a-e):
#     TRUE/FALSE, 1/0, "True"/"False", "T"/"F", or NA
#
# Default column names (override with `cols`):
#   q1, q2, q3, q4, q5, q6, q7, q8,
#   q9a, q9b, q9c, q9d, q9e,
#   q10a, q10b, q10c, q10d, q10e, q10f,
#   q11a, q11b, q11c, q11d, q11e, q11f, q11g,
#   q12a, q12b, q12c, q12d, q12e, q12f, q12g, q12h,
#   q13a, q13b, q13c, q13d, q13e,
#   q14
#
# Component structure (manual):
#   Symptoms = Q1-Q7
#   Activity  = Q9 + Q12
#   Impacts   = Q8 + Q10 + Q11 + Q13 + Q14
#   Total     = Symptoms + Activity + Impacts
#
# Missing-data rules (manual §6.3):
#   Symptoms: max 1 missed item
#   Activity:  max 3 missed items
#   Impacts:   max 5 missed items
#   If a component exceeds its limit, that component (and Total) are NA.
#   For a missed item, its maximum weight is subtracted from the component
#   and Total denominators.
#
# Multiple responses to a single-choice item (manual §6.4):
#   2 or 3 checked -> average their weights
#   >3 checked     -> treat item as missing
#
# Clinically important difference: ~4 units (indicative).
# =============================================================================

# ---- Official weights --------------------------------------------------------

#' Official SGRQ-C response weights (Manual January 2023)
#'
#' For single-choice questions, names are response letters a, b, c, ...
#' For True/False items, the listed weight is applied when the response is True;
#' False contributes 0.
#'
#' @format Nested list of numeric named weights.
#' @export
SGRQ_C_WEIGHTS <- list(
  # Part 1 - Symptoms
  q1 = c(a = 80.6, b = 46.3, c = 28.1, d = 0.0),                 # cough
  q2 = c(a = 76.8, b = 47.0, c = 30.2, d = 0.0),                 # phlegm
  q3 = c(a = 87.2, b = 50.3, c = 0.0),                           # SOB (official)
  q4 = c(a = 86.2, b = 71.0, c = 45.6, d = 36.4, e = 0.0),       # wheeze (official)
  q5 = c(a = 80.1, b = 52.3, c = 0.0),                           # attacks last year
  q6 = c(a = 93.3, b = 76.6, c = 38.5, d = 0.0),                 # good days
  q7 = c(a = 0.0, b = 62.0),                                    # morning wheeze: no/yes

  # Part 2
  q8 = c(a = 82.9, b = 34.6, c = 0.0),                           # describe chest condition

  q9a = 82.8, q9b = 80.2, q9c = 81.4, q9d = 76.1, q9e = 75.1,

  q10a = 81.1, q10b = 79.1, q10c = 84.5, q10d = 76.8,
  q10e = 87.9, q10f = 84.0,

  q11a = 74.1, q11b = 79.1, q11c = 87.7, q11d = 90.1,
  q11e = 89.9, q11f = 75.7, q11g = 84.5,

  q12a = 74.2, q12b = 81.0, q12c = 71.7, q12d = 70.6,
  q12e = 71.6, q12f = 72.3, q12g = 74.5, q12h = 71.4,

  q13a = 64.8, q13b = 79.8, q13c = 81.0, q13d = 79.1, q13e = 94.0,

  q14 = c(a = 0.0, b = 42.0, c = 84.2, d = 96.7)
)

#' Maximum weight contributed by each item when present (for missing-item adjustment)
#' @export
SGRQ_C_ITEM_MAX <- c(
  q1 = 80.6, q2 = 76.8, q3 = 87.2, q4 = 86.2, q5 = 80.1, q6 = 93.3, q7 = 62.0,
  q8 = 82.9,
  q9a = 82.8, q9b = 80.2, q9c = 81.4, q9d = 76.1, q9e = 75.1,
  q10a = 81.1, q10b = 79.1, q10c = 84.5, q10d = 76.8, q10e = 87.9, q10f = 84.0,
  q11a = 74.1, q11b = 79.1, q11c = 87.7, q11d = 90.1, q11e = 89.9,
  q11f = 75.7, q11g = 84.5,
  q12a = 74.2, q12b = 81.0, q12c = 71.7, q12d = 70.6, q12e = 71.6,
  q12f = 72.3, q12g = 74.5, q12h = 71.4,
  q13a = 64.8, q13b = 79.8, q13c = 81.0, q13d = 79.1, q13e = 94.0,
  q14 = 96.7
)

#' Component maxima when no items are missing (Manual January 2023)
#' @export
SGRQ_C_COMPONENT_MAX <- c(
  symptoms = 566.2,
  activity = 982.9,
  impacts = 1652.8,
  total = 3201.9
)

#' Maximum permitted missing items per component
#' @export
SGRQ_C_MAX_MISSING <- c(
  symptoms = 1L,
  activity = 3L,
  impacts = 5L
)

SYMPTOMS_ITEMS <- c("q1", "q2", "q3", "q4", "q5", "q6", "q7")
ACTIVITY_ITEMS <- c(
  "q9a", "q9b", "q9c", "q9d", "q9e",
  "q12a", "q12b", "q12c", "q12d", "q12e", "q12f", "q12g", "q12h"
)
IMPACTS_ITEMS <- c(
  "q8",
  "q10a", "q10b", "q10c", "q10d", "q10e", "q10f",
  "q11a", "q11b", "q11c", "q11d", "q11e", "q11f", "q11g",
  "q13a", "q13b", "q13c", "q13d", "q13e",
  "q14"
)
SINGLE_CHOICE_ITEMS <- c("q1", "q2", "q3", "q4", "q5", "q6", "q7", "q8", "q14")
BINARY_ITEMS <- setdiff(
  c(SYMPTOMS_ITEMS, ACTIVITY_ITEMS, IMPACTS_ITEMS),
  SINGLE_CHOICE_ITEMS
)

DEFAULT_SGRQ_C_COLS <- stats::setNames(
  c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS),
  c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS)
)

# MINT booklet response maps (transcription error relative to official SGRQ-C)
# Official Q3: a,b,c = most / several / not at all
# MINT Q3:     a,b,c,d = most / several / only with chest infections / not at all
# Official Q4: a,b,c,d,e = most / several / few days / infections / not at all
# MINT Q4:     a,b,c,d   = most / several / infections / not at all
MINT_Q3_WEIGHTS_AS_OFFERED <- c(a = 87.2, b = 50.3, c = NA_real_, d = 0.0)
MINT_Q4_WEIGHTS <- c(a = 86.2, b = 71.0, c = 36.4, d = 0.0)


# ---- Helpers -----------------------------------------------------------------

.as_letter_code <- function(x) {
  if (length(x) == 0L) return(character())
  if (is.factor(x)) x <- as.character(x)
  if (is.numeric(x)) {
    out <- ifelse(is.na(x), NA_character_, letters[as.integer(x)])
    return(out)
  }
  x <- trimws(as.character(x))
  x[x %in% c("", "NA", "N/A", "na", "n/a", ".")] <- NA_character_
  # allow "a", "A", "a.", " a "
  x <- tolower(gsub("[^a-z0-9].*$", "", x))
  # numeric-looking character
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

#' Resolve a single-choice response to an item weight
#'
#' @param response Atomic value, or a vector/list if multiple boxes were ticked.
#' @param weights Named numeric vector of official (or booklet) weights.
#' @return list(weight, status) where status is "ok", "missing", or "multi_avg".
.resolve_single_choice <- function(response, weights) {
  if (is.null(response) || length(response) == 0L || all(is.na(response))) {
    return(list(weight = NA_real_, status = "missing"))
  }

  # Allow multiple selections passed as a single string "a,c" or vector c("a","c")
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
    if (is.na(vals)) {
      return(list(weight = NA_real_, status = "missing"))
    }
    return(list(weight = vals, status = "ok"))
  }

  # Manual §6.4: average multiple; >3 -> missing
  if (length(vals) > 3L || any(is.na(vals))) {
    return(list(weight = NA_real_, status = "missing"))
  }

  list(weight = mean(vals), status = "multi_avg")
}

.resolve_binary <- function(response, weight_if_true) {
  if (is.null(response) || length(response) == 0L || all(is.na(response))) {
    return(list(weight = NA_real_, status = "missing"))
  }
  # If somehow multiple values, require unanimous non-missing
  tf <- .as_binary_true(response)
  tf <- tf[!is.na(tf)]
  if (length(tf) == 0L) {
    return(list(weight = NA_real_, status = "missing"))
  }
  if (length(unique(tf)) > 1L) {
    return(list(weight = NA_real_, status = "missing"))
  }
  list(weight = if (isTRUE(tf[1L])) weight_if_true else 0, status = "ok")
}

.get_cell <- function(row, colname) {
  if (is.null(colname) || is.na(colname) || !nzchar(colname)) return(NA)
  if (!colname %in% names(row)) {
    stop("Column not found in data: ", colname, call. = FALSE)
  }
  row[[colname]]
}

.pct_score <- function(sum_weights, denom) {
  if (is.na(sum_weights) || is.na(denom) || denom <= 0) return(NA_real_)
  100 * sum_weights / denom
}


# ---- Core scoring (one questionnaire) ----------------------------------------

#' Score one SGRQ-C questionnaire
#'
#' @param row A named list or 1-row data.frame of responses.
#' @param cols Named character vector mapping canonical item names to column
#'   names in `row`. Defaults to identical names (q1, q2, ..., q14, q9a, ...).
#' @param booklet One of `"official"` or `"mint"`.
#'   - `"official"`: standard SGRQ-C response options/weights.
#'   - `"mint"`: MINT-COPD booklet coding for Q3/Q4 (see `mint_q3`).
#' @param mint_q3 How to handle MINT Q3 option c ("only with chest infections"):
#'   - `"not_at_all"` (default): weight 0 (primary recommendation)
#'   - `"missing"`: treat as missing item (2023 denominator adjustment)
#'   - `"error"`: leave as NA weight and force item missing
#' @param convert_to_sgrq Logical; if TRUE, also return SGRQ-comparable scores
#'   using the Manual §6.5 equations.
#' @param return_details Logical; if TRUE, include per-item weights and missing
#'   counts in the result.
#'
#' @return A list (or, via [score_sgrq_c()], bound into a data.frame) with:
#'   `symptoms`, `activity`, `impacts`, `total`, and optionally
#'   `symptoms_sgrq`, `activity_sgrq`, `impacts_sgrq`, `total_sgrq`.
#'
#' @examples
#' # Minimal complete example (letters for single-choice; TRUE/FALSE for items)
#' row <- list(
#'   q1 = "a", q2 = "b", q3 = "a", q4 = "c", q5 = "b", q6 = "c", q7 = "b",
#'   q8 = "b",
#'   q9a = TRUE, q9b = TRUE, q9c = FALSE, q9d = TRUE, q9e = TRUE,
#'   q10a = FALSE, q10b = TRUE, q10c = TRUE, q10d = FALSE, q10e = TRUE, q10f = TRUE,
#'   q11a = FALSE, q11b = FALSE, q11c = TRUE, q11d = TRUE, q11e = FALSE,
#'   q11f = FALSE, q11g = TRUE,
#'   q12a = TRUE, q12b = FALSE, q12c = TRUE, q12d = TRUE, q12e = TRUE,
#'   q12f = TRUE, q12g = FALSE, q12h = FALSE,
#'   q13a = TRUE, q13b = FALSE, q13c = FALSE, q13d = FALSE, q13e = FALSE,
#'   q14 = "b"
#' )
#' score_sgrq_c_one(row)
score_sgrq_c_one <- function(row,
                             cols = DEFAULT_SGRQ_C_COLS,
                             booklet = c("official", "mint"),
                             mint_q3 = c("not_at_all", "missing", "error"),
                             convert_to_sgrq = FALSE,
                             return_details = FALSE) {
  booklet <- match.arg(booklet)
  mint_q3 <- match.arg(mint_q3)

  if (is.data.frame(row)) {
    if (nrow(row) != 1L) stop("`row` data.frame must have exactly 1 row.", call. = FALSE)
    row <- as.list(row)
  }
  if (!is.list(row)) stop("`row` must be a list or 1-row data.frame.", call. = FALSE)

  # Ensure all canonical keys exist in cols
  needed <- c(SINGLE_CHOICE_ITEMS, BINARY_ITEMS)
  missing_map <- setdiff(needed, names(cols))
  if (length(missing_map)) {
    stop("cols is missing mappings for: ", paste(missing_map, collapse = ", "), call. = FALSE)
  }

  item_weight <- stats::setNames(rep(NA_real_, length(needed)), needed)
  item_status <- stats::setNames(rep(NA_character_, length(needed)), needed)

  # Build Q3/Q4 weight dictionaries for this booklet
  w <- SGRQ_C_WEIGHTS
  if (identical(booklet, "mint")) {
    q3_w <- MINT_Q3_WEIGHTS_AS_OFFERED
    if (identical(mint_q3, "not_at_all")) {
      q3_w["c"] <- 0.0
    } else {
      # "missing" or "error": option c has no valid weight -> item missing if chosen
      q3_w["c"] <- NA_real_
    }
    w$q3 <- q3_w
    w$q4 <- MINT_Q4_WEIGHTS
  }

  # Single-choice items
  for (item in SINGLE_CHOICE_ITEMS) {
    resp <- .get_cell(row, cols[[item]])
    resolved <- .resolve_single_choice(resp, w[[item]])
    item_weight[[item]] <- resolved$weight
    item_status[[item]] <- resolved$status
  }

  # Binary True/False items
  for (item in BINARY_ITEMS) {
    resp <- .get_cell(row, cols[[item]])
    resolved <- .resolve_binary(resp, SGRQ_C_WEIGHTS[[item]])
    item_weight[[item]] <- resolved$weight
    item_status[[item]] <- resolved$status
  }

  score_component <- function(items, component_name) {
    ww <- item_weight[items]
    miss <- is.na(ww)
    n_miss <- sum(miss)
    max_allowed <- SGRQ_C_MAX_MISSING[[component_name]]

    if (n_miss > max_allowed) {
      return(list(
        score = NA_real_,
        sum_weights = NA_real_,
        denom = NA_real_,
        n_missing = n_miss,
        valid = FALSE
      ))
    }

    denom <- SGRQ_C_COMPONENT_MAX[[component_name]] -
      sum(SGRQ_C_ITEM_MAX[items][miss], na.rm = TRUE)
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

  # Total: only if all three components are valid under their missing rules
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
    total_n_missing = total_n_miss,
    booklet = booklet,
    mint_q3 = if (identical(booklet, "mint")) mint_q3 else NA_character_
  )

  if (isTRUE(convert_to_sgrq)) {
    # Manual §6.5
    out$symptoms_sgrq <- if (is.na(out$symptoms)) NA_real_ else (out$symptoms * 0.99) + 0.94
    out$activity_sgrq <- if (is.na(out$activity)) NA_real_ else (out$activity * 0.87) + 7.01
    out$impacts_sgrq  <- if (is.na(out$impacts))  NA_real_ else (out$impacts  * 0.88) + 2.18
    out$total_sgrq    <- if (is.na(out$total))    NA_real_ else (out$total    * 0.90) + 3.10
  }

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


# ---- Data-frame interface ----------------------------------------------------

#' Score SGRQ-C responses in a data frame
#'
#' @inheritParams score_sgrq_c_one
#' @param data Data frame; one row per completed questionnaire.
#' @param id_cols Optional character vector of columns to keep alongside scores
#'   (e.g. `c("participant_id", "visit")`).
#'
#' @return A data.frame with one row per input row and SGRQ-C component scores.
#'
#' @examples
#' source("sgrq_c_score.R")
#' demo <- sgrq_c_demo_data()
#' score_sgrq_c(demo, convert_to_sgrq = TRUE)
#'
#' # MINT booklet: invalid Q3 option "c" scored as not at all (0)
#' # score_sgrq_c(mint_data, booklet = "mint", mint_q3 = "not_at_all")
#'
#' # Sensitivity: treat invalid MINT Q3 "c" as missing item
#' # score_sgrq_c(mint_data, booklet = "mint", mint_q3 = "missing")
#'
#' @export
score_sgrq_c <- function(data,
                         cols = DEFAULT_SGRQ_C_COLS,
                         booklet = c("official", "mint"),
                         mint_q3 = c("not_at_all", "missing", "error"),
                         convert_to_sgrq = FALSE,
                         id_cols = NULL) {
  booklet <- match.arg(booklet)
  mint_q3 <- match.arg(mint_q3)

  if (!is.data.frame(data)) stop("`data` must be a data.frame.", call. = FALSE)
  if (nrow(data) == 0L) stop("`data` has 0 rows.", call. = FALSE)

  if (!is.null(id_cols)) {
    miss_id <- setdiff(id_cols, names(data))
    if (length(miss_id)) {
      stop("id_cols not found: ", paste(miss_id, collapse = ", "), call. = FALSE)
    }
  }

  scored <- lapply(seq_len(nrow(data)), function(i) {
    res <- score_sgrq_c_one(
      row = data[i, , drop = FALSE],
      cols = cols,
      booklet = booklet,
      mint_q3 = mint_q3,
      convert_to_sgrq = convert_to_sgrq,
      return_details = FALSE
    )
    # drop non-scalar list elements if any
    res[vapply(res, function(z) length(z) == 1L, logical(1))]
  })

  out <- do.call(rbind.data.frame, c(scored, list(stringsAsFactors = FALSE)))
  rownames(out) <- NULL

  if (!is.null(id_cols)) {
    out <- cbind(data[id_cols], out)
  }

  out
}


#' Default column-name template for SGRQ-C scoring
#'
#' @return Named character vector (canonical name = column name).
#' @export
sgrq_c_column_template <- function() {
  DEFAULT_SGRQ_C_COLS
}


#' Build a small demo data set with valid official SGRQ-C coding
#'
#' @param n Number of synthetic rows.
#' @return data.frame ready for [score_sgrq_c()].
#' @export
sgrq_c_demo_data <- function(n = 3L) {
  set.seed(20260812)
  one <- function() {
    list(
      q1 = sample(c("a", "b", "c", "d"), 1),
      q2 = sample(c("a", "b", "c", "d"), 1),
      q3 = sample(c("a", "b", "c"), 1),
      q4 = sample(c("a", "b", "c", "d", "e"), 1),
      q5 = sample(c("a", "b", "c"), 1),
      q6 = sample(c("a", "b", "c", "d"), 1),
      q7 = sample(c("a", "b"), 1),
      q8 = sample(c("a", "b", "c"), 1),
      q9a = sample(c(TRUE, FALSE), 1),
      q9b = sample(c(TRUE, FALSE), 1),
      q9c = sample(c(TRUE, FALSE), 1),
      q9d = sample(c(TRUE, FALSE), 1),
      q9e = sample(c(TRUE, FALSE), 1),
      q10a = sample(c(TRUE, FALSE), 1),
      q10b = sample(c(TRUE, FALSE), 1),
      q10c = sample(c(TRUE, FALSE), 1),
      q10d = sample(c(TRUE, FALSE), 1),
      q10e = sample(c(TRUE, FALSE), 1),
      q10f = sample(c(TRUE, FALSE), 1),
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
      q12g = sample(c(TRUE, FALSE), 1),
      q12h = sample(c(TRUE, FALSE), 1),
      q13a = sample(c(TRUE, FALSE), 1),
      q13b = sample(c(TRUE, FALSE), 1),
      q13c = sample(c(TRUE, FALSE), 1),
      q13d = sample(c(TRUE, FALSE), 1),
      q13e = sample(c(TRUE, FALSE), 1),
      q14 = sample(c("a", "b", "c", "d"), 1)
    )
  }
  rows <- lapply(seq_len(n), function(i) {
    as.data.frame(one(), stringsAsFactors = FALSE)
  })
  df <- do.call(rbind, rows)
  df$participant_id <- paste0("DEMO-", seq_len(n))
  df$visit <- 1L
  # reorder: ids first
  df[, c("participant_id", "visit", names(DEFAULT_SGRQ_C_COLS))]
}
