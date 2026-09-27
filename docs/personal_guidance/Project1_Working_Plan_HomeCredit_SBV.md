# PROJECT 1 — WORKING PLAN
## Retail Credit Risk Early Warning System & NPL Portfolio Analytics
### (Home Credit Default Risk dataset, mapped to SBV Circular 31/2024/TT-NHNN & Decree 86/2024/NĐ-CP)

**Context for whoever picks up this file (new chat session):** This is a first-ever solo portfolio project, built by a NEU senior (Econometrics/Statistics background, comfortable in Python, SQL skills rusty) targeting a Data Analyst Intern/Fresher role at BIDV (primary) / VietinBank (secondary). Local environment: **MySQL only** (no Postgres/DuckDB assumed available unless installed). No code has been written yet — this file guides *what to do and why*, not exact syntax, since the syntax should be adapted once the real column names are confirmed from the downloaded files.

---

## REGULATORY CHEAT-SHEET (cite these exact sources — verified against primary text)

| Item | Source | Value |
|---|---|---|
| Governing debt-classification circular | **Circular 31/2024/TT-NHNN**, effective July 1, 2024 (replaced Circular 11/2021/TT-NHNN) | Article 10 |
| Nhóm 1 (Standard) | Circular 31/2024, Art. 10.1(a) | Not yet due, or overdue **< 10 days** |
| Nhóm 2 (Special Mention) | Art. 10.1(b) | Overdue **10–90 days** |
| Nhóm 3 (Substandard) | Art. 10.1(c) | Overdue **91–180 days** |
| Nhóm 4 (Doubtful) | Art. 10.1(d) | Overdue **181–360 days** |
| Nhóm 5 (Loss) | Art. 10.1(đ) | Overdue **> 360 days** |
| NPL definition | Circular 31/2024, Art. 3.5 | Nhóm 3 + Nhóm 4 + Nhóm 5 |
| Specific provisioning rates | **Decree 86/2024/NĐ-CP**, July 11, 2024 | N1: 0%, N2: 5%, N3: 20%, N4: 50%, N5: 100% |
| General provision | Decree 86/2024/NĐ-CP | 0.75% of total balance in Nhóm 1–4 |
| Broader governance context (mention, don't cite for classification logic) | Circular 83/2025/TT-NHNN, Dec 31, 2025 | Internal control system requirements, aligned with the 2024 Law on Credit Institutions |

**Rule of thumb when writing your README/SQL comments:** classification logic → cite 31/2024; provisioning % → cite Decree 86/2024; if you want one sentence acknowledging the current governance climate → mention 83/2025 separately, don't merge the citations.

---

## KNOWN DATASET STRUCTURE (Home Credit Default Risk, from public documentation — re-verify exact column names against `HomeCredit_columns_description.csv` once downloaded, since this section is written from memory of a stable, well-documented public dataset)

| File | Grain | Approx. rows | Key columns relevant to this project |
|---|---|---|---|
| `application_train.csv` | 1 row per loan application | ~307K | `SK_ID_CURR`, `TARGET` (1=default), `AMT_INCOME_TOTAL`, `AMT_CREDIT`, `DAYS_BIRTH`, `DAYS_EMPLOYED`, `NAME_CONTRACT_TYPE`, `CODE_GENDER`, demographic/socioeconomic fields |
| `application_test.csv` | Same as above, no `TARGET` | ~48K | Kaggle competition leaderboard artifact — **you don't need this file at all**; it exists for competition submission, not for your project. Use only `application_train.csv` and do your own train/test split. |
| `bureau.csv` | 1 row per previous credit at other institutions | ~1.7M | `SK_ID_CURR`, `SK_ID_BUREAU`, `CREDIT_ACTIVE`, `DAYS_CREDIT`, `CREDIT_DAY_OVERDUE`, `AMT_CREDIT_SUM`, `AMT_CREDIT_SUM_OVERDUE` |
| `bureau_balance.csv` | Monthly snapshot per bureau credit | ~27M | `SK_ID_BUREAU`, `MONTHS_BALANCE` (relative month offset), `STATUS` (0–5 = DPD bucket, C = closed, X = unknown) — **this `STATUS` field is already very close to an SBV debt-group code**, which is a strong asset for this project |
| `previous_application.csv` | 1 row per previous Home Credit application | ~1.67M | `SK_ID_PREV`, `SK_ID_CURR`, `NAME_CONTRACT_STATUS`, `AMT_APPLICATION`, `AMT_CREDIT` |
| `POS_CASH_balance.csv` | Monthly snapshot per previous POS/cash loan | ~10M | `SK_ID_PREV`, `SK_ID_CURR`, `MONTHS_BALANCE`, `CNT_INSTALMENT`, **`SK_DPD`**, **`SK_DPD_DEF`** — DPD is already a literal column here |
| `credit_card_balance.csv` | Monthly snapshot per previous credit card | ~3.8M | `SK_ID_PREV`, `SK_ID_CURR`, `MONTHS_BALANCE`, `AMT_BALANCE`, **`SK_DPD`**, **`SK_DPD_DEF`** |
| `installments_payments.csv` | 1 row per installment due/paid | ~13.6M | `SK_ID_PREV`, `SK_ID_CURR`, `NUM_INSTALMENT_NUMBER`, `DAYS_INSTALMENT` (due date, relative), `DAYS_ENTRY_PAYMENT` (actual payment date, relative), `AMT_INSTALMENT`, `AMT_PAYMENT` |
| `HomeCredit_columns_description.csv` | Data dictionary | — | Read this first, before writing any SQL |

**⚠️ Critical structural fact that changes your plan vs. the original suggestion:** every date-like field above is a **relative day/month offset from each application's own reference date**, not a real calendar date. There is no shared timeline across applicants. This has two consequences you must design around from the start:
1. You **cannot** natively join this data to `vnstock`'s real-calendar SBV macro series (interest rates, GDP, etc.) — if you want a macro overlay, you must deliberately pick a synthetic anchor (e.g., "assume `application_train` spans roughly Q1 2015–Q3 2017, distribute applications evenly or by `DAYS_DECISION` ordering across that window") and **document this assumption explicitly** as a modeling choice, not a fact. This is very different from Project 2/3 where the dates are real.
2. Your `Dim_Date` will be a **relative month-index dimension** (`MONTHS_BALANCE` = 0, -1, -2, …), not a real calendar dimension. That's fine and still demonstrates the same SQL skill — just don't present it to an interviewer as calendar-accurate without the caveat above.

---

## PHASE 0 — Environment Readiness & Data Understanding (NEW — do not skip this, given rusty SQL + first project)

**Purpose:** Prevent the two most common failure modes for a first solo data project: (a) building on a broken environment discovered halfway through, and (b) designing a schema before actually looking at the data.

**Step 0.1 — Confirm MySQL version**
- Run a version check. You need **MySQL 8.0 or later** — window functions (`ROW_NUMBER()`, `LAG()`, `SUM() OVER()`) and CTEs (`WITH ... AS`) **do not exist in MySQL 5.7**. If you're on 5.7, upgrade before writing any SQL, or the entire "Master SQL" pillar of this project (and the DPD/migration-matrix logic specifically) is not achievable in your current environment.
- Also confirm `local_infile` is enabled (needed for fast bulk CSV loading in Step 1.1) and check available disk space — you'll temporarily need ~3x the 2.68GB raw size (raw CSVs + MySQL data files + any staging exports).

**Step 0.2 — Download and do a first-pass manual inspection**
- Download all files from the Kaggle competition page. Skip `application_test.csv` and `sample_submission.csv` — not needed for this project.
- Open `HomeCredit_columns_description.csv` and read it fully before touching SQL — confirm exact column names/types match what's listed above (dataset is stable, but verify).
- In a quick Python/pandas session (not the final pipeline — just exploration), check: row counts per file, `SK_ID_CURR` overlap between `application_train` and each behavioral table, null rates on `TARGET` and key fields, and the actual min/max range of `MONTHS_BALANCE` and `DAYS_INSTALMENT` so you understand the relative-time span you're working with.

**Step 0.3 — Decide your MVP scope vs. stretch scope up front**
Given this is a first project, don't commit to building all four phases at full depth before validating each one works end-to-end on a small slice of data. Recommended approach: build the full pipeline (SQL → Python → Power BI) on a **10–20% random sample of `application_train`'s `SK_ID_CURR` values** (and only the matching rows in the other tables) first. Once the whole pipeline works on the sample, re-run the same scripts against the full dataset. This catches design mistakes cheaply instead of after a 20-minute full-table query.

**Final goal of Phase 0:** A confirmed-working MySQL 8.0+ environment, all files downloaded and dictionary reviewed, and a documented scope decision (sample-first, then scale).

---

## PHASE 1 — Data Warehousing & SQL Engineering

**Purpose:** Transform the 8 raw, normalized Home Credit tables into an analytical Star Schema, and apply the SBV Circular 31/2024 debt-group logic to real DPD data — this is the artifact that proves "Master SQL" and "understands Vietnamese banking regulation" simultaneously.

### Step 1.1 — Bulk ingestion into MySQL
- **Purpose:** Get the raw CSVs into queryable tables without your laptop grinding to a halt on the two large files (`bureau_balance` ~27M rows, `installments_payments` ~13.6M rows).
- **Method:** Use `LOAD DATA LOCAL INFILE` (bulk file load), not row-by-row `INSERT` statements — the difference in load time is typically an order of magnitude or more at this scale. For the two largest tables specifically: create the table with **no secondary indexes first**, bulk-load the data, and only add indexes (on `SK_ID_CURR`, `SK_ID_PREV`, `SK_ID_BUREAU` as appropriate) *after* the load completes — building indexes incrementally during a 10M+ row insert is much slower than building them once at the end.
- **Alternative if MySQL struggles with the two largest files even with bulk load:** pre-aggregate `bureau_balance` and `installments_payments` down to one row per `SK_ID_BUREAU`/`SK_ID_PREV` (e.g., max DPD ever observed, count of late payments, latest status) using pandas or Python's `csv` module *before* loading into MySQL, and load only the aggregated version. This is a legitimate engineering trade-off (not cutting corners) — say so explicitly in your README as "aggregated at ingestion to keep the local warehouse laptop-feasible," which itself reads as sound engineering judgment in interview.
- **Final goal:** All raw tables present in a MySQL schema (e.g., `homecredit_raw`), indexed on join keys.

### Step 1.2 — Star schema design (Fact & Dimension tables)
- **Purpose:** Reorganize the normalized raw tables into an analytical layer that mirrors how a bank's risk data mart is actually structured (origination-grain facts separate from monthly-snapshot-grain facts — this distinction is the single most common mistake junior DAs make, so getting it right is a real differentiator).
- **Design:**
 - `Dim_Client` — one row per `SK_ID_CURR`, built from `application_train` (demographics, income, employment length, contract type, `TARGET`).
 - `Dim_Previous_Loan` — one row per `SK_ID_PREV`, built from `previous_application`.
 - `Dim_Month_Relative` — your "date" dimension, built from the distinct set of `MONTHS_BALANCE` / relative-day values observed. Document clearly that this is relative-month-index, not calendar-accurate (see the structural note above).
 - `Fact_Bureau_Credit` — one row per `SK_ID_BUREAU` per `MONTHS_BALANCE`, from `bureau` joined to `bureau_balance`. Carries the `STATUS` code.
 - `Fact_Loan_Snapshot` — one row per `SK_ID_PREV` per `MONTHS_BALANCE`, from `POS_CASH_balance` UNIONed conceptually with `credit_card_balance` (keep a `product_type` flag to distinguish them) — this is your primary DPD time series, since both source tables already carry `SK_DPD`.
 - `Fact_Installment_Behavior` — one row per installment, from `installments_payments`, with a derived `payment_delay_days = DAYS_ENTRY_PAYMENT - DAYS_INSTALMENT` (positive = late).
- **Final goal:** A queryable star schema where "give me this client's DPD history" is a simple join, not a multi-table crawl through raw normalized tables.

### Step 1.3 — Feature engineering via advanced SQL (the centerpiece "Master SQL" deliverable)
- **Purpose:** Demonstrate window-function fluency on genuinely useful banking features, not toy examples.
- **Method — build these as SQL views or CTEs on top of `Fact_Loan_Snapshot` / `Fact_Installment_Behavior`:**
 - Rolling late-payment counts per client over trailing 3/6/12 relative months, using `SUM(CASE WHEN payment_delay_days > 0 THEN 1 ELSE 0 END) OVER (PARTITION BY SK_ID_CURR ORDER BY relative_month ROWS BETWEEN 11 PRECEDING AND CURRENT ROW)`-style windows.
 - Max DPD ever observed per client, using `MAX(SK_DPD) OVER (PARTITION BY SK_ID_CURR)`.
 - Debt-group sequence per loan, using `LAG(debt_group) OVER (PARTITION BY SK_ID_PREV ORDER BY MONTHS_BALANCE)` — this is what feeds the migration matrix in Phase 3.
- **Method — the SBV mapping itself:** write a `CASE WHEN` transformation directly against `SK_DPD` (from `Fact_Loan_Snapshot`) that implements the exact Circular 31/2024 thresholds from the cheat-sheet above (< 10 → Nhóm 1, 10–90 → Nhóm 2, 91–180 → Nhóm 3, 181–360 → Nhóm 4, > 360 → Nhóm 5). Materialize this as a view or a computed column, not a one-off query — you'll reuse it in Phase 2 and Phase 3.
- **Pitfall to avoid:** don't apply the debt-group mapping at the *client* level directly from a single aggregated "worst DPD ever" number without also keeping the *monthly* granularity — you need the monthly sequence to build a migration matrix (Nhóm 1→2, 2→3, etc.), which is the artifact BIDV/VietinBank risk teams actually review. A single static label per client loses that.
- **Final goal:** A set of SQL views that, queried today, return each loan's/client's current debt group, DPD trend, and rolling late-payment behavior — the direct SQL foundation for both the PD model (Phase 2) and the dashboard (Phase 3).

**Final goal of Phase 1 overall:** A MySQL data mart where a single query returns portfolio-level NPL ratio, migration matrix, and provisioning exposure, in line with Circular 31/2024 and Decree 86/2024.

---

## PHASE 2 — Predictive & Prescriptive Analytics

**Purpose:** Build an interpretable Probability of Default model and translate it into a financial-impact number (provisioning), the way a real BIDV/VietinBank credit risk team would.

### Step 2.1 — Feature selection via WoE & Information Value
- **Purpose:** Regulatory-style variable selection — proves you understand *why* banks don't just throw every column into XGBoost.
- **Method:** Pull your SQL-engineered features (rolling late-payment counts, max DPD, income/credit ratios from `application_train`) into Python. Bin each feature and compute Weight of Evidence and Information Value against `TARGET`. Keep variables in the conventional "useful" IV band (roughly 0.1–0.5); treat anything above ~0.5 with suspicion (often a leakage signal, e.g., a feature that's really just a restatement of the target).
- **Tools:** `optbinning` or a manual WoE implementation in `pandas`/`polars`.
- **Final goal:** A shortlist of WoE-transformed features with documented IV values and a one-line business rationale for each ("this variable captures repeated late-payment behavior in the prior 6 months," etc.).

### Step 2.2 — Logistic regression scorecard
- **Purpose:** Your primary, regulator-defensible model — interpretability is a real banking requirement (a credit committee must be able to explain a rejection), not just a nice-to-have.
- **Method:** Fit logistic regression on the WoE-binned features. Optionally scale the output probability into a conventional score range (e.g., 300–850) using a standard points-to-double-odds transformation, purely for presentation — this is cosmetic, not statistically essential, so don't over-invest time here relative to the modeling itself.
- **Final goal:** A working PD model with coefficients you can explain in plain language for each feature.

### Step 2.3 — Challenger model & explainability
- **Purpose:** Show you understand the modern alternative and its tradeoffs, without abandoning the interpretable primary model.
- **Method:** Fit LightGBM or XGBoost as a challenger on the same feature set (or a richer one, since tree models handle raw non-binned features fine). Use SHAP to extract global feature importance and 2–3 local explanations ("this specific client's risk is driven mainly by X and Y"). Frame this explicitly as a challenger/benchmark model in your writeup, not a replacement — this is the correct framing for a regulated-industry portfolio piece.
- **Tools:** `scikit-learn` or `lightgbm`, `shap`.
- **Final goal:** A documented comparison table (AUC/Gini/KS for both models) plus a short written explanation of why the logistic scorecard remains the production-style choice despite the challenger's likely-higher raw predictive power.

### Step 2.4 — Provisioning / Expected Credit Loss calculation (the "so what" number)
- **Purpose:** Connect the model output to a P&L-relevant figure — this is what turns a classification exercise into a business deliverable.
- **Method:** For each client/loan, take the current SBV debt group (from your Phase 1 SQL view) and apply the Decree 86/2024 rate (0/5/20/50/100%) to the outstanding balance to get a portfolio-level specific-provision estimate. Optionally layer the PD-model score as an *early-warning* signal on top — e.g., "these Nhóm 1/2 clients have a PD score in the top decile, flag for proactive monitoring before they migrate to Nhóm 3+."
- **Final goal:** A single portfolio-level provisioning estimate, plus a ranked watchlist of currently-performing loans with elevated model-predicted risk — this watchlist is your Early Warning System deliverable and feeds directly into the Phase 3 dashboard's EWS tab.

---

## PHASE 3 — Executive Dashboard Design (Power BI)

**Purpose:** Translate the SQL mart and Python model outputs into a C-level reporting tool a CRO would actually use.

### Step 3.1 — Import & model relationships
- Import your star-schema views/tables from MySQL and the Phase 2 scored-client output. Build 1-to-many relationships (`Dim_Client` → `Fact_Loan_Snapshot`, etc.) to form a clean star schema inside Power BI itself — don't just dump flat merged tables in.

### Step 3.2 — DAX development
- Core measures: NPL Ratio (Nhóm 3–5 balance ÷ total balance), Total Provisioning (SUMX over balance × Decree 86/2024 rate by group), rolling MoM/QoQ change (note: since your date dimension is relative-month, use relative-month offsets for time intelligence rather than `SAMEPERIODLASTYEAR`, which assumes a real calendar — this is the one place where the relative-date structural fact directly changes standard DAX patterns).

### Step 3.3 — Tab layout
1. **Executive Summary** — Total Exposure, NPL%, Provisioning Cost, portfolio composition. Audience: CRO.
2. **Migration & Vintage Analysis** — matrix/Sankey view of Nhóm 1→5 transitions over relative months, drill-through by product type (POS vs. credit card vs. cash loan).
3. **Early Warning System** — ranked table of currently-Nhóm-1/2 clients with high model-predicted PD, filterable — the actionable list for a collections/monitoring team.
4. **Macro/Stress-Test What-If** — parameter slider simulating a 1–3 percentage-point NPL shift and its provisioning impact. Given the relative-date limitation, frame this as a **portfolio-composition stress test** (what if X% of Nhóm 1/2 migrated to Nhóm 3+) rather than a macro-rate-driven stress test — you don't have a clean real-calendar bridge to actual SBV rate moves in this dataset, and overclaiming that link would be the kind of gap an interviewer catches immediately.

**Final goal of Phase 3:** An interactive Power BI report where a non-technical reviewer can go from "what's our NPL exposure" to "which specific clients need attention" in under four clicks.

---

## PHASE 4 — Business Storytelling & Portfolio Packaging

**Purpose:** Make sure a recruiter understands the impact without reading a line of code.

- **README structure:** lead with the business impact statement (a specific, defensible number from your own results — don't pre-commit to a number now; write this last, after you know your actual model/portfolio results). Follow with the business questions answered, an ERD of your SQL layer, and an explicit "Data & Methodology Notes" section disclosing: (a) Home Credit is a proxy dataset for methodology demonstration, not real BIDV/VietinBank data; (b) all dates are relative-day offsets, and any calendar-time framing (e.g., stress testing) is scoped accordingly; (c) exact citations for Circular 31/2024, Decree 86/2024, and (contextually) Circular 83/2025.
- **Interview prep — be ready to explain:**
 - Why Home Credit + SBV mapping, instead of a Vietnamese-native dataset (answer: no clean open Vietnamese loan-level dataset exists at this granularity; Home Credit's genuinely relational, multi-table structure with pre-built DPD fields is the best available substitute for demonstrating the same SQL/regulatory skillset).
 - Why logistic regression + WoE over a pure gradient-boosted model (answer: regulatory interpretability requirement, explainability to a credit committee).
 - Why the macro/stress-test tab is portfolio-composition-based rather than rate-shock-based (answer: dataset has no real calendar dates to anchor to actual SBV rate history — and being able to articulate *why* you scoped it that way is itself a strong signal of analytical honesty).


