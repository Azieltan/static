# Reproducible Data Cleaning, Anonymisation & Audit Script
# Usage:
#   Rscript scripts/01_clean_and_audit.R --input data/raw/survey_raw_anonymised.csv
#   Rscript scripts/01_clean_and_audit.R --selftest

get_here <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) > 0) dirname(normalizePath(sub("^--file=", "", file_arg[[1]]))) else getwd()
}

here <- get_here()
source(file.path(here, "lib_common.R"))

DEFAULT_PII_PATTERNS <- c(
  "^timestamp$", "^email", "e-mail", "^name$", "full.?name",
  "student.?id", "matric", "phone", "contact"
)

clean_survey_data <- function(raw_path, spec_path, cleaned_out_path, audit_csv_path,
                              log_path, deduplicate = FALSE) {
  spec <- load_variable_spec(spec_path)

  run_with_log(log_path, function() {
    cat("=================================================================\n")
    cat("CDS6224 Assignment 1 — Data Cleaning & Audit Transcript\n")
    cat("Run Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
    cat("Raw Input:", raw_path, "\n")
    cat("Variable Spec:", spec_path, "\n")
    cat("=================================================================\n\n")

    if (!file.exists(raw_path)) {
      stop(sprintf(
        "Raw survey CSV not found at '%s'.\nPlace unaltered anonymised raw CSV there (or pass --input <path>) after data collection.",
        raw_path
      ))
    }

    raw_df <- read.csv(raw_path, stringsAsFactors = FALSE, check.names = FALSE, na.strings = c("", "NA", "N/A", "na"))
    n_raw <- nrow(raw_df)
    cat(sprintf("[1] Loaded raw dataset: %d rows x %d columns\n", n_raw, ncol(raw_df)))

    # Step 1: Strip any accidental PII columns or spec role == "drop_pii"
    spec_drop_cols <- spec$column_name[spec$role == "drop_pii"]
    pii_pattern_hits <- names(raw_df)[vapply(names(raw_df), function(nm) {
      any(grepl(paste(DEFAULT_PII_PATTERNS, collapse = "|"), tolower(trimws(nm))))
    }, logical(1))]
    cols_to_drop <- unique(intersect(names(raw_df), c(spec_drop_cols, pii_pattern_hits)))
    if (length(cols_to_drop) > 0) {
      cat(sprintf("    Dropped PII/metadata column(s): %s\n", paste(cols_to_drop, collapse = ", ")))
      raw_df <- raw_df[, setdiff(names(raw_df), cols_to_drop), drop = FALSE]
    } else {
      cat("    No PII/metadata columns detected.\n")
    }

    # Step 2: Ensure sequential anonymous respondent_id
    id_cols <- spec$column_name[spec$role == "id"]
    id_col <- if (length(id_cols) > 0) id_cols[[1]] else "respondent_id"
    if (!(id_col %in% names(raw_df))) {
      raw_df[[id_col]] <- sprintf("R%03d", seq_len(nrow(raw_df)))
      cat(sprintf("    Assigned sequential anonymous %s (R001..R%03d).\n", id_col, nrow(raw_df)))
    } else {
      raw_df[[id_col]] <- trimws(as.character(raw_df[[id_col]]))
      bad_id <- is.na(raw_df[[id_col]]) | !nzchar(raw_df[[id_col]])
      if (any(bad_id)) {
        raw_df[[id_col]][bad_id] <- sprintf("R%03d", which(bad_id))
      }
    }

    # Verify expected analytical/eligibility columns exist
    active_spec <- spec[spec$role %in% c("eligibility", "categorical", "numerical"), , drop = FALSE]
    missing_expected <- setdiff(active_spec$column_name, names(raw_df))
    if (length(missing_expected) > 0) {
      stop(sprintf("Raw CSV missing expected column(s) from variable_spec.csv: %s",
                   paste(missing_expected, collapse = ", ")))
    }

    # Step 3: TC1L Eligibility Filter
    elig_cols <- spec$column_name[spec$role == "eligibility"]
    n_excluded_elig <- 0L
    df <- raw_df
    if (length(elig_cols) > 0) {
      for (ec in elig_cols) {
        vals <- tolower(trimws(as.character(df[[ec]])))
        keep <- !is.na(vals) & vals %in% c("yes", "y", "true", "1", "tc1l")
        excluded_ids <- df[[id_col]][!keep]
        n_excluded_elig <- n_excluded_elig + length(excluded_ids)
        if (length(excluded_ids) > 0) {
          cat(sprintf("[2] Eligibility filter (%s): excluded %d non-TC1L/invalid row(s): %s\n",
                      ec, length(excluded_ids), paste(excluded_ids, collapse = ", ")))
        } else {
          cat(sprintf("[2] Eligibility filter (%s): all %d respondents confirmed eligible.\n", ec, nrow(df)))
        }
        df <- df[keep, , drop = FALSE]
      }
    }

    # Step 4: Missing value audit (post-eligibility, pre-imputation/cleaning)
    cat("\n[3] Missing Value Audit (Eligible Respondents):\n")
    total_missing <- 0L
    for (col in active_spec$column_name) {
      if (is.character(df[[col]])) {
        df[[col]] <- trimws(df[[col]])
        df[[col]][!nzchar(df[[col]])] <- NA_character_
      }
      n_na <- sum(is.na(df[[col]]))
      total_missing <- total_missing + n_na
      cat(sprintf("    %-20s : %d missing\n", col, n_na))
    }

    # Step 5: Categorical code & Numerical range consistency checks
    # Normalize categories and numeric types before duplicate detection so case/format variants match cleanly.
    cat("\n[4] Variable Validation & Inconsistency Check:\n")
    n_inconsistent <- 0L
    for (i in seq_len(nrow(active_spec))) {
      row_spec <- active_spec[i, ]
      col <- row_spec$column_name
      if (row_spec$role == "categorical") {
        allowed <- split_allowed_values(row_spec$allowed_values)
        vals <- trimws(as.character(df[[col]]))
        if (length(allowed) > 0) {
          lower_allowed <- tolower(allowed)
          mapped <- vapply(vals, function(v) {
            if (is.na(v)) return(NA_character_)
            hit <- match(tolower(v), lower_allowed)
            if (is.na(hit)) v else allowed[[hit]]
          }, character(1))
          bad <- !is.na(mapped) & !(mapped %in% allowed)
          if (any(bad)) {
            n_inconsistent <- n_inconsistent + sum(bad)
            cat(sprintf("    [INCONSISTENT] %s invalid category code(s) for ID(s): %s -> set to NA\n",
                        col, paste(df[[id_col]][bad], collapse = ", ")))
            mapped[bad] <- NA_character_
          }
          df[[col]] <- mapped
        } else {
          df[[col]] <- vals
        }
      } else if (row_spec$role == "numerical") {
        raw_vals <- df[[col]]
        num_vals <- suppressWarnings(as.numeric(as.character(raw_vals)))
        non_num <- !is.na(raw_vals) & is.na(num_vals)
        if (any(non_num)) {
          n_inconsistent <- n_inconsistent + sum(non_num)
          cat(sprintf("    [INCONSISTENT] %s non-numeric entry for ID(s): %s -> set to NA\n",
                      col, paste(df[[id_col]][non_num], collapse = ", ")))
        }
        out_low <- if (is.finite(row_spec$min_val)) !is.na(num_vals) & num_vals < row_spec$min_val else rep(FALSE, length(num_vals))
        out_high <- if (is.finite(row_spec$max_val)) !is.na(num_vals) & num_vals > row_spec$max_val else rep(FALSE, length(num_vals))
        oob <- out_low | out_high
        if (any(oob)) {
          n_inconsistent <- n_inconsistent + sum(oob)
          cat(sprintf("    [OUT-OF-RANGE] %s outside [%.2f, %.2f] for ID(s): %s -> set to NA\n",
                      col, row_spec$min_val, row_spec$max_val, paste(df[[id_col]][oob], collapse = ", ")))
          num_vals[oob] <- NA_real_
        }
        df[[col]] <- num_vals
      }
    }
    if (n_inconsistent == 0L) {
      cat("    Zero invalid category codes, non-numeric entries, or out-of-range values found.\n")
    }

    # Step 6: Duplicate response audit across standardized analytical columns
    analyt_cols <- spec$column_name[spec$role %in% c("categorical", "numerical")]
    dup_mask <- duplicated(df[, analyt_cols, drop = FALSE])
    n_dups <- sum(dup_mask)
    cat(sprintf("\n[5] Exact Analytical Duplicate Check: %d potential duplicate row(s) detected.\n", n_dups))
    if (n_dups > 0) {
      cat(sprintf("    Flagged ID(s): %s\n", paste(df[[id_col]][dup_mask], collapse = ", ")))
      if (deduplicate) {
        df <- df[!dup_mask, , drop = FALSE]
        cat("    Action: Removed exact duplicate row(s) (--deduplicate enabled).\n")
      } else {
        cat("    Action: Retained for manual verification (pass --deduplicate to auto-drop).\n")
      }
    }

    # Reorder columns cleanly: ID + eligibility + categorical + numerical
    keep_order <- intersect(c(id_col, active_spec$column_name), names(df))
    df <- df[, keep_order, drop = FALSE]

    dir.create(dirname(cleaned_out_path), recursive = TRUE, showWarnings = FALSE)
    write.csv(df, cleaned_out_path, row.names = FALSE, na = "")

    audit_summary <- data.frame(
      Metric = c(
        "Raw responses",
        "Excluded (non-TC1L / invalid eligibility)",
        "Duplicate rows detected",
        "Duplicate rows removed",
        "Missing cells (post-eligibility)",
        "Inconsistent / out-of-range cells resolved",
        "Final cleaned sample size"
      ),
      Count = c(
        n_raw,
        n_excluded_elig,
        n_dups,
        if (deduplicate) n_dups else 0L,
        total_missing,
        n_inconsistent,
        nrow(df)
      ),
      stringsAsFactors = FALSE
    )
    dir.create(dirname(audit_csv_path), recursive = TRUE, showWarnings = FALSE)
    write.csv(audit_summary, audit_csv_path, row.names = FALSE)

    cat("\n[6] Final Cleaning Summary:\n")
    print(audit_summary, row.names = FALSE)
    if (nrow(df) < 30L) {
      cat(sprintf("\n[WARNING] Final sample size (%d) is below minimum required n >= 30.\n", nrow(df)))
    }
    cat("\nSaved cleaned CSV:", cleaned_out_path, "\n")
    cat("Saved audit table:", audit_csv_path, "\n")
  })
}

run_selftest <- function() {
  tmp <- tempfile("sda_clean_test_")
  dir.create(tmp, recursive = TRUE)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)

  spec_path <- file.path(here, "variable_spec.csv")
  raw_path <- file.path(tmp, "raw.csv")
  cleaned_path <- file.path(tmp, "cleaned.csv")
  audit_path <- file.path(tmp, "audit.csv")
  log_path <- file.path(tmp, "audit.txt")

  test_raw <- data.frame(
    Timestamp = c("2026-12-14 10:00", "2026-12-14 10:05", "2026-12-14 10:10", "2026-12-14 10:15", "2026-12-14 10:20"),
    Email = c("a@mmu.edu.my", "b@mmu.edu.my", "c@mmu.edu.my", "d@mmu.edu.my", "e@mmu.edu.my"),
    is_tc1l = c("Yes", "No", "Yes", "Yes", "Yes"),
    weekday_sleep_hrs = c("6.5", "7.0", "6.5", "25", "5.5"),
    weekend_sleep_hrs = c("8.0", "8.5", "8.0", "7.5", ""),
    weekly_study_hrs = c("14.0", "10.0", "14.0", "20.0", "12.0"),
    cgpa = c("3.50", "3.10", "3.50", "3.80", "2.95"),
    all_nighters_30d = c("2", "1", "2", "4", "3"),
    bedtime_group = c("12:00 AM - 2:00 AM", "Before 12:00 AM", "12:00 am - 2:00 am", "After 2:00 AM", "After 2:00 AM"),
    daytime_sleepiness = c("Sometimes", "Rarely or Never", "sometimes", "Often or Always", "Often or Always"),
    caffeine_use = c("Yes", "No", "yes", "Yes", "No"),
    stringsAsFactors = FALSE
  )
  write.csv(test_raw, raw_path, row.names = FALSE)

  clean_survey_data(raw_path, spec_path, cleaned_path, audit_path, log_path, deduplicate = TRUE)

  cleaned <- read.csv(cleaned_path, stringsAsFactors = FALSE)
  audit <- read.csv(audit_path, stringsAsFactors = FALSE)

  stopifnot(
    !("Email" %in% names(cleaned)),
    !("Timestamp" %in% names(cleaned)),
    nrow(cleaned) == 3L,
    audit$Count[audit$Metric == "Excluded (non-TC1L / invalid eligibility)"] == 1L,
    audit$Count[audit$Metric == "Duplicate rows removed"] == 1L,
    is.na(cleaned$weekday_sleep_hrs[cleaned$respondent_id == "R004"])
  )
  cat("\n[PASS] 01_clean_and_audit.R --selftest succeeded.\n")
}

opts <- parse_cli_args()
if (opts$selftest) {
  run_selftest()
} else {
  root <- get_project_root()
  raw_in <- if (!is.null(opts$input)) opts$input else file.path(root, "data", "raw", "survey_raw_anonymised.csv")
  spec_in <- if (!is.null(opts$spec)) opts$spec else file.path(here, "variable_spec.csv")
  out_clean <- file.path(root, "data", "cleaned", "survey_cleaned.csv")
  out_audit_csv <- file.path(root, "output", "tables", "cleaning_audit_summary.csv")
  out_log <- file.path(root, "output", "r_cleaning_audit.txt")
  clean_survey_data(raw_in, spec_in, out_clean, out_audit_csv, out_log, deduplicate = opts$deduplicate)
}
