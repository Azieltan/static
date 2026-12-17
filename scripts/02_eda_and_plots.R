# Reproducible Exploratory Data Analysis & Publication-Grade Plots
# Usage:
#   Rscript scripts/02_eda_and_plots.R --input data/cleaned/survey_cleaned.csv
#   Rscript scripts/02_eda_and_plots.R --selftest

get_here <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) > 0) dirname(normalizePath(sub("^--file=", "", file_arg[[1]]))) else getwd()
}

here <- get_here()
source(file.path(here, "lib_common.R"))

suppressPackageStartupMessages({
  library(ggplot2)
  library(scales)
})

THEME_REPORT <- theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 12),
    plot.subtitle = element_text(size = 9.5, color = "grey30"),
    panel.grid.minor = element_blank(),
    axis.title = element_text(face = "bold")
  )

save_plot_png <- function(plot_obj, path, width = 7.2, height = 4.6) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggsave(filename = path, plot = plot_obj, width = width, height = height, dpi = 300, bg = "white")
}

summarize_categorical <- function(df, cat_spec, fig_dir) {
  all_rows <- list()
  for (i in seq_len(nrow(cat_spec))) {
    col <- cat_spec$column_name[i]
    lbl <- cat_spec$label[i]
    vals <- df[[col]]
    vals <- vals[!is.na(vals) & nzchar(trimws(as.character(vals)))]
    if (length(vals) == 0) next

    tab <- sort(table(vals), decreasing = TRUE)
    pct <- round(100 * as.numeric(tab) / sum(tab), 2)
    tab_df <- data.frame(
      Variable = col,
      Label = lbl,
      Category = names(tab),
      Count = as.integer(tab),
      Percent = pct,
      Cumulative_Percent = round(cumsum(pct), 2),
      stringsAsFactors = FALSE
    )
    tab_df$Category <- factor(tab_df$Category, levels = tab_df$Category)
    all_rows[[col]] <- tab_df

    cat(sprintf("--- Categorical Variable: %s (%s) ---\n", col, lbl))
    print(tab_df[, c("Category", "Count", "Percent", "Cumulative_Percent")], row.names = FALSE)
    cat(sprintf("Mode: %s (n = %d, %.1f%%)\n\n", as.character(tab_df$Category[1]), tab_df$Count[1], tab_df$Percent[1]))

    p_bar <- ggplot(tab_df, aes(x = Category, y = Count, fill = Category)) +
      geom_col(width = 0.65, show.legend = FALSE) +
      geom_text(aes(label = sprintf("%d (%.1f%%)", Count, Percent)), vjust = -0.35, size = 3.4) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.14))) +
      scale_fill_brewer(palette = "Set2") +
      labs(
        title = sprintf("Distribution of %s", lbl),
        subtitle = sprintf("Valid n = %d", sum(tab)),
        x = lbl,
        y = "Frequency (Count)"
      ) +
      THEME_REPORT
    save_plot_png(p_bar, file.path(fig_dir, sprintf("bar_%s.png", col)))

    p_pie <- ggplot(tab_df, aes(x = "", y = Count, fill = Category)) +
      geom_col(width = 1, color = "white") +
      coord_polar(theta = "y") +
      geom_text(aes(label = sprintf("%.1f%%", Percent)),
                position = position_stack(vjust = 0.5), size = 3.5) +
      scale_fill_brewer(palette = "Set2") +
      labs(title = sprintf("Proportion of %s", lbl), fill = lbl) +
      theme_void(base_size = 11) +
      theme(plot.title = element_text(face = "bold", hjust = 0.5))
    save_plot_png(p_pie, file.path(fig_dir, sprintf("pie_%s.png", col)), width = 6.2, height = 4.6)
  }
  if (length(all_rows) == 0) return(data.frame())
  do.call(rbind, all_rows)
}

