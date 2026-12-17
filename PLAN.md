# Execution Plan — CDS6224 Assignment 1 (Compressed 6-Day Sprint)

- **Course / Group**: CDS6224 Statistical Data Analysis | Lecture **TC1L** | Tutorial **TT2L** | Group `[TBD]`
- **Topic**: Sleep Habits and Academic Performance among TC1L Students
- **Target Deadline**: `2026-12-20 23:59 +08:00` (Internal freeze: `2026-12-19 20:00`)

## Phase 1: Form Creation & Pre-Collection Pilot (`2026-12-14`)
- [x] Finalize 9-item questionnaire & codebook in `docs/01_questionnaire_and_codebook_draft.md` and mirror schema in `scripts/variable_spec.csv`.
- [x] Create Google Form (disable email collection; set numeric range validation on Q2–Q6) and link responses to Google Sheets (`1kEkVUxFhd2au_1ouvmuAKuN5zK1aYCYvGV-lhm1Jge4`).
- [ ] Run quick pilot feedback with 2–3 peers/tutor **before** posting to TC1L; log adjustments in §E of `docs/01_questionnaire_and_codebook_draft.md`.

## Phase 2: Primary TC1L Data Collection (`2026-12-14` – `2026-12-17`)
- [ ] Distribute exclusively to **TC1L** classmates (target raw `n >= 40` so post-cleaning valid `n >= 30`).
- [ ] Export Google Forms responses as CSV -> rename header columns to match `scripts/variable_spec.csv` (or keep mapping documented) -> save unaltered anonymised raw copy at `data/raw/survey_raw_anonymised.csv`.

## Phase 3: Reproducible Cleaning & EDA (`2026-12-17` – `2026-12-18`)
- [ ] Run `Rscript scripts/01_clean_and_audit.R --input data/raw/survey_raw_anonymised.csv`.
- [ ] Run `Rscript scripts/02_eda_and_plots.R --input data/cleaned/survey_cleaned.csv`.
- [ ] Review `output/r_cleaning_audit.txt`, `output/r_eda_appendix.txt`, `output/tables/*.csv`, and `output/figures/*.png`.

## Phase 4: Report Writing, Contribution Log & Packaging (`2026-12-18` – `2026-12-19`)
- [ ] Fill exact statistics, contextual interpretations, limitations, and Appendices A–D in `docs/02_report_draft.md`.
- [ ] Finalize member names, student IDs, and verifiable evidence in `docs/03_contribution_log_draft.md`.
- [ ] Render PDFs via `scripts/03_render_pdf.ps1`, rename all deliverables with `TT2L_Group <X>_Assignment1_*`, visually inspect every PDF, and submit via eBwise before `2026-12-20 23:59`.
