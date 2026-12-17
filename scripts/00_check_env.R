# Environment & Project Readiness Check for CDS6224 Assignment 1

get_here <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) > 0) dirname(normalizePath(sub("^--file=", "", file_arg[[1]]))) else getwd()
}

here <- get_here()
source(file.path(here, "lib_common.R"))
root <- get_project_root()

cat("=================================================================\n")
cat("CDS6224 Assignment 1 — Environment & Project Check\n")
cat("Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), "\n")
cat("Project Root:", root, "\n")
cat("R Version:", R.version.string, "\n")
cat("=================================================================\n\n")

req_pkgs <- c("ggplot2", "scales", "RColorBrewer", "commonmark", "knitr", "qpdf")
cat("[1] R Packages:\n")
missing_pkgs <- character(0)
for (pkg in req_pkgs) {
  ok <- requireNamespace(pkg, quietly = TRUE)
  ver <- if (ok) as.character(packageVersion(pkg)) else "MISSING"
  cat(sprintf("  %-14s : %s\n", pkg, ver))
  if (!ok) missing_pkgs <- c(missing_pkgs, pkg)
}

cat("\n[2] PDF Export Toolchain (Chrome / Edge):\n")
browser_candidates <- c(
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
)
found_browsers <- browser_candidates[file.exists(browser_candidates)]
if (length(found_browsers) > 0) {
  for (b in found_browsers) cat("  [READY]", b, "\n")
} else {
  cat("  [WARN] Neither Chrome nor Edge found at standard paths.\n")
}

cat("\n[3] Workspace & Data Status:\n")
paths_to_check <- c(
  "scripts/variable_spec.csv",
  "docs/01_questionnaire_and_codebook_draft.md",
  "docs/02_report_draft.md",
  "docs/03_contribution_log_draft.md",
  "data/raw/survey_raw_anonymised.csv",
  "data/cleaned/survey_cleaned.csv"
)
for (rel in paths_to_check) {
  full <- file.path(root, rel)
  status <- if (file.exists(full)) "[PRESENT]" else "[PENDING]"
  cat(sprintf("  %-10s %s\n", status, rel))
}

if (length(missing_pkgs) > 0) {
  stop(sprintf("Missing required R package(s): %s", paste(missing_pkgs, collapse = ", ")))
}
cat("\nEnvironment check complete.\n")