summarize_numerical <- function(df, num_spec, id_col, fig_dir) {
  summary_rows <- list()
  outlier_rows <- list()

  for (i in seq_len(nrow(num_spec))) {
    col <- num_spec$column_name[i]
    lbl <- num_spec$label[i]
    unit <- num_spec$unit[i]
    x_label <- format_unit_label(lbl, unit)

    raw_x <- suppressWarnings(as.numeric(df[[col]]))
    valid_idx <- which(is.finite(raw_x))
    x <- raw_x[valid_idx]
    ids <- if (id_col %in% names(df)) as.character(df[[id_col]][valid_idx]) else as.character(valid_idx)
    n_miss <- sum(!is.finite(raw_x))
    if (length(x) == 0) next

    qs <- as.numeric(quantile(x, probs = c(0, 0.25, 0.5, 0.75, 1), names = FALSE, type = 7))
    iqr_val <- qs[4] - qs[2]
    low_fence <- qs[2] - 1.5 * iqr_val
    high_fence <- qs[4] + 1.5 * iqr_val
    out_idx <- which(x < low_fence | x > high_fence)

    sw_w <- NA_real_
    sw_p <- NA_real_
    if (length(x) >= 3 && length(x) <= 5000 && sd(x) > 0) {
      sw <- shapiro.test(x)
      sw_w <- unname(sw$statistic)
      sw_p <- sw$p.value
    }

    row_df <- data.frame(
      Variable = col,
      Label = lbl,
      Unit = unit,
      n = length(x),
      Missing = n_miss,
      Mean = round(mean(x), 4),
      SD = round(sd(x), 4),
      Variance = round(var(x), 4),
      Min = round(qs[1], 4),
      Q1 = round(qs[2], 4),
      Median = round(qs[3], 4),
      Q3 = round(qs[4], 4),
      Max = round(qs[5], 4),
      IQR = round(iqr_val, 4),
      Range = round(qs[5] - qs[1], 4),
      Skewness = round(compute_skewness(x), 4),
      Lower_Fence = round(low_fence, 4),
      Upper_Fence = round(high_fence, 4),
      Outlier_Count = length(out_idx),
      Outlier_IDs = if (length(out_idx) > 0) paste(ids[out_idx], collapse = "; ") else "None",
      Shapiro_W = round(sw_w, 4),
      Shapiro_p = round(sw_p, 4),
      stringsAsFactors = FALSE
    )
    summary_rows[[col]] <- row_df

    if (length(out_idx) > 0) {
      outlier_rows[[col]] <- data.frame(
        Variable = col,
        Unit = unit,
        Respondent_ID = ids[out_idx],
        Value = x[out_idx],
        Direction = ifelse(x[out_idx] < low_fence, "Low (< Q1 - 1.5*IQR)", "High (> Q3 + 1.5*IQR)"),
        stringsAsFactors = FALSE
      )
    }

    cat(sprintf("--- Numerical Variable: %s (%s) ---\n", col, x_label))
    print(row_df[, c("n", "Missing", "Mean", "SD", "Min", "Q1", "Median", "Q3", "Max", "IQR", "Skewness")], row.names = FALSE)
    cat(sprintf("1.5*IQR Fences: [%.3f, %.3f] | Outliers (%d): %s\n",
                low_fence, high_fence, length(out_idx), row_df$Outlier_IDs))
    if (!is.na(sw_p)) {
      cat(sprintf("Shapiro-Wilk Normality Test: W = %.4f, p = %.4f\n\n", sw_w, sw_p))
    } else {
      cat("Shapiro-Wilk Normality Test: not applicable.\n\n")
    }

    plot_df <- data.frame(id = ids, val = x, is_out = seq_along(x) %in% out_idx, stringsAsFactors = FALSE)
    n_bins <- max(6L, min(20L, nclass.Sturges(x)))

    p_hist <- ggplot(plot_df, aes(x = val)) +
      geom_histogram(bins = n_bins, fill = "#4E79A7", color = "white", alpha = 0.9) +
      geom_vline(aes(xintercept = mean(val), linetype = "Mean"), color = "#E15759", linewidth = 0.9) +
      geom_vline(aes(xintercept = median(val), linetype = "Median"), color = "#1B9E77", linewidth = 0.9) +
      scale_linetype_manual(name = "Centre", values = c("Mean" = "dashed", "Median" = "solid")) +
      labs(
        title = sprintf("Histogram of %s", lbl),
        subtitle = sprintf("n = %d | Mean = %.2f, SD = %.2f | Median = %.2f, IQR = %.2f",
                           length(x), mean(x), sd(x), qs[3], iqr_val),
        x = x_label,
        y = "Frequency"
      ) +
      THEME_REPORT
    save_plot_png(p_hist, file.path(fig_dir, sprintf("hist_%s.png", col)))

    p_box <- ggplot(plot_df, aes(x = "", y = val)) +
      geom_boxplot(fill = "#A0CBE8", width = 0.38, outlier.color = "#E15759", outlier.size = 2.4) +
      geom_jitter(width = 0.08, alpha = 0.45, size = 1.6, color = "grey25") +
      labs(
        title = sprintf("Boxplot of %s", lbl),
        subtitle = sprintf("Fences: [%.2f, %.2f] | Flagged outliers: %d", low_fence, high_fence, length(out_idx)),
        x = NULL,
        y = x_label
      ) +
      THEME_REPORT
    if (length(out_idx) > 0) {
      p_box <- p_box + geom_text(
        data = plot_df[plot_df$is_out, , drop = FALSE],
        aes(label = id),
        hjust = -0.25, vjust = 0.4, size = 3.1, color = "#B22222"
      )
    }
    save_plot_png(p_box, file.path(fig_dir, sprintf("box_%s.png", col)), width = 5.4, height = 4.6)

    sw_sub <- if (!is.na(sw_p)) sprintf("Shapiro-Wilk W = %.4f, p = %.4f", sw_w, sw_p) else "Normal Q-Q Diagnostic"
    p_qq <- ggplot(plot_df, aes(sample = val)) +
      stat_qq(color = "#4E79A7", alpha = 0.8, size = 1.9) +
      stat_qq_line(color = "#E15759", linewidth = 0.85) +
      labs(
        title = sprintf("Normal Q-Q Plot of %s", lbl),
        subtitle = sw_sub,
        x = "Theoretical Normal Quantiles",
        y = sprintf("Sample Quantiles: %s", x_label)
      ) +
      THEME_REPORT
    save_plot_png(p_qq, file.path(fig_dir, sprintf("qq_%s.png", col)), width = 5.8, height = 4.6)
  }

  list(
    summary = if (length(summary_rows) > 0) do.call(rbind, summary_rows) else data.frame(),
    outliers = if (length(outlier_rows) > 0) do.call(rbind, outlier_rows) else data.frame()
  )
}

