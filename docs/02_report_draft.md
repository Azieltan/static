# CDS6224 Statistical Data Analysis — Assignment 1 Report (Draft)

---

## Cover Page

- **Course**: CDS6224 Statistical Data Analysis (Term 2630)
- **Assessment**: Assignment 1 — Questionnaire Design, Data Collection and Exploratory Analysis
- **Study Title**: Sleep Habits and Academic Performance among TC1L Students
- **Lecture Group (Target Population)**: TC1L
- **Tutorial Group**: TT2L
- **Group**: `[TBD: e.g., Group A]`
- **Submission Date**: `2026-12-17` (Due: 20 December 2026, 11:59 PM)

### Group Members

| No. | Full Name | Student ID | Tutorial Group |
| :--- | :--- | :--- | :--- |
| 1 | `[Member 1 Name]` | `[Student ID]` | TT2L |
| 2 | `[Member 2 Name]` | `[Student ID]` | TT2L |
| 3 | `[Member 3 Name]` | `[Student ID]` | TT2L |
| 4 | `[Member 4 Name]` | `[Student ID]` | TT2L |

---

## 1. Study Background and Objectives *(3 Marks)*

### 1.1 Background & Issue Investigated
University computing students frequently experience irregular sleep schedules, late bedtimes, and short-sleep nights ("all-nighters") due to overlapping assignments, labs, and exam preparation. A common belief among students is that studying longer hours—even at the cost of sleeping less—will yield higher grades, yet insufficient sleep is widely associated with reduced daytime concentration and inconsistent academic performance. Quantifying actual sleep durations, study hours, bedtime patterns, and academic outcomes within a specific university cohort provides empirical evidence on whether longer study time and shorter sleep actually correspond to a higher CGPA, rather than relying on anecdotal assumptions.

### 1.2 Target Population & Study Purpose
- **Target Population**: Undergraduate students currently enrolled in **CDS6224 Statistical Data Analysis, Lecture Group TC1L** at Multimedia University (MMU).
- **Purpose**: To design an ethical, anonymous primary questionnaire, collect verified TC1L responses, and perform exploratory data analysis (EDA) in R examining sleep patterns and academic performance, producing a clean dataset ready for inferential analysis in Assignment 2.

### 1.3 Research Questions
1. **RQ1 (Univariate Distributions)**: What are the typical values (centre), variability (spread), distribution shapes, and potential outliers of weekday sleep duration (`weekday_sleep_hrs`), weekend sleep duration (`weekend_sleep_hrs`), weekly self-study hours (`weekly_study_hrs`), short-sleep nights (`all_nighters_30d`), and academic performance (`cgpa`) among TC1L students?
2. **RQ2 (Group Comparisons — Categorical vs Numerical)**: How do weekday sleep duration and CGPA differ across typical weekday bedtime groups (`bedtime_group`) and between students who consumed caffeinated drinks on 3 or more days in the past 7 days versus those who did not (`caffeine_use`)?
3. **RQ3 (Bivariate Relationships)**: Is there an observable linear or monotonic association between sleep habits (`weekday_sleep_hrs`, `all_nighters_30d`), study effort (`weekly_study_hrs`), and `cgpa`, and how is `bedtime_group` associated with `daytime_sleepiness` in class?

---

## 2. Questionnaire and Sampling Design *(5 Marks)*

### 2.1 Alignment of Questions & Variable Classifications
The final 9-item questionnaire and full codebook are provided in **Appendix D** (`docs/01_questionnaire_and_codebook_draft.md`). Every analytical question maps directly to RQ1–RQ3:
- **Eligibility Filter**: `is_tc1l` (binary nominal) ensures respondents belong strictly to Lecture Group **TC1L**.
- **Five Genuinely Numerical Variables (Ratio Scale with Explicit Units)**: `weekday_sleep_hrs` (`hours/night`), `weekend_sleep_hrs` (`hours/night`), `weekly_study_hrs` (`hours/week`), `cgpa` (`grade points`, `0.00–4.00`), and `all_nighters_30d` (`nights/month`). Exact numerical input with form-level bounds validation avoids the information loss and distortion of pre-binned intervals.
- **Three Categorical Variables**: `bedtime_group` (3-level ordinal), `daytime_sleepiness` (3-level ordinal), and `caffeine_use` (2-level nominal), intentionally kept to 2–3 balanced categories to support **Assignment 2** methods (two-sample CI/t-test, paired t-test, One-Way ANOVA, Chi-Square test of independence, and Simple Linear Regression).

### 2.2 Pre-Collection Questionnaire Feedback
During internal pilot review (`2026-12-14`), team feedback noted that "regularly" in Q9 (`caffeine_use`) was subjective; the item was refined to an objective threshold (`>= 3 days` over the past 7 days) while retaining the `Yes`/`No` binary structure required for two-sample comparisons. `[TBD: Add remaining 1–2 external peer/tutor pilot checks before live launch, e.g., confirming weekly study hours exclude scheduled classes and verifying 1–2 minute completion time.]`

### 2.3 Sampling Method & Sample Size Justification
- **Sampling Method**: Voluntary non-probability (convenience / cohort invitation) sampling distributed exclusively through **TC1L** class channels, enforced with an explicit `is_tc1l` screening item. Potential voluntary response bias and self-report recall bias are acknowledged in Section 5.
- **Sample Size Justification**:
  - Brief requirement: Minimum `n >= 30` valid respondents strictly from **TC1L**.
  - Statistical justification: By the Central Limit Theorem, `n >= 30` provides a baseline for approximate normality of sample means in Assignment 2 confidence intervals and t-tests. Targeting `n >= 40` raw responses buffers against non-TC1L exclusions, duplicates, or missing entries while ensuring workable subgroup sizes across the 2–3 categorical levels for comparative boxplots, One-Way ANOVA, and Chi-Square expected counts (`>= 5`).

