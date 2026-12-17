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