run_bivariate_eda <- function(df, cat_spec, num_spec, fig_dir) {
  cat_num_rows <- list()
  corr_rows <- list()

  # 1. Categorical x Numerical (Grouped summaries & Comparative Boxplots)
  if (nrow(cat_spec) > 0 && nrow(num_spec) > 0) {
    cat("=== Bivariate: Categorical vs Numerical ===\n")
    for (ci in seq_len(nrow(cat_spec))) {
      c_col <- cat_spec$column_name[ci]
      c_lbl <- cat_spec$label[ci]
      for (ni in seq_len(nrow(num_spec))) {
        n_col <- num_spec$column_name[ni]
        n_lbl <- num_spec$label[ni]
        n_unit <- num_spec$unit[ni]
        y_lbl <- format_unit_label(n_lbl, n_unit)

        sub <- df[!is.na(df[[c_col]]) & is.finite(df[[n_col]]), c(c_col, n_col), drop = FALSE]
        if (nrow(sub) == 0) next
        sub[[c_col]] <- as.factor(sub[[c_col]])

        groups <- levels(sub[[c_col]])
        grp_list <- lapply(groups, function(g) {
          v <- sub[[n_col]][sub[[c_col]] == g]
          qs <- as.numeric(quantile(v, probs = c(0, 0.25, 0.5, 0.75, 1), names = FALSE, type = 7))
          data.frame(
            Cat_Var = c_col, Group = g, Num_Var = n_col, Unit = n_unit,
            n = length(v),
            Mean = round(mean(v), 4),
            SD = round(ifelse(length(v) > 1, sd(v), NA_real_), 4),
            Min = round(qs[1], 4), Q1 = round(qs[2], 4), Median = round(qs[3], 4),
            Q3 = round(qs[4], 4), Max = round(qs[5], 4), IQR = round(qs[4] - qs[2], 4),
            stringsAsFactors = FALSE
          )
        })
        grp_df <- do.call(rbind, grp_list)
        key <- paste0(c_col, "__", n_col)
        cat_num_rows[[key]] <- grp_df
        cat(sprintf("\n[%s by %s]\n", n_lbl, c_lbl))
        print(grp_df[, c("Group", "n", "Mean", "SD", "Q1", "Median", "Q3", "IQR")], row.names = FALSE)

        p_cmp <- ggplot(sub, aes(x = .data[[c_col]], y = .data[[n_col]], fill = .data[[c_col]])) +
          geom_boxplot(width = 0.55, alpha = 0.85, outlier.color = "#E15759", show.legend = FALSE) +
          geom_jitter(width = 0.1, alpha = 0.45, size = 1.5, show.legend = FALSE) +
          scale_fill_brewer(palette = "Set2") +
          labs(
            title = sprintf("%s across %s", n_lbl, c_lbl),
            x = c_lbl,
            y = y_lbl
          ) +
          THEME_REPORT
        save_plot_png(p_cmp, file.path(fig_dir, sprintf("bivar_box_%s_vs_%s.png", c_col, n_col)))
      }
    }
    cat("\n")
  }

  # 2. Numerical x Numerical (Scatter plots & Pearson / Spearman correlation)
  if (nrow(num_spec) >= 2) {
    cat("=== Bivariate: Numerical vs Numerical ===\n")
    pairs <- combn(nrow(num_spec), 2, simplify = FALSE)
    for (pr in pairs) {
      i <- pr[1]; j <- pr[2]
      x_col <- num_spec$column_name[i]; x_lbl <- format_unit_label(num_spec$label[i], num_spec$unit[i])
      y_col <- num_spec$column_name[j]; y_lbl <- format_unit_label(num_spec$label[j], num_spec$unit[j])

      sub <- df[is.finite(df[[x_col]]) & is.finite(df[[y_col]]), c(x_col, y_col), drop = FALSE]
      if (nrow(sub) < 3) next
      r_pearson <- cor(sub[[x_col]], sub[[y_col]], method = "pearson")
      r_spearman <- cor(sub[[x_col]], sub[[y_col]], method = "spearman")
      r_test <- cor.test(sub[[x_col]], sub[[y_col]], method = "pearson")

      c_row <- data.frame(
        Var_X = x_col, Var_Y = y_col, n = nrow(sub),
        Pearson_r = round(r_pearson, 4),
        Pearson_p = round(r_test$p.value, 4),
        Spearman_rho = round(r_spearman, 4),
        stringsAsFactors = FALSE
      )
      corr_rows[[paste0(x_col, "__", y_col)]] <- c_row
      print(c_row, row.names = FALSE)

      p_scat <- ggplot(sub, aes(x = .data[[x_col]], y = .data[[y_col]])) +
        geom_point(color = "#4E79A7", size = 2.2, alpha = 0.8) +
        geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#E15759", linewidth = 0.9) +
        labs(
          title = sprintf("Scatter Plot: %s vs %s", num_spec$label[j], num_spec$label[i]),
          subtitle = sprintf("n = %d | Pearson r = %.3f | Spearman rho = %.3f", nrow(sub), r_pearson, r_spearman),
          x = x_lbl,
          y = y_lbl
        ) +
        THEME_REPORT
      save_plot_png(p_scat, file.path(fig_dir, sprintf("bivar_scatter_%s_vs_%s.png", x_col, y_col)))
    }
    cat("\n")
  }

  # 3. Categorical x Categorical (Contingency tables & Grouped Bar Charts)
  if (nrow(cat_spec) >= 2) {
    cat("=== Bivariate: Categorical vs Categorical ===\n")
    pairs <- combn(nrow(cat_spec), 2, simplify = FALSE)
    for (pr in pairs) {
      i <- pr[1]; j <- pr[2]
      c1 <- cat_spec$column_name[i]; l1 <- cat_spec$label[i]
      c2 <- cat_spec$column_name[j]; l2 <- cat_spec$label[j]

      sub <- df[!is.na(df[[c1]]) & !is.na(df[[c2]]), c(c1, c2), drop = FALSE]
      if (nrow(sub) == 0) next
      tbl <- table(sub[[c1]], sub[[c2]])
      cat(sprintf("\nContingency Table (%s vs %s):\n", l1, l2))
      print(addmargins(tbl))
      cat("\nRow Percentages (%):\n")
      print(round(100 * prop.table(tbl, margin = 1), 1))

      plot_tbl <- as.data.frame(tbl, stringsAsFactors = FALSE)
      names(plot_tbl) <- c("Var1", "Var2", "Count")
      p_grp <- ggplot(plot_tbl, aes(x = Var1, y = Count, fill = Var2)) +
        geom_col(position = position_dodge(width = 0.75), width = 0.68) +
        geom_text(aes(label = Count), position = position_dodge(width = 0.75), vjust = -0.35, size = 3.2) +
        scale_y_continuous(expand = expansion(mult = c(0, 0.14))) +
        scale_fill_brewer(palette = "Set2") +
        labs(
          title = sprintf("%s by %s", l1, l2),
          subtitle = sprintf("n = %d", nrow(sub)),
          x = l1, y = "Frequency (Count)", fill = l2
        ) +
        THEME_REPORT
      save_plot_png(p_grp, file.path(fig_dir, sprintf("bivar_bar_%s_vs_%s.png", c1, c2)))
    }
    cat("\n")
  }

  list(
    cat_num = if (length(cat_num_rows) > 0) do.call(rbind, cat_num_rows) else data.frame(),
    corr = if (length(corr_rows) > 0) do.call(rbind, corr_rows) else data.frame()
  )
}

