# Shared utilities for CDS6224 Assignment 1 scripts.

get_script_dir <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) > 0) {
    return(dirname(normalizePath(sub("^--file=", "", file_arg[[1]]), mustWork = FALSE)))
  }
  getwd()
}

get_project_root <- function() {
  script_dir <- get_script_dir()
  if (basename(script_dir) == "scripts") {
    return(dirname(script_dir))
  }
  script_dir
}

parse_cli_args <- function(args = commandArgs(trailingOnly = TRUE)) {
  opts <- list(
    input = NULL,
    spec = NULL,
    outdir = NULL,
    selftest = FALSE,
    deduplicate = FALSE
  )
  i <- 1L
  while (i <= length(args)) {
    arg <- args[[i]]
    if (arg == "--selftest") {
      opts$selftest <- TRUE
    } else if (arg == "--deduplicate") {
      opts$deduplicate <- TRUE
    } else if (arg %in% c("--input", "--spec", "--outdir")) {
      if (i == length(args)) {
        stop(sprintf("Missing value after flag: %s", arg))
      }
      key <- sub("^--", "", arg)
      opts[[key]] <- args[[i + 1L]]
      i <- i + 1L
    } else {
      stop(sprintf("Unknown argument: %s", arg))
    }
    i <- i + 1L
  }
  opts
}

load_variable_spec <- function(spec_path) {
  if (!file.exists(spec_path)) {
    stop(sprintf("Variable spec not found: %s", spec_path))
  }
  spec <- read.csv(spec_path, stringsAsFactors = FALSE, na.strings = c("", "NA"))
  req_cols <- c("column_name", "role", "label", "unit", "min_val", "max_val", "allowed_values", "required")
  missing_cols <- setdiff(req_cols, names(spec))
  if (length(missing_cols) > 0) {
    stop(sprintf("variable_spec.csv missing columns: %s", paste(missing_cols, collapse = ", ")))
  }
  valid_roles <- c("id", "eligibility", "categorical", "numerical", "drop_pii")
  bad_roles <- setdiff(unique(spec$role), valid_roles)
  if (length(bad_roles) > 0) {
    stop(sprintf("Invalid role(s) in variable_spec.csv: %s", paste(bad_roles, collapse = ", ")))
  }
  spec$unit[is.na(spec$unit)] <- ""
  spec$allowed_values[is.na(spec$allowed_values)] <- ""
  spec$min_val <- suppressWarnings(as.numeric(spec$min_val))
  spec$max_val <- suppressWarnings(as.numeric(spec$max_val))
  spec$required <- as.logical(spec$required)
  spec
}

split_allowed_values <- function(val_str) {
  if (is.na(val_str) || !nzchar(trimws(val_str))) {
    return(character(0))
  }
  trimws(strsplit(val_str, "\\|", fixed = FALSE)[[1]])
}

format_unit_label <- function(label, unit) {
  if (is.na(unit) || !nzchar(trimws(unit))) {
    return(label)
  }
  sprintf("%s (%s)", label, unit)
}

compute_skewness <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  if (n < 3) {
    return(NA_real_)
  }
  s <- sd(x)
  if (!is.finite(s) || s == 0) {
    return(0)
  }
  m <- mean(x)
  # Adjusted Fisher-Pearson sample skewness G1 (matches SPSS / Excel SKEW)
  (n / ((n - 1) * (n - 2))) * sum(((x - m) / s)^3)
}

run_with_log <- function(log_path, fn) {
  dir.create(dirname(log_path), recursive = TRUE, showWarnings = FALSE)
  con <- file(log_path, open = "wt", encoding = "UTF-8")
  sink(con, split = TRUE)
  on.exit({
    while (sink.number() > 0) {
      sink()
    }
    close(con)
  }, add = TRUE)
  fn()
}