---

## 3. Data Collection and Preparation *(4 Marks)*

### 3.1 Collection Procedure & Ethical Safeguards
- **Platform & Window**: Google Forms, open from `2026-12-14` to `2026-12-17`.
- **Voluntary & Anonymous Protocol**: Consent notice displayed on Page 1; email collection disabled; no names or student IDs collected; sequential anonymous IDs (`R001`..`Rnnn`) assigned in R.
- **Raw Data Preservation**: Unaltered anonymised raw export preserved at `data/raw/survey_raw_anonymised.csv`.

### 3.2 Cleaning & Audit Summary
The reproducible cleaning script (`scripts/01_clean_and_audit.R`) processed the unaltered raw export (`data/raw/survey_raw_anonymised.csv`), stripped the `Timestamp` metadata column, assigned sequential anonymous identifiers (`R001`–`R048`), and verified all eligibility, completeness, range, and duplicate checks against `scripts/variable_spec.csv`.

| Audit Step | Count | Action Taken & Rationale |
| :--- | :---: | :--- |
| Raw responses exported | `48` | Retained untouched in `data/raw/survey_raw_anonymised.csv` |
| Excluded (non-TC1L / invalid eligibility) | `0` | All 48 respondents confirmed `is_tc1l = Yes` |
| Exact analytical duplicates detected | `0` | Checked across all 9 analytical columns; none found |
| Missing cells (post-eligibility) | `0` | All 9 required items had 0 missing entries |
| Inconsistent / out-of-range cells resolved | `0` | All categories and numerical values fell within `variable_spec.csv` bounds |
| **Final analytical sample size (`n`)** | **`48`** | Saved to `data/cleaned/survey_cleaned.csv` |

---

## 4. Descriptive Statistics and Visualisation *(6 Marks)*

> **Instruction**: Explain key findings, units, and contextual meaning in this body; place complete raw R console tables and diagnostic logs in Appendices B and C.

### 4.1 Univariate Categorical Summaries
All 48 eligible TC1L respondents answered the three categorical items (`output/tables/categorical_summary.csv`):

| Variable | Category | Count (`n`) | Percent (%) | Modal Category |
| :--- | :--- | :---: | :---: | :--- |
| `bedtime_group` | `Before 12:00 AM` | 12 | 25.00% | **`12:00 AM - 2:00 AM`** (`54.17%`) |
| `bedtime_group` | `12:00 AM - 2:00 AM` | 26 | 54.17% | |
| `bedtime_group` | `After 2:00 AM` | 10 | 20.83% | |
| `daytime_sleepiness` | `Rarely or Never` | 10 | 20.83% | **`Sometimes`** (`58.33%`) |
| `daytime_sleepiness` | `Sometimes` | 28 | 58.33% | |
| `daytime_sleepiness` | `Often or Always` | 10 | 20.83% | |
| `caffeine_use` | `Yes` (`>= 3 days/wk`) | 28 | 58.33% | **`Yes`** (`58.33%`) |
| `caffeine_use` | `No` | 20 | 41.67% | |

- **Contextual Interpretation**: More than three-quarters of sampled TC1L students (`75.00%`, `n = 36`) typically fall asleep at or after midnight (`12:00 AM - 2:00 AM` or `After 2:00 AM`). Correspondingly, `79.17%` (`n = 38`) report that daytime sleepiness affects their lecture/tutorial concentration at least `Sometimes` (`58.33%`) or `Often or Always` (`20.83%`), and `58.33%` (`n = 28`) rely on caffeinated drinks on 3 or more days per week.

![Typical Weekday Bedtime Distribution](../output/figures/bar_bedtime_group.png)
![Daytime Sleepiness Distribution](../output/figures/bar_daytime_sleepiness.png)
![Caffeine Use Distribution](../output/figures/bar_caffeine_use.png)

### 4.2 Univariate Numerical Summaries (Centre, Spread, Shape & Outliers)
Descriptive statistics, 1.5×IQR outlier fences, and Shapiro-Wilk normality tests (`n = 48`, 0 missing) are summarised below (`output/tables/numerical_summary.csv`):