run_eda_pipeline <- function(cleaned_path, spec_path, out_root) {
  spec <- load_variable_spec(spec_path)
  fig_dir <- file.path(out_root, "figures")
  tbl_dir <- file.path(out_root, "tables")
  log_path <- file.path(out_root, "r_eda_appendix.txt")
  dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

  run_with_log(log_path, function() {
    cat("=================================================================\n")
    cat("CDS6224 Assignment 1 — Exploratory Data Analysis Output\n")
    cat("Run Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
    cat("Input Dataset:", cleaned_path, "\n")
    cat("=================================================================\n\n")

    if (!file.exists(cleaned_path)) {
      stop(sprintf("Cleaned CSV not found at '%s'. Run scripts/01_clean_and_audit.R first.", cleaned_path))
    }
    df <- read.csv(cleaned_path, stringsAsFactors = FALSE)
    cat(sprintf("Loaded cleaned dataset: %d observations x %d variables\n\n", nrow(df), ncol(df)))

    id_cols <- spec$column_name[spec$role == "id"]
    id_col <- if (length(id_cols) > 0) id_cols[[1]] else "respondent_id"
    cat_spec <- spec[spec$role == "categorical" & spec$column_name %in% names(df), , drop = FALSE]
    num_spec <- spec[spec$role == "numerical" & spec$column_name %in% names(df), , drop = FALSE]
    for (col in num_spec$column_name) {
      df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
    }

    cat("=== Univariate Categorical Summaries ===\n")
    cat_tbl <- summarize_categorical(df, cat_spec, fig_dir)
    if (nrow(cat_tbl) > 0) write.csv(cat_tbl, file.path(tbl_dir, "categorical_summary.csv"), row.names = FALSE)

    cat("=== Univariate Numerical Summaries & Diagnostics ===\n")
    num_res <- summarize_numerical(df, num_spec, id_col, fig_dir)
    if (nrow(num_res$summary) > 0) write.csv(num_res$summary, file.path(tbl_dir, "numerical_summary.csv"), row.names = FALSE)
    if (nrow(num_res$outliers) > 0) write.csv(num_res$outliers, file.path(tbl_dir, "outliers_detail.csv"), row.names = FALSE)

    biv_res <- run_bivariate_eda(df, cat_spec, num_spec, fig_dir)
    if (nrow(biv_res$cat_num) > 0) write.csv(biv_res$cat_num, file.path(tbl_dir, "bivar_cat_num_summary.csv"), row.names = FALSE)
    if (nrow(biv_res$corr) > 0) write.csv(biv_res$corr, file.path(tbl_dir, "bivar_num_num_corr.csv"), row.names = FALSE)

    figs <- list.files(fig_dir, pattern = "\\.png$")
    cat(sprintf("Generated %d figure(s) in %s\n", length(figs), fig_dir))
  })
}

run_selftest <- function() {
  tmp <- tempfile("sda_eda_test_")
  dir.create(tmp, recursive = TRUE)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)

  # Build synthetic test input strictly in tempdir() from built-in datasets::mtcars
  mt <- datasets::mtcars
  mt$respondent_id <- sprintf("R%03d", seq_len(nrow(mt)))
  mt$trans <- ifelse(mt$am == 1, "Manual", "Automatic")
  mt$cyl_grp <- paste0(mt$cyl, "Cyl")
  in_csv <- file.path(tmp, "cleaned_mtcars.csv")
  write.csv(mt[, c("respondent_id", "trans", "cyl_grp", "mpg", "hp", "wt")], in_csv, row.names = FALSE)

  spec_df <- data.frame(
    column_name = c("respondent_id", "trans", "cyl_grp", "mpg", "hp", "wt"),
    role = c("id", "categorical", "categorical", "numerical", "numerical", "numerical"),
    label = c("Respondent ID", "Transmission", "Cylinders", "Fuel Economy", "Horsepower", "Vehicle Weight"),
    unit = c("", "", "", "mpg", "hp", "1000 lbs"),
    min_val = c(NA, NA, NA, 0, 0, 0),
    max_val = c(NA, NA, NA, 100, 1000, 20),
    allowed_values = c("", "Manual|Automatic", "4Cyl|6Cyl|8Cyl", "", "", ""),
    required = c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE),
    stringsAsFactors = FALSE
  )
  spec_csv <- file.path(tmp, "spec.csv")
  write.csv(spec_df, spec_csv, row.names = FALSE)

  out_dir <- file.path(tmp, "out")
  run_eda_pipeline(in_csv, spec_csv, out_dir)

  stopifnot(
    file.exists(file.path(out_dir, "tables", "categorical_summary.csv")),
    file.exists(file.path(out_dir, "tables", "numerical_summary.csv")),
    file.exists(file.path(out_dir, "tables", "bivar_cat_num_summary.csv")),
    file.exists(file.path(out_dir, "tables", "bivar_num_num_corr.csv")),
    file.exists(file.path(out_dir, "r_eda_appendix.txt")),
    length(list.files(file.path(out_dir, "figures"), pattern = "\\.png$")) >= 10L
  )
  cat("\n[PASS] 02_eda_and_plots.R --selftest succeeded.\n")
}

opts <- parse_cli_args()
if (opts$selftest) {
  run_selftest()
} else {
  root <- get_project_root()
  in_csv <- if (!is.null(opts$input)) opts$input else file.path(root, "data", "cleaned", "survey_cleaned.csv")
  spec_csv <- if (!is.null(opts$spec)) opts$spec else file.path(here, "variable_spec.csv")
  out_dir <- if (!is.null(opts$outdir)) opts$outdir else file.path(root, "output")
  run_eda_pipeline(in_csv, spec_csv, out_dir)
}
