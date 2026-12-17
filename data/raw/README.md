# Raw Data Folder (`data/raw/`)

Place the **unaltered anonymised raw survey CSV** here after closing data collection, e.g.:
- `data/raw/survey_raw_anonymised.csv`

## Mandatory Rules
1. **No PII**: Before saving to Git, ensure the survey platform did not export respondent names, emails, or student IDs. Replace/keep only anonymous sequential respondent codes (`R001`, `R002`, ...).
2. **Do Not Edit Manually**: Never modify response values in place to "fix" typos or outliers. All exclusions, type coercions, and inconsistency handling must happen reproducibly inside `scripts/01_clean_and_audit.R`.
3. **Zero Fabrication**: All rows must come strictly from real consenting **TC1L** respondents.