| Variable (Unit) | Mean | SD | Variance | Min | Q1 | Median | Q3 | Max | IQR | Skewness | Outliers (`1.5*IQR`) | Shapiro-Wilk (`W`, `p`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `weekday_sleep_hrs` (`h/night`) | 6.70 | 1.27 | 1.62 | 4.00 | 6.00 | 7.00 | 7.13 | 9.00 | 1.13 | -0.06 | 7 (`R004, R005, R014, R016, R020, R024, R043`) | `W = 0.9422, p = 0.0197` |
| `weekend_sleep_hrs` (`h/night`) | 7.84 | 1.53 | 2.34 | 5.00 | 7.00 | 8.00 | 8.63 | 11.00 | 1.63 | 0.21 | 0 (`None`) | `W = 0.9555, p = 0.0662` |
| `weekly_study_hrs` (`h/week`) | 15.27 | 9.19 | 84.37 | 3.00 | 8.88 | 13.75 | 21.00 | 40.00 | 12.13 | 0.79 | 2 (`R006, R041`: `40 h`) | `W = 0.9334, p = 0.0091` |
| `cgpa` (`grade points`) | 3.23 | 0.33 | 0.11 | 2.55 | 3.01 | 3.19 | 3.48 | 3.87 | 0.47 | 0.13 | 0 (`None`) | `W = 0.9815, p = 0.6426` |
| `all_nighters_30d` (`nights/mo`) | 1.44 | 2.39 | 5.70 | 0 | 0 | 0 | 2.00 | 10 | 2.00 | 2.04 | 5 (`R008, R009, R011, R029, R035`: `6–10`) | `W = 0.6661, p < 0.0001` |

- **Sleep Durations (`weekday_sleep_hrs` vs `weekend_sleep_hrs`)**: Mean weekday sleep is `6.70 hours/night` (Median `7.00`, IQR `1.13`), whereas mean weekend sleep rises to `7.84 hours/night` (Median `8.00`, IQR `1.63`), indicating an average weekend catch-up of `+1.15 hours/night`. `weekend_sleep_hrs` shows no outliers and does not deviate significantly from normality (`p = 0.0662`), whereas `weekday_sleep_hrs` (`p = 0.0197`) flags 7 boundary outliers (`4 h` low and `9 h` high) due to discrete integer/half-hour reporting tightening the IQR (`1.13`).
- **Study Effort & Short-Sleep Nights (`weekly_study_hrs`, `all_nighters_30d`)**: Weekly self-study hours are moderately right-skewed (`Skewness = 0.79`, Mean `15.27`, Median `13.75`), with two high-effort students (`R006`, `R041`) reporting `40 hours/week`. Short-sleep nights (`all_nighters_30d`) are strongly right-skewed (`Skewness = 2.04`, Median `0`, IQR `2.00`), with a small subset (`R008`, `R009`, `R011`, `R029`, `R035`) pulling `6–10` all-nighters in the past month.
- **Academic Performance (`cgpa`)**: CGPA is approximately symmetric (`Skewness = 0.13`, Mean `3.23`, Median `3.19`, SD `0.33`), has zero outliers, and passes the Shapiro-Wilk normality test (`W = 0.9815, p = 0.6426`).

![Weekday Sleep Histogram](../output/figures/hist_weekday_sleep_hrs.png)
![Weekend Sleep Histogram](../output/figures/hist_weekend_sleep_hrs.png)
![CGPA Histogram](../output/figures/hist_cgpa.png)
![CGPA Q-Q Plot](../output/figures/qq_cgpa.png)

### 4.3 Bivariate Exploration
- **Sleep & CGPA across Bedtime and Caffeine Groups (`output/tables/bivar_cat_num_summary.csv`)**:
  - Across `bedtime_group`, students sleeping `Before 12:00 AM` (`n = 12`) average **`7.79 hours/night`** on weekdays (Median `7.75`), compared with **`6.50 hours/night`** for `12:00 AM - 2:00 AM` (`n = 26`, Median `7.00`) and **`5.90 hours/night`** for `After 2:00 AM` (`n = 10`, Median `6.00`). Later bedtime groups also show higher mean all-nighters (`0.75` vs `1.15` vs `3.00` nights/month), while mean CGPA remains tightly clustered (`3.26` vs `3.22` vs `3.22`) with substantial boxplot overlap.
  - Between `caffeine_use` groups, caffeinated (`n = 28`) and non-caffeinated (`n = 20`) students show nearly identical mean CGPA (`3.23` vs `3.23`) and similar weekday sleep (`6.80` vs `6.55 hours/night`), though non-caffeinated students report slightly higher mean weekly study hours (`17.05` vs `14.00 hours/week`).
- **Numerical Relationships (`output/tables/bivar_num_num_corr.csv`)**:
  - `weekday_sleep_hrs` and `weekend_sleep_hrs` exhibit a **strong positive correlation** (`Pearson r = 0.7115, p < 0.0001`; `Spearman rho = 0.6878`).
  - `weekday_sleep_hrs` and `all_nighters_30d` show a **moderate negative correlation** (`r = -0.3612, p = 0.0117`; `rho = -0.4575`), and `weekend_sleep_hrs` vs `all_nighters_30d` shows a similar negative relationship (`r = -0.3915, p = 0.0059`; `rho = -0.4438`).
  - Direct linear correlations with `cgpa` are weak in this exploratory sample: `weekly_study_hrs` vs `cgpa` (`r = 0.1626, p = 0.2694`), `weekday_sleep_hrs` vs `cgpa` (`r = 0.0749, p = 0.6130`), and `all_nighters_30d` vs `cgpa` (`r = -0.1126, p = 0.4461`).
- **Bedtime Group vs Daytime Sleepiness**:
  - Among `After 2:00 AM` sleepers, `30.0%` (`3/10`) experience `Often or Always` daytime sleepiness compared with only `8.3%` (`1/12`) among `Before 12:00 AM` sleepers, while `12:00 AM - 2:00 AM` sleepers sit in between at `23.1%` (`6/26`).

![Weekday Sleep by Bedtime Group](../output/figures/bivar_box_bedtime_group_vs_weekday_sleep_hrs.png)
![CGPA by Bedtime Group](../output/figures/bivar_box_bedtime_group_vs_cgpa.png)
![Weekday vs Weekend Sleep Scatter](../output/figures/bivar_scatter_weekday_sleep_hrs_vs_weekend_sleep_hrs.png)
![Weekly Study Hours vs CGPA Scatter](../output/figures/bivar_scatter_weekly_study_hrs_vs_cgpa.png)
![Bedtime Group vs Daytime Sleepiness](../output/figures/bivar_bar_bedtime_group_vs_daytime_sleepiness.png)

---

## 5. Conclusion, Limitations & Readiness for Assignment 2

- **Key Findings**:
  1. **RQ1**: TC1L students (`n = 48`) average `6.70 hours/night` on weekdays and `7.84 hours/night` on weekends, study `15.27 hours/week` (Median `13.75`), and hold a mean CGPA of `3.23` (`SD = 0.33`).
  2. **RQ2**: Weekday sleep duration drops monotonically with later bedtimes (`7.79 h` before midnight vs `5.90 h` after 2:00 AM), whereas CGPA differs minimally across `bedtime_group` and `caffeine_use` subgroups.
  3. **RQ3**: Weekday sleep correlates strongly with weekend sleep (`r = 0.7115`) and negatively with all-nighters (`r = -0.3612`), while bivariate correlations between sleep/study hours and CGPA are weak (`|r| <= 0.16`).
- **Limitations**: Non-probability voluntary sampling within a single lecture cohort (TC1L) limits external generalisability; self-reported sleep, study hours, and CGPA are subject to recall and rounding bias; and the cross-sectional design cannot establish causality.
- **Assignment 2 Readiness**: The cleaned dataset (`n = 48`, 0 missing values) satisfies baseline sample size requirements (`n >= 30`) for Assignment 2. `cgpa` (`W = 0.9815, p = 0.6426`) and `weekend_sleep_hrs` (`p = 0.0662`) are approximately normal, supporting parametric t-tests/ANOVA/regression, while skewed variables (`weekly_study_hrs`, `all_nighters_30d`) can be paired with non-parametric checks (`Wilcoxon` / `Spearman`). Note that for the `bedtime_group × daytime_sleepiness` contingency table, some cells have counts `< 5`, so Fisher's exact test or category merging may be used alongside Chi-Square in Assignment 2.

---

## 6. Report Organisation and Contribution Evidence *(2 Marks)*

All data processing, statistical tables, and 49 visualisations are fully reproducible via the R pipeline (`scripts/00_check_env.R` → `scripts/01_clean_and_audit.R` → `scripts/02_eda_and_plots.R`) and rendered with `scripts/03_render_pdf.ps1`. Detailed member roles, dates, and verifiable evidence are documented in `docs/03_contribution_log_draft.md`.

---

## Appendices

### Appendix A: R Environment and Reproducibility Setup

`	ext
=================================================================
CDS6224 Assignment 1 — Environment & Project Check
Timestamp: 2026-12-17 15:21:23 +08 
Project Root: C:/Workspace/01_Academics/05_Degree_Sem3_Nov/Statistical Data Analysis/assignment 
R Version: R version 4.6.2 (2026-10-29 ucrt) 
=================================================================

[1] R Packages:
  ggplot2        : 4.0.4
  scales         : 1.4.0
  RColorBrewer   : 1.1.3
  commonmark     : 2.0.0
  knitr          : 1.52
  qpdf           : 1.4.1

[2] PDF Export Toolchain (Chrome / Edge):
  [READY] C:/Program Files/Google/Chrome/Application/chrome.exe 
  [READY] C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe 

[3] Workspace & Data Status:
  [PRESENT]  scripts/variable_spec.csv
  [PRESENT]  docs/01_questionnaire_and_codebook_draft.md
  [PRESENT]  docs/02_report_draft.md
  [PRESENT]  docs/03_contribution_log_draft.md
  [PRESENT]  data/raw/survey_raw_anonymised.csv
  [PRESENT]  data/cleaned/survey_cleaned.csv

Environment check complete.
`

### Appendix B: Data Cleaning and Audit R Output

`	ext
=================================================================
CDS6224 Assignment 1 — Data Cleaning & Audit Transcript
Run Timestamp: 2026-12-17 15:15:52 
Raw Input: c:\Users\Wing Kit\Degree Sem 3 Nov\Statistical Data Analysis\assignment\data\raw\survey_raw_anonymised.csv 
Variable Spec: C:/Workspace/01_Academics/05_Degree_Sem3_Nov/Statistical Data Analysis/assignment/scripts/variable_spec.csv 
=================================================================

[1] Loaded raw dataset: 48 rows x 10 columns
    Dropped PII/metadata column(s): Timestamp
    Assigned sequential anonymous respondent_id (R001..R048).
[2] Eligibility filter (is_tc1l): all 48 respondents confirmed eligible.

[3] Missing Value Audit (Eligible Respondents):
    is_tc1l              : 0 missing
    weekday_sleep_hrs    : 0 missing
    weekend_sleep_hrs    : 0 missing
    weekly_study_hrs     : 0 missing
    cgpa                 : 0 missing
    all_nighters_30d     : 0 missing
    bedtime_group        : 0 missing
    daytime_sleepiness   : 0 missing
    caffeine_use         : 0 missing

[4] Variable Validation & Inconsistency Check:
    Zero invalid category codes, non-numeric entries, or out-of-range values found.

[5] Exact Analytical Duplicate Check: 0 potential duplicate row(s) detected.

[6] Final Cleaning Summary:
                                     Metric Count
                              Raw responses    48
  Excluded (non-TC1L / invalid eligibility)     0
                    Duplicate rows detected     0
                     Duplicate rows removed     0
           Missing cells (post-eligibility)     0
 Inconsistent / out-of-range cells resolved     0
                  Final cleaned sample size    48

Saved cleaned CSV: C:/Workspace/01_Academics/05_Degree_Sem3_Nov/Statistical Data Analysis/assignment/data/cleaned/survey_cleaned.csv 
Saved audit table: C:/Workspace/01_Academics/05_Degree_Sem3_Nov/Statistical Data Analysis/assignment/output/tables/cleaning_audit_summary.csv
`

### Appendix C: Descriptive Statistics, Normality Checks and Correlation R Output

`	ext
=================================================================
CDS6224 Assignment 1 — Exploratory Data Analysis Output
Run Timestamp: 2026-12-17 15:15:53 
Input Dataset: c:\Users\Wing Kit\Degree Sem 3 Nov\Statistical Data Analysis\assignment\data\cleaned\survey_cleaned.csv 
=================================================================

Loaded cleaned dataset: 48 observations x 10 variables

=== Univariate Categorical Summaries ===
--- Categorical Variable: bedtime_group (Typical Weekday Bedtime) ---
           Category Count Percent Cumulative_Percent
 12:00 AM - 2:00 AM    26   54.17              54.17
    Before 12:00 AM    12   25.00              79.17
      After 2:00 AM    10   20.83             100.00
Mode: 12:00 AM - 2:00 AM (n = 26, 54.2%)

--- Categorical Variable: daytime_sleepiness (Daytime Sleepiness Affecting Class Concentration) ---
        Category Count Percent Cumulative_Percent
       Sometimes    28   58.33              58.33
 Often or Always    10   20.83              79.16
 Rarely or Never    10   20.83              99.99
Mode: Sometimes (n = 28, 58.3%)

--- Categorical Variable: caffeine_use (Caffeine Use >=3 Days (Past 7d) for Study/Classes) ---
 Category Count Percent Cumulative_Percent
      Yes    28   58.33              58.33
       No    20   41.67             100.00
Mode: Yes (n = 28, 58.3%)

=== Univariate Numerical Summaries & Diagnostics ===
--- Numerical Variable: weekday_sleep_hrs (Average Weekday Sleep Duration (hours/night)) ---
  n Missing   Mean     SD Min Q1 Median    Q3 Max   IQR Skewness
 48       0 6.6979 1.2747   4  6      7 7.125   9 1.125  -0.0626
1.5*IQR Fences: [4.312, 8.812] | Outliers (7): R004; R005; R014; R016; R020; R024; R043
Shapiro-Wilk Normality Test: W = 0.9422, p = 0.0197

--- Numerical Variable: weekend_sleep_hrs (Average Weekend Sleep Duration (hours/night)) ---
  n Missing   Mean     SD Min Q1 Median    Q3 Max   IQR Skewness
 48       0 7.8438 1.5304   5  7      8 8.625  11 1.625   0.2069
1.5*IQR Fences: [4.562, 11.062] | Outliers (0): None
Shapiro-Wilk Normality Test: W = 0.9555, p = 0.0662

--- Numerical Variable: weekly_study_hrs (Weekly Self-Study Hours (hours/week)) ---
  n Missing    Mean     SD Min    Q1 Median Q3 Max    IQR Skewness
 48       0 15.2708 9.1854   3 8.875  13.75 21  40 12.125   0.7863
1.5*IQR Fences: [-9.312, 39.188] | Outliers (2): R006; R041
Shapiro-Wilk Normality Test: W = 0.9334, p = 0.0091

--- Numerical Variable: cgpa (Current Cumulative GPA (CGPA) (grade points)) ---
  n Missing   Mean     SD  Min     Q1 Median     Q3  Max  IQR Skewness
 48       0 3.2308 0.3315 2.55 3.0075   3.19 3.4775 3.87 0.47   0.1272
1.5*IQR Fences: [2.302, 4.183] | Outliers (0): None
Shapiro-Wilk Normality Test: W = 0.9815, p = 0.6426

--- Numerical Variable: all_nighters_30d (Short-Sleep Nights (<4h) in Past 30 Days (nights/month)) ---
  n Missing   Mean     SD Min Q1 Median Q3 Max IQR Skewness
 48       0 1.4375 2.3871   0  0      0  2  10   2   2.0395
1.5*IQR Fences: [-3.000, 5.000] | Outliers (5): R008; R009; R011; R029; R035
Shapiro-Wilk Normality Test: W = 0.6661, p = 0.0000

=== Bivariate: Categorical vs Numerical ===

[Average Weekday Sleep Duration by Typical Weekday Bedtime]
              Group  n   Mean     SD Q1 Median Q3 IQR
 12:00 AM - 2:00 AM 26 6.5000 1.1136  6   7.00  7   1
      After 2:00 AM 10 5.9000 1.1255  5   6.00  7   2
    Before 12:00 AM 12 7.7917 1.0544  7   7.75  9   2

[Average Weekend Sleep Duration by Typical Weekday Bedtime]
              Group  n   Mean     SD Q1 Median    Q3   IQR
 12:00 AM - 2:00 AM 26 7.8654 1.4937  7   8.00 8.375 1.375
      After 2:00 AM 10 6.6500 1.2483  6   6.50 7.750 1.750
    Before 12:00 AM 12 8.7917 1.1766  8   8.75 9.625 1.625

[Weekly Self-Study Hours by Typical Weekday Bedtime]
              Group  n    Mean      SD   Q1 Median     Q3    IQR
 12:00 AM - 2:00 AM 26 14.9038 11.2357  5.0  11.25 24.000 19.000
      After 2:00 AM 10 17.0500  6.2913 11.5  16.50 20.125  8.625
    Before 12:00 AM 12 14.5833  6.1231 10.0  13.75 20.250 10.250

[Current Cumulative GPA (CGPA) by Typical Weekday Bedtime]
              Group  n   Mean     SD     Q1 Median     Q3    IQR
 12:00 AM - 2:00 AM 26 3.2196 0.2992 2.9800  3.225 3.4300 0.4500
      After 2:00 AM 10 3.2230 0.4022 2.8950  3.160 3.5425 0.6475
    Before 12:00 AM 12 3.2617 0.3639 3.0825  3.160 3.4900 0.4075

[Short-Sleep Nights (<4h) in Past 30 Days by Typical Weekday Bedtime]
              Group  n   Mean     SD Q1 Median   Q3  IQR
 12:00 AM - 2:00 AM 26 1.1538 1.8481  0      0 1.75 1.75
      After 2:00 AM 10 3.0000 3.5901  0      2 4.50 4.50
    Before 12:00 AM 12 0.7500 1.7645  0      0 0.25 0.25

[Average Weekday Sleep Duration by Daytime Sleepiness Affecting Class Concentration]
           Group  n   Mean     SD    Q1 Median    Q3   IQR
 Often or Always 10 5.7500 1.5138 5.000    5.5 6.375 1.375
 Rarely or Never 10 7.0000 1.1547 6.250    7.0 7.750 1.500
       Sometimes 28 6.9286 1.0947 6.375    7.0 7.500 1.125

[Average Weekend Sleep Duration by Daytime Sleepiness Affecting Class Concentration]
           Group  n   Mean     SD   Q1 Median    Q3   IQR
 Often or Always 10 6.8000 1.9889 5.25      6 7.750 2.500
 Rarely or Never 10 8.3500 1.2030 8.00      8 8.750 0.750
       Sometimes 28 8.0357 1.3189 7.00      8 8.625 1.625

[Weekly Self-Study Hours by Daytime Sleepiness Affecting Class Concentration]
           Group  n    Mean      SD   Q1 Median   Q3   IQR
 Often or Always 10 16.6500 11.8370 6.50  17.25 22.0 15.50
 Rarely or Never 10 14.0000  8.3133 7.00  12.50 19.5 12.50
       Sometimes 28 15.2321  8.7077 9.75  13.00 21.0 11.25

[Current Cumulative GPA (CGPA) by Daytime Sleepiness Affecting Class Concentration]
           Group  n   Mean     SD     Q1 Median    Q3    IQR
 Often or Always 10 3.2490 0.2910 3.0750  3.300 3.485 0.4100
 Rarely or Never 10 3.3490 0.1751 3.2825  3.355 3.450 0.1675
       Sometimes 28 3.1821 0.3809 2.8950  3.080 3.340 0.4450

[Short-Sleep Nights (<4h) in Past 30 Days by Daytime Sleepiness Affecting Class Concentration]
           Group  n Mean     SD   Q1 Median   Q3 IQR
 Often or Always 10  2.0 2.4037 0.25    1.5 2.75 2.5
 Rarely or Never 10  0.7 1.8886 0.00    0.0 0.00 0.0
       Sometimes 28  1.5 2.5459 0.00    0.0 2.00 2.0

[Average Weekday Sleep Duration by Caffeine Use >=3 Days (Past 7d) for Study/Classes]
 Group  n   Mean     SD Q1 Median    Q3   IQR
    No 20 6.5500 1.1227  6      7 7.000 1.000
   Yes 28 6.8036 1.3834  6      7 7.625 1.625

[Average Weekend Sleep Duration by Caffeine Use >=3 Days (Past 7d) for Study/Classes]
 Group  n   Mean     SD Q1 Median    Q3   IQR
    No 20 7.6000 1.1192  7      8 8.125 1.125
   Yes 28 8.0179 1.7664  7      8 9.250 2.250

[Weekly Self-Study Hours by Caffeine Use >=3 Days (Past 7d) for Study/Classes]
 Group  n  Mean     SD   Q1 Median     Q3    IQR
    No 20 17.05 9.7413 10.0  16.00 25.250 15.250
   Yes 28 14.00 8.7220  7.5  12.75 17.875 10.375

[Current Cumulative GPA (CGPA) by Caffeine Use >=3 Days (Past 7d) for Study/Classes]
 Group  n   Mean     SD     Q1 Median     Q3   IQR
    No 20 3.2280 0.3830 2.9650   3.27 3.4700 0.505
   Yes 28 3.2329 0.2967 3.0325   3.16 3.4775 0.445

[Short-Sleep Nights (<4h) in Past 30 Days by Caffeine Use >=3 Days (Past 7d) for Study/Classes]
 Group  n   Mean     SD Q1 Median Q3 IQR
    No 20 1.6500 2.7391  0      0  2   2
   Yes 28 1.2857 2.1406  0      0  2   2

=== Bivariate: Numerical vs Numerical ===
             Var_X             Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekday_sleep_hrs weekend_sleep_hrs 48    0.7115         0       0.6878
             Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekday_sleep_hrs weekly_study_hrs 48    0.0217    0.8838       0.0255
             Var_X Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekday_sleep_hrs  cgpa 48    0.0749     0.613       0.0421
             Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekday_sleep_hrs all_nighters_30d 48   -0.3612    0.0117      -0.4575
             Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekend_sleep_hrs weekly_study_hrs 48    0.2138    0.1445       0.1411
             Var_X Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekend_sleep_hrs  cgpa 48    0.0307    0.8361       0.0559
             Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekend_sleep_hrs all_nighters_30d 48   -0.3915    0.0059      -0.4438
            Var_X Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekly_study_hrs  cgpa 48    0.1626    0.2694       0.1216
            Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
 weekly_study_hrs all_nighters_30d 48   -0.1084    0.4634      -0.0549
 Var_X            Var_Y  n Pearson_r Pearson_p Spearman_rho
  cgpa all_nighters_30d 48   -0.1126    0.4461      -0.1746

=== Bivariate: Categorical vs Categorical ===

Contingency Table (Typical Weekday Bedtime vs Daytime Sleepiness Affecting Class Concentration):
                    
                     Often or Always Rarely or Never Sometimes Sum
  12:00 AM - 2:00 AM               6               7        13  26
  After 2:00 AM                    3               1         6  10
  Before 12:00 AM                  1               2         9  12
  Sum                             10              10        28  48

Row Percentages (%):
                    
                     Often or Always Rarely or Never Sometimes
  12:00 AM - 2:00 AM            23.1            26.9      50.0
  After 2:00 AM                 30.0            10.0      60.0
  Before 12:00 AM                8.3            16.7      75.0

Contingency Table (Typical Weekday Bedtime vs Caffeine Use >=3 Days (Past 7d) for Study/Classes):
                    
                     No Yes Sum
  12:00 AM - 2:00 AM 10  16  26
  After 2:00 AM       7   3  10
  Before 12:00 AM     3   9  12
  Sum                20  28  48

Row Percentages (%):
                    
                       No  Yes
  12:00 AM - 2:00 AM 38.5 61.5
  After 2:00 AM      70.0 30.0
  Before 12:00 AM    25.0 75.0

Contingency Table (Daytime Sleepiness Affecting Class Concentration vs Caffeine Use >=3 Days (Past 7d) for Study/Classes):
                 
                  No Yes Sum
  Often or Always  2   8  10
  Rarely or Never  5   5  10
  Sometimes       13  15  28
  Sum             20  28  48

Row Percentages (%):
                 
                    No  Yes
  Often or Always 20.0 80.0
  Rarely or Never 50.0 50.0
  Sometimes       46.4 53.6

Generated 49 figure(s) in C:/Workspace/01_Academics/05_Degree_Sem3_Nov/Statistical Data Analysis/assignment/output/figures
`

### Appendix D: Final Questionnaire and Codebook

# Final Questionnaire and Codebook — Sleep Habits and Academic Performance among TC1L Students

- **Course**: CDS6224 Statistical Data Analysis (Term 2630)
- **Lecture / Target Population**: **TC1L** students only
- **Tutorial Group**: **TT2L** | **Group**: `[TBD: e.g., Group A]`
- **Estimated Completion Time**: 1–2 minutes (9 concise questions)
- **Google Form (Edit)**: `https://docs.google.com/forms/d/1xhdBdShTcNMmQva8zD8ALYqEgTDSJet2GFdApccI4-g/edit`
- **Linked Responses Sheet**: `https://docs.google.com/spreadsheets/d/1kEkVUxFhd2au_1ouvmuAKuN5zK1aYCYvGV-lhm1Jge4/edit?usp=drivesdk`

> **Why this design avoids common rubric pitfalls**: Unlike typical opinion surveys that bin sleep hours or CGPA into ranges (e.g., `5–6 hrs`, `3.33–3.66`), CDS6224 Assignment 1 explicitly requires **genuinely numerical measurements** and warns not to treat arbitrary category codes as continuous data. All 5 numerical items below collect exact numbers with explicit units and Google Forms numeric validation.

---

## A. Google Forms Cover & Consent Statement (Section 1)

**Form Title**: `Sleep Habits and Academic Performance among TC1L Students`

**Form Description (Copy-Paste to Google Forms)**:
> Dear TC1L students,
>
> We are conducting a short survey for our **CDS6224 Statistical Data Analysis** group assignment (TT2L) to investigate the relationship between sleep habits and academic performance among **TC1L** students.
>
> - **Eligibility**: Students currently enrolled in **CDS6224 Lecture Group TC1L**.
> - **Duration**: 9 short questions (approximately 1–2 minutes).
> - **Voluntary & Anonymous**: Participation is completely voluntary. No names, emails, or student IDs are collected. All responses are anonymised with sequential codes (`R001`, `R002`, ...) and used solely for academic analysis in Assignments 1 and 2.
>
> Thank you for your time and contribution!

**Google Forms Settings Checklist (IMPORTANT)**:
- `Responses -> Collect email addresses`: **Do not collect**
- `Responses -> Limit to 1 response`: **Off** (enabling it forces Google login; handle duplicates transparently in `scripts/01_clean_and_audit.R` instead)
- Enable **Response validation** on Q2–Q6 as specified below.

---

## B. Questionnaire Items (Section 2 — Ready for Google Forms)

1. **`is_tc1l`** *(Multiple Choice — Required)*
   - **Question**: Are you currently enrolled in CDS6224 Lecture Group **TC1L**?
   - **Options**: `Yes` / `No`

2. **`weekday_sleep_hrs`** *(Short Answer — Required; Validation: Number -> Between `0` and `16`)*
   - **Question**: Over the past 7 days, what was your average nightly sleep duration on **weekdays (Monday–Friday)**, in hours?
   - **Description / Helper text**: `Enter a number in hours (decimals allowed, e.g., 6.5).`

3. **`weekend_sleep_hrs`** *(Short Answer — Required; Validation: Number -> Between `0` and `16`)*
   - **Question**: Over the past 7 days, what was your average nightly sleep duration on **weekends (Saturday–Sunday)**, in hours?
   - **Description / Helper text**: `Enter a number in hours (decimals allowed, e.g., 8.0).`

4. **`weekly_study_hrs`** *(Short Answer — Required; Validation: Number -> Between `0` and `100`)*
   - **Question**: Over the past 7 days, approximately how many total hours did you spend on **self-study, assignments, and revision** outside scheduled classes?
   - **Description / Helper text**: `Enter a number in hours (e.g., 14.5). Exclude scheduled lectures and tutorials.`

5. **`cgpa`** *(Short Answer — Required; Validation: Number -> Between `0` and `4`)*
   - **Question**: What is your most recent **Cumulative GPA (CGPA)** (or latest trimester GPA if you are in your first trimester)?
   - **Description / Helper text**: `Enter a decimal between 0.00 and 4.00 (e.g., 3.45). Your response is completely anonymous.`

6. **`all_nighters_30d`** *(Short Answer — Required; Validation: Number -> Whole number, Between `0` and `30`)*
   - **Question**: In the past 30 days, how many nights did you sleep **less than 4 hours** due to assignments, projects, or exam preparation?
   - **Description / Helper text**: `Enter a whole number from 0 to 30 (e.g., 2).`

7. **`bedtime_group`** *(Multiple Choice — Required)*
   - **Question**: On typical weekdays, what time do you usually fall asleep?
   - **Options**:
     - `Before 12:00 AM`
     - `12:00 AM - 2:00 AM`
     - `After 2:00 AM`

8. **`daytime_sleepiness`** *(Multiple Choice — Required)*
   - **Question**: Over the past 7 days, how often did daytime sleepiness affect your **concentration during lectures or tutorials**?
   - **Options**:
     - `Rarely or Never`
     - `Sometimes`
     - `Often or Always`

9. **`caffeine_use`** *(Multiple Choice — Required)*
   - **Question**: Over the past 7 days, did you consume caffeinated drinks (coffee, tea, energy drinks) on **3 or more days** to stay awake for classes or studying?
   - **Options**: `Yes` / `No`

---

## C. Variable Codebook (Synced with `scripts/variable_spec.csv`)

| Variable Name | Survey Item Summary | Variable Type | Measurement Scale | Unit | Allowed Values / Codes | Cleaning & Validation Rule | Assignment 2 Analytical Role |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `respondent_id` | Sequential anonymous ID | Identifier | Nominal (ID) | — | `R001`..`Rnnn` | Assigned post-export; zero PII | Traceability & outlier IDs |
| `is_tc1l` | Enrolled in CDS6224 TC1L | Categorical (Binary) | Nominal | — | `Yes`, `No` | Exclude `No` / missing; log count | Eligibility filter (`TC1L` only) |
| `weekday_sleep_hrs` | Avg weekday sleep (past 7d) | Numerical (Continuous) | Ratio | `hours/night` | `0.0` – `16.0` | Coerce numeric; flag OOB / 1.5*IQR outliers | One/two-sample CI & t-test; Regression predictor `X`; Paired t-test |
| `weekend_sleep_hrs` | Avg weekend sleep (past 7d) | Numerical (Continuous) | Ratio | `hours/night` | `0.0` – `16.0` | Coerce numeric; compare vs weekday sleep | Paired t-test (`weekend - weekday` catch-up sleep) |
| `weekly_study_hrs` | Self-study hours (past 7d) | Numerical (Continuous) | Ratio | `hours/week` | `0.0` – `100.0` | Coerce numeric; exclude scheduled class hrs | Regression / correlation control predictor |
| `cgpa` | Most recent CGPA / GPA | Numerical (Continuous) | Ratio | `grade points` | `0.00` – `4.00` | Coerce numeric; check `[0, 4]` bounds | Primary outcome `Y` for ANOVA, t-test & Linear Regression |
| `all_nighters_30d` | Nights <4h sleep (past 30d) | Numerical (Discrete) | Ratio | `nights/month` | `0` – `30` (integer) | Coerce numeric; check `[0, 30]` bounds | Correlation / regression with `cgpa` |
| `bedtime_group` | Typical weekday bedtime | Categorical (3 levels) | Ordinal | — | `Before 12:00 AM`, `12:00 AM - 2:00 AM`, `After 2:00 AM` | Canonical case trim; balanced 3 groups | **One-Way ANOVA** (`cgpa` / sleep across 3 groups); **Chi-Square** |
| `daytime_sleepiness` | Sleepiness in class (past 7d) | Categorical (3 levels) | Ordinal | — | `Rarely or Never`, `Sometimes`, `Often or Always` | Canonical case trim; balanced 3 groups | **Chi-Square Independence Test** (`bedtime_group` × `daytime_sleepiness`) |
| `caffeine_use` | Caffeine >=3 days/wk for study | Categorical (Binary) | Nominal | — | `Yes`, `No` | Canonical case trim | **Two-Sample CI / t-test / F-test**; **Chi-Square** |

---

## D. Ready-to-Send Survey Invitation Message (WhatsApp / Telegram for TC1L)

> Hi everyone in TC1L!
>
> How many hours do you sleep on weekdays, and does it relate to your study habits and CGPA? Our group (TT2L) is conducting a short survey for **CDS6224 Statistical Data Analysis — Assignment 1** on **"Sleep Habits and Academic Performance among TC1L Students."**
>
> The form has only **9 short questions** and takes **1–2 minutes** to complete:
> `[INSERT GOOGLE FORM LINK HERE]`
>
> Participation is completely voluntary and **100% anonymous** (no emails, names, or student IDs are collected), and all responses will be used strictly for this academic assignment.
>
> Thank you so much for helping out!

---

## E. Pre-Collection Questionnaire Feedback (Pilot Review Log)

> Required by Assignment 1 guidelines: *"Obtain feedback on your questionnaire before collecting responses."* Record 2–3 peer or tutor checks **before** posting the live link to TC1L.

| Pilot Reviewer | Date | Feedback Received | Action Taken Before Live Collection |
| :--- | :--- | :--- | :--- |
| `Wei Qi (Team Pilot)` | `2026-12-14` | Subjective wording ("regularly") in Q9 (`caffeine_use`) could be interpreted inconsistently across respondents | Quantified Q9 to an objective threshold (`>= 3 days` over the past 7 days) while keeping `Yes`/`No` binary groups for two-sample testing |
| `[Peer / Tutor 1]` | `[2026-12-14]` | `[e.g., Clarify whether weekly study hours exclude lectures/tutorials]` | `[Added helper text: "Exclude scheduled lectures and tutorials"]` |
| `[Peer 2]` | `[2026-12-14]` | `[e.g., Clarify what first-trimester students enter for CGPA]` | `[Added "(or latest trimester GPA if you are in your first trimester)"]` |
