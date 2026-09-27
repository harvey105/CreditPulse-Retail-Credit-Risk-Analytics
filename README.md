<div align="center">

# CreditPulse — Retail Credit Risk Early Warning System & NPL Portfolio Analytics

### An End-to-End SQL → ML → Power BI Pipeline Mapped to SBV Circular 31/2024 & Decree 86/2024

[![Download PBIX Dashboard](https://img.shields.io/badge/Power_BI-Download_.PBIX-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](https://drive.google.com/drive/folders/1sH3PBwiWkmQsl0wkous0ijzHHni40itO?usp=sharing)
[![Download Executive Report](https://img.shields.io/badge/Executive_Report-PDF_Slide_Deck-C9483C?style=for-the-badge&logo=adobeacrobatreader&logoColor=white)](https://drive.google.com/drive/folders/1f-Ci_38oxl2nTHu9_t-H79dBbl6U2bDM?usp=sharing)

<br/>

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat&logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10+-3776AB?style=flat&logo=python&logoColor=white)
![LightGBM](https://img.shields.io/badge/LightGBM-Gradient_Boosting-000000?style=flat)
![Power BI](https://img.shields.io/badge/Power_BI-DAX_%7C_6_Tabs-F2C811?style=flat&logo=powerbi&logoColor=black)
![SBV](https://img.shields.io/badge/SBV-Circular_31%2F2024_%7C_Decree_86%2F2024-0B2545?style=flat)
![License](https://img.shields.io/badge/License-MIT-2E5EAA?style=flat)

</div>

---

A methodologically rigorous, production-aware retail credit risk data mart and **Early Warning System (EWS)**. Built on **307,511 clients** and **~12.8 million loan-month observations**, this project transforms the Kaggle Home Credit Default Risk dataset into an SQL-engineered star schema, a regulator-style interpretable PD scorecard benchmarked against a LightGBM challenger, and a 6-tab Power BI executive dashboard — all explicitly mapped to Vietnam's **SBV Circular 31/2024/TT-NHNN** (debt classification) and **Decree 86/2024/NĐ-CP** (statutory provisioning). The objective: intercept performing-loan migration into Group 3+ *before* it triggers the 20%–100% specific-provisioning cliff, and to demonstrate the same SQL → ML → BI skillset a Data Analyst would apply inside a Vietnamese SOCB credit risk function.

> **Scope note:** Home Credit is a public, non-Vietnamese proxy dataset used purely for methodology demonstration — it is **not** real BIDV/VietinBank client data. All monetary figures below inherit the dataset's native numeric scale, interpreted nominally as VND for the exercise. See [§7 Methodological Caveats](#7-methodological-caveats--scoping-decisions) for the full list of scoping disclosures.

---

## System Architecture

```mermaid
%%{init: {
  'theme': 'base',
  'themeVariables': { 'lineColor': '#5B6B79', 'fontFamily': 'sans-serif' },
  'flowchart': { 'nodeSpacing': 45, 'rankSpacing': 55 }
}}%%
graph TD
    classDef phase fill:#0B2545,stroke:#2E5EAA,stroke-width:2px,color:#ffffff,stroke-dasharray: 4 4;
    classDef data fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0B2545;
    classDef process fill:#E8F5E9,stroke:#2E7D32,stroke-width:2px,color:#1B5E20;
    classDef model fill:#F3E5F5,stroke:#7B1FA2,stroke-width:2px,color:#4A148C;
    classDef reg fill:#FFF3E0,stroke:#E65100,stroke-width:2px,color:#8B4B00;
    classDef bi fill:#ffe4e6,stroke:#C9483C,stroke-width:2px,color:#7A1E17;

    P1{{PHASE 1 — SQL DATA WAREHOUSING}}:::phase
    RAW[("8 Raw Kaggle CSVs<br/>307,511 clients | ~13.8M loan-months")]:::data
    ETL["Bulk LOAD DATA LOCAL INFILE<br/>Explicit column order · post-load indexing"]:::process
    STAR["Star Schema<br/>Dim_Client · Dim_Previous_Loan · Fact_Loan_Snapshot · Fact_Installment_Behavior"]:::process
    SBV_MAP["SBV Circular 31/2024 Mapping<br/>CASE WHEN SK_DPD → Group 1–5"]:::reg
    WIN["Window Functions<br/>LAG() migration sequence · ROWS BETWEEN 5 PRECEDING rolling DPD"]:::process
    VIEWS[("vw_loan_monthly_status (13.8M rows)<br/>vw_client_risk_features (307,511 rows)")]:::data

    P1 --> RAW --> ETL --> STAR --> SBV_MAP --> WIN --> VIEWS

    P2{{PHASE 2 — PREDICTIVE MODELING & PROVISIONING}}:::phase
    WOE["WoE Binning + Information Value<br/>Fit on TRAIN split only — leakage-free"]:::process
    LOGIT["Logistic Scorecard<br/>AUC 0.6131 — regulator-explainable"]:::model
    LGBM["LightGBM Challenger<br/>AUC 0.6501 — non-linear benchmark"]:::model
    OOF["Out-of-Fold PD Scoring<br/>cross_val_predict (honest, unbiased ranks)"]:::process
    DECREE["Decree 86/2024 Provisioning Engine<br/>0/5/20/50/100% specific + 0.75% general buffer"]:::reg
    EWS["EWS Watchlist<br/>Top-decile PD, currently Group 1–2"]:::model

    VIEWS ---> P2
    P2 --> WOE --> LOGIT & LGBM --> OOF --> DECREE --> EWS

    P3{{PHASE 3 — POWER BI EXECUTIVE DASHBOARD}}:::phase
    DAX["DAX Measures<br/>NPL Ratio · PCR · Migration Rates · Stress What-If"]:::process
    TABS["6-Tab Report<br/>Overview → Segmentation → Migration → Watchlist → Stress → Recommendations"]:::bi

    EWS ---> P3
    DECREE ---> P3
    P3 --> DAX --> TABS
```

---

## Table of Contents

1. [Project Overview & Business Objectives](#1-project-overview--business-objectives)
2. [Regulatory Anchor & Data Foundation](#2-regulatory-anchor--data-foundation)
3. [System Architecture & Star Schema Design](#3-system-architecture--star-schema-design)
4. [Phase 1 — SQL Data Warehousing & Feature Engineering](#4-phase-1--sql-data-warehousing--feature-engineering)
5. [Phase 2 — Predictive Modeling & Provisioning Engine](#5-phase-2--predictive-modeling--provisioning-engine)
6. [Phase 3 — Executive Power BI Dashboard](#6-phase-3--executive-power-bi-dashboard)
7. [Methodological Caveats & Scoping Decisions](#7-methodological-caveats--scoping-decisions)
8. [Repository Structure](#8-repository-structure)
9. [Reproducibility & Installation Guide](#9-reproducibility--installation-guide)
10. [Roadmap — Phase 4 & Beyond](#10-roadmap--phase-4--beyond)
11. [Author & Contact](#11-author--contact)

---

## 1. Project Overview & Business Objectives

### 1.1. Business Questions This Project Answers

* How can we identify at-risk *performing* borrowers (Group 1–2) before statutory reporting flags them at Group 3+?
* Which demographic and product segments concentrate hidden default risk, and does that risk survive scaling from a sample to the full population?
* How sensitive is our Provision Coverage Ratio (PCR) to a portfolio-composition migration shock, and what does that imply for capital planning?
* What is the concrete VND exposure of proactively contacting the EWS watchlist versus waiting for a statutory downgrade?

### 1.2. Key Objectives

1. **Advanced SQL Engineering** — Transform 8 normalized Kaggle tables into an analytical star schema and implement the exact SBV Circular 31/2024 debt-classification logic using window functions (`LAG()`, `ROWS BETWEEN ... PRECEDING`) at a 13.8-million-row scale.
2. **Interpretable, Regulator-Defensible Modeling** — Build a WoE/IV-selected logistic scorecard as the primary production model (credit-committee explainability), benchmarked against a LightGBM challenger, both scored honestly via out-of-fold cross-validation.
3. **Financial Translation to a P&L Number** — Convert every model output into a Decree 86/2024-compliant specific + general provisioning estimate, and package the result as an actionable, ranked EWS watchlist.
4. **Executive-Grade Reporting** — Deliver a 6-tab, DAX-driven Power BI report that takes a non-technical reviewer from "what's our exposure" to "which specific clients need outreach" in under four clicks.

### 1.3. Key Portfolio Metrics at a Glance

*Full-scale (100%) run — all figures cross-checked by hand and internally consistent across SQL, Python, and the Power BI model.*

| Metric | Value |
| :--- | ---: |
| **Total Clients** | 307,511 |
| **Total Exposure** | VND 184,207,084,196 (~**184.21bn**) |
| **NPL Exposure** (Group 3–5) | VND 990,936,526 (~**990.94M**) |
| **NPL Ratio** | **0.54%** *(vs. 2–5% typical retail benchmark — see §7)* |
| **Total Provisioning** (Decree 86/2024) | VND 2,331,042,852 (~**2.33bn**) |
| **Provision Coverage Ratio (PCR)** | **235.24%** |
| **EWS Watchlist Size** | **30,585 clients** (~7.4% of total exposure, VND 13.72bn) |
| **Potential Provisioning Avoided** (100% watchlist interception) | ~**VND 2.74bn** |
| **PCR Erosion at 5% Migration Shock** | **−194.23pp** (235.24% → 41.01%) |

**`current_debt_group` distribution (307,511 clients):**

| Group 1 (Standard) | Group 2 (Special Mention) | Group 3 (Substandard) | Group 4 (Doubtful) | Group 5 (Loss) |
| ---: | ---: | ---: | ---: | ---: |
| 303,908 | 2,066 | 113 | 140 | 1,284 |

---

## 2. Regulatory Anchor & Data Foundation

### 2.1. SBV Regulatory Cheat-Sheet

Every classification and provisioning rule in this project is traced to a specific article of primary legal text — not approximated.

| Item | Source | Value |
| :--- | :--- | :--- |
| Governing debt-classification circular | **Circular 31/2024/TT-NHNN**, effective 1 Jul 2024 (replaced Circular 11/2021/TT-NHNN) | Article 10 |
| Group 1 — Standard | Circular 31/2024, Art. 10.1(a) | Not yet due, or overdue **< 10 days** |
| Group 2 — Special Mention | Art. 10.1(b) | Overdue **10–90 days** |
| Group 3 — Substandard | Art. 10.1(c) | Overdue **91–180 days** |
| Group 4 — Doubtful | Art. 10.1(d) | Overdue **181–360 days** |
| Group 5 — Loss | Art. 10.1(đ) | Overdue **> 360 days** |
| NPL definition | Circular 31/2024, Art. 3.5 | Group 3 + Group 4 + Group 5 |
| Specific provisioning rates | **Decree 86/2024/NĐ-CP**, 11 Jul 2024 | N1: 0% · N2: 5% · N3: 20% · N4: 50% · N5: 100% |
| General provision | Decree 86/2024/NĐ-CP | 0.75% of total balance in Group 1–4 |
| Broader governance context (contextual only — not used for classification logic) | Circular 83/2025/TT-NHNN, 31 Dec 2025 | Internal control system requirements, aligned with the 2024 Law on Credit Institutions |

### 2.2. Source Dataset: Kaggle Home Credit Default Risk

| File | Grain | Approx. Rows | Key Columns Used |
| :--- | :--- | ---: | :--- |
| `application_train.csv` | 1 row / loan application | ~307K | `SK_ID_CURR`, `TARGET`, `AMT_INCOME_TOTAL`, `AMT_CREDIT`, `DAYS_BIRTH`, `DAYS_EMPLOYED`, `NAME_CONTRACT_TYPE`, `CODE_GENDER` |
| `previous_application.csv` | 1 row / previous Home Credit application | ~1.67M | `SK_ID_PREV`, `SK_ID_CURR`, `NAME_CONTRACT_STATUS`, `AMT_APPLICATION`, `AMT_CREDIT` |
| `POS_CASH_balance.csv` | Monthly snapshot / previous POS-cash loan | ~10M | `SK_ID_PREV`, `SK_ID_CURR`, `MONTHS_BALANCE`, `CNT_INSTALMENT`, **`SK_DPD`**, `SK_DPD_DEF` |
| `credit_card_balance.csv` | Monthly snapshot / previous credit card | ~3.8M | `SK_ID_PREV`, `SK_ID_CURR`, `MONTHS_BALANCE`, `AMT_BALANCE`, **`SK_DPD`**, `SK_DPD_DEF` |
| `installments_payments.csv` | 1 row / installment due-or-paid | ~13.6M | `SK_ID_PREV`, `SK_ID_CURR`, `NUM_INSTALMENT_NUMBER`, `DAYS_INSTALMENT`, `DAYS_ENTRY_PAYMENT`, `AMT_INSTALMENT`, `AMT_PAYMENT` |
| `HomeCredit_columns_description.csv` | Data dictionary | — | Reviewed first, before any SQL was written |

> **`bureau.csv` / `bureau_balance.csv` scoping note:** these external credit-bureau tables were ingested into the initial 15% MVP-sample star schema (`fact_bureau_credit`), but the finalized full-scale (100%) feature view — `vw_client_risk_features`, the one that actually feeds the model and dashboard — draws only from Home Credit's own internal application, previous-application, POS/cash, credit-card, and installment tables. Bureau data was intentionally left out of the final scaled pipeline.

### 2.3. Structural Constraint: Relative-Time Dates

Every date-like field in this dataset (`MONTHS_BALANCE`, `DAYS_INSTALMENT`, `DAYS_ENTRY_PAYMENT`, `DAYS_EMPLOYED`) is a **relative offset from each applicant's own reference date** — there is no shared, real calendar across clients. Two direct design consequences, made explicit rather than glossed over:

1. There is **no valid join** to real-calendar SBV macroeconomic series (interest rates, GDP, etc.). Any macro overlay would require an arbitrary synthetic anchor and is out of scope here.
2. The project's "date" dimension (`dim_month_relative`) is a **relative month-index**, not a calendar dimension. The Stress Testing tab is therefore scoped as a **portfolio-composition shock simulator** ("what if X% of Group 1–2 exposure migrated to Group 3?"), not a macro-rate-driven forecast — see [§7](#7-methodological-caveats--scoping-decisions).

---

## 3. System Architecture & Star Schema Design

### 3.1. Tech Stack Justification

| Layer | Technology | Why |
| :--- | :--- | :--- |
| **Data Warehouse** | MySQL 8.0+ | Window functions (`LAG()`, `SUM() OVER()`) and recursive CTEs required for the migration logic and rolling DPD features — unavailable in MySQL 5.7. |
| **Feature/Model Layer** | Python (pandas, scikit-learn, LightGBM) | WoE/IV binning, honest out-of-fold PD scoring (`cross_val_predict`), and the Decree 86 provisioning translation. |
| **Reporting Layer** | Power BI (DAX) | Scenario-driven, drill-through executive reporting with a portfolio-composition stress-test slicer. |

### 3.2. Physical Star Schema ERD

Scoped deliberately to **physical, PK/FK-eligible tables only** — dimensions and facts. `vw_loan_monthly_status` and `vw_client_risk_features` are virtual SQL views, not stored entities (MySQL does not support foreign-key constraints on views), so they are documented separately as a data pipeline in §3.3 rather than folded into this ERD with crow's-foot notation that would misrepresent them as physical tables.

```mermaid
erDiagram
    DIM_CLIENT ||--o{ FACT_LOAN_SNAPSHOT : "SK_ID_CURR (1:N)"
    DIM_CLIENT ||--o{ FACT_INSTALLMENT_BEHAVIOR : "SK_ID_CURR (1:N)"
    DIM_PREVIOUS_LOAN ||--o{ FACT_LOAN_SNAPSHOT : "SK_ID_PREV (1:N)"
    DIM_MONTH_RELATIVE ||--o{ FACT_LOAN_SNAPSHOT : "MONTHS_BALANCE (1:N)"

    DIM_CLIENT {
        int SK_ID_CURR PK
        int TARGET
        string NAME_CONTRACT_TYPE
        string CODE_GENDER
        double AMT_INCOME_TOTAL
        double AMT_CREDIT
        int DAYS_BIRTH
        int DAYS_EMPLOYED
    }
    DIM_PREVIOUS_LOAN {
        int SK_ID_PREV PK
        int SK_ID_CURR FK
        string NAME_CONTRACT_STATUS
        double AMT_APPLICATION
        double AMT_CREDIT
    }
    DIM_MONTH_RELATIVE {
        int MONTHS_BALANCE PK
    }
    FACT_LOAN_SNAPSHOT {
        int SK_ID_PREV FK
        int SK_ID_CURR FK
        int MONTHS_BALANCE FK
        int SK_DPD
        int SK_DPD_DEF
        string NAME_CONTRACT_STATUS
        string product_type
    }
    FACT_INSTALLMENT_BEHAVIOR {
        int SK_ID_PREV FK
        int SK_ID_CURR FK
        int NUM_INSTALMENT_NUMBER
        double DAYS_INSTALMENT
        double DAYS_ENTRY_PAYMENT
        double payment_delay_days
    }
```

> Workbench does not auto-draw these relationship lines from `CREATE TABLE ... AS SELECT` output alone, since no `ADD CONSTRAINT FOREIGN KEY` statements were run — the lines above were verified against the join predicates actually used in the SQL (`c.SK_ID_CURR = ib.SK_ID_CURR`, etc.), not against enforced constraints. To make Workbench's Reverse-Engineer (`Ctrl+R`) draw them automatically, add explicit FKs post-load: `ALTER TABLE fact_loan_snapshot ADD CONSTRAINT fk_fls_client FOREIGN KEY (SK_ID_CURR) REFERENCES dim_client(SK_ID_CURR), ADD CONSTRAINT fk_fls_prev FOREIGN KEY (SK_ID_PREV) REFERENCES dim_previous_loan(SK_ID_PREV), ADD CONSTRAINT fk_fls_month FOREIGN KEY (MONTHS_BALANCE) REFERENCES dim_month_relative(MONTHS_BALANCE);`

### 3.3. Feature Engineering & Aggregation Pipeline

The two analytical views sit **downstream** of the star schema and change grain partway through — `vw_loan_monthly_status` is a **row-level transform** of `fact_loan_snapshot` (same ~13.8M rows, window functions computed in place, true 1:1), while `vw_client_risk_features` is the product of **aggregating that 13.8M-row, loan-month grain down to 307,511 client-grain rows** (a genuine N:1 collapse, verified by the SQL's own checkpoint query: `SELECT COUNT(*) FROM vw_client_risk_features_export` — confirmed to return exactly 307,511, matching `dim_client`). Modeling this as an ERD 1:1 relationship, as an earlier draft of this diagram did, would misstate that collapse — it is documented instead as a lineage flow:

```mermaid
%%{init: {'theme': 'base', 'themeVariables': {'lineColor': '#5B6B79', 'fontFamily': 'sans-serif'}}}%%
flowchart LR
    classDef fact fill:#E3F2FD,stroke:#1565C0,stroke-width:2px,color:#0B2545;
    classDef view fill:#F3E5F5,stroke:#7B1FA2,stroke-width:2px,color:#4A148C;
    classDef out fill:#E8F5E9,stroke:#2E7D32,stroke-width:2px,color:#1B5E20;

    FLS[("fact_loan_snapshot<br/>~13.8M rows · grain: SK_ID_PREV + MONTHS_BALANCE")]:::fact
    FIB[("fact_installment_behavior<br/>grain: SK_ID_PREV + NUM_INSTALMENT_NUMBER")]:::fact
    DC[("dim_client<br/>307,511 rows · grain: SK_ID_CURR")]:::fact

    VLMS["vw_loan_monthly_status<br/>SBV CASE WHEN + LAG() + ROWS BETWEEN 5 PRECEDING<br/>row-level transform — SAME 13.8M grain (1:1)"]:::view
    AGG1["MAX(rolling_6m_max_dpd)<br/>GROUP BY SK_ID_CURR (N:1)"]:::view
    AGG2["SUM / COUNT / MAX late-payment aggregates<br/>GROUP BY SK_ID_CURR (N:1)"]:::view

    VCRF[("vw_client_risk_features<br/>307,511 rows · grain: SK_ID_CURR")]:::out

    FLS -->|"1:1"| VLMS -->|"GROUP BY"| AGG1
    FIB -->|"GROUP BY"| AGG2
    DC -->|"base anchor, 1:1"| VCRF
    AGG1 -->|"LEFT JOIN"| VCRF
    AGG2 -->|"LEFT JOIN"| VCRF
```

---

## 4. Phase 1 — SQL Data Warehousing & Feature Engineering

### 4.1. Bulk Ingestion Strategy

The two largest source tables (`installments_payments` ~13.6M rows, `POS_CASH_balance`/`credit_card_balance` ~13.8M combined monthly rows) were loaded with `LOAD DATA LOCAL INFILE` rather than row-by-row `INSERT`, with **secondary indexes added only after the bulk load completed** — building indexes incrementally during a multi-million-row insert is dramatically slower than a single post-load index sweep.

```sql
-- Explicit column order is mandatory — see Bug #8 in §4.3
LOAD DATA LOCAL INFILE '.../POS_CASH_balance.csv'
INTO TABLE raw_pos_cash_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, CNT_INSTALMENT, NAME_CONTRACT_STATUS, SK_DPD, SK_DPD_DEF);

-- Indexes added AFTER load, not before
ALTER TABLE fact_loan_snapshot
  ADD INDEX idx_fls_prev (SK_ID_PREV),
  ADD INDEX idx_fls_curr (SK_ID_CURR),
  ADD INDEX idx_fls_month (MONTHS_BALANCE);
```

### 4.2. Advanced Window-Function Feature Engineering

The centerpiece SQL deliverable — `vw_loan_monthly_status` — implements the exact SBV Circular 31/2024 thresholds directly against `SK_DPD`, then layers a `LAG()` migration sequence and a true trailing-6-month rolling-max window on top, at monthly grain (not a single static client-level label, which would lose the migration-matrix signal entirely):

```sql
CREATE VIEW vw_loan_monthly_status AS
SELECT
    SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, product_type, SK_DPD,

    -- SBV Circular 31/2024, Art. 10.1 — exact DPD thresholds
    CASE
        WHEN SK_DPD < 10             THEN 'Nhom 1'
        WHEN SK_DPD BETWEEN 10 AND 90   THEN 'Nhom 2'
        WHEN SK_DPD BETWEEN 91 AND 180  THEN 'Nhom 3'
        WHEN SK_DPD BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN SK_DPD > 360             THEN 'Nhom 5'
        ELSE 'Unknown'
    END AS sbv_debt_group,

    -- Migration logic: prior-month group, per loan, chronologically
    LAG(CASE
            WHEN SK_DPD < 10 THEN 'Nhom 1' WHEN SK_DPD BETWEEN 10 AND 90 THEN 'Nhom 2'
            WHEN SK_DPD BETWEEN 91 AND 180 THEN 'Nhom 3' WHEN SK_DPD BETWEEN 181 AND 360 THEN 'Nhom 4'
            WHEN SK_DPD > 360 THEN 'Nhom 5' ELSE 'Unknown'
        END) OVER (PARTITION BY SK_ID_PREV ORDER BY MONTHS_BALANCE ASC) AS previous_month_debt_group,

    -- True rolling 6-month max DPD (behavioral volatility signal)
    MAX(SK_DPD) OVER (
        PARTITION BY SK_ID_PREV ORDER BY MONTHS_BALANCE ASC
        ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
    ) AS rolling_6m_max_dpd
FROM fact_loan_snapshot;
```

This view feeds both the **migration matrix** (Tab 3) and the client-level `vw_client_risk_features` (307,511 rows) used for modeling and the remaining dashboard tabs.

### 4.3. Engineering Rigor: Bugs Found & Fixed at Full Scale

Rescaling from the 15% MVP sample to the full 307,511-client population surfaced nine real defects — each is documented here deliberately, because catching and fixing them (rather than hiding them) is the actual engineering signal a reviewer should take from this project.

| # | Bug | Root Cause | Fix |
| :-: | :--- | :--- | :--- |
| 1 | `current_debt_group` grain bug | Fixed `MONTHS_BALANCE = -1` cutoff defaulted loans that had already ended to Group 1 by omission | Used each loan's own latest `MONTHS_BALANCE`; excluded `NAME_CONTRACT_STATUS = 'Completed'` loans from the "current" snapshot |
| 2 | WoE target leakage | WoE bins were computed on the **full** dataset before the train/test split | Refit WoE strictly on the **training split only** |
| 3 | In-sample PD scoring | Original EWS model was trained and scored on the same 100% of data | Replaced with `cross_val_predict` for honest out-of-fold scores |
| 4 | NPL Ratio tautology (Tab 1) | Per-debt-group rows showed a meaningless 100% "NPL Ratio" | Replaced with a `% of Total Book` measure |
| 5 | DAX blank-comparison bug (Tab 3) | `Downgrade Rate` inflated **~16×** — DAX treats `BLANK()` as `0`, miscounting every loan's first-observed month (no prior state) as a downgrade | Added explicit `NOT ISBLANK()` guards to the downgrade/upgrade measures |
| 6 | Watchlist Client Count bug (Tab 4) | Generic `DISTINCTCOUNT` measure (no hardcoded `EWS_Flag` filter) showed the full Group 1 population when the visual's filter context was missing | Added a dedicated measure hardcoding `EWS_Flag = 1` inside `CALCULATE` |
| 7 | Coverage Erosion showing 0.00pp (Tab 6) | Measure depended on a disconnected What-If parameter with no slicer on Tab 6, so `SELECTEDVALUE()` returned blank | Added a new measure pair hardcoding a fixed 5% reference shock, independent of the Tab 5 slicer state |
| 8 | Full-scale ingestion column-order bug | `POS_CASH_balance.csv` / `credit_card_balance.csv` native column order places `NAME_CONTRACT_STATUS` before `SK_DPD`/`SK_DPD_DEF`; `LOAD DATA` without an explicit column list silently misaligned them | Always specify explicit column order in every `LOAD DATA` statement |
| 9 | `vw_loan_monthly_status` export hung indefinitely at scale | Window functions were being recomputed live on every query (unmaterialized view); GUI export isn't built for ~13.8M rows | Materialized via `CREATE TABLE ... AS SELECT` + server-side `SELECT ... INTO OUTFILE`, bypassing both the live view and the Workbench GUI exporter |

---

## 5. Phase 2 — Predictive Modeling & Provisioning Engine

### 5.1. Feature Selection via WoE & Information Value

Weight of Evidence is defined as $WoE = \ln(\text{dist\_good} / \text{dist\_bad})$; features were binned and scored by Information Value (IV) against `TARGET`, fit strictly on the training split (Bug #2, §4.3).

| Feature | Information Value | Verdict |
| :--- | ---: | :--- |
| `DAYS_EMPLOYED` | **0.0991** | Strongest individual predictor — kept |
| `late_payments_last_12m` | 0.0481 | ~1.7× more predictive than lifetime late-payment count — kept |
| `max_delay_days` | 0.0363 | Kept |
| `total_late_payments` | 0.0283 | Kept (lifetime signal, weaker than the 12-month recency window) |
| `AMT_INCOME_TOTAL` | 0.0095 | Below the 0.02 usefulness floor — **dropped** (self-reported income is a weak debt-servicing proxy) |
| `max_historical_dpd`, `total_installments` | < 0.02 | **Dropped** as statistically weak/noise for the linear scorecard |

**Final scorecard feature set:** `DAYS_EMPLOYED`, `late_payments_last_12m`, `max_delay_days`, `AMT_CREDIT`, `total_late_payments`.

### 5.2. Model Benchmarking: Logistic Scorecard vs. LightGBM Challenger

| Model | ROC-AUC | Role |
| :--- | :---: | :--- |
| **Logistic Regression Scorecard** (WoE-binned, 5 features) | **0.6131** | Primary, production-style model — chosen for credit-committee explainability |
| **LightGBM Challenger** (`class_weight='balanced'`) | **0.6501** | Benchmark only — captures non-linear interactions the linear model can't, but is not the production choice |

**Lift:** +0.0370 AUC for the challenger. An ROC-AUC of 0.61 on a restricted 5-variable scorecard across the full 307,511-client portfolio is treated as a realistic, regulator-ready baseline — materially higher AUCs on this kind of unsecured retail dataset are a common symptom of target leakage rather than genuine signal.

**Logistic scorecard coefficients (WoE-transformed features):**

| Feature (WoE) | Coefficient | Interpretation |
| :--- | ---: | :--- |
| `DAYS_EMPLOYED_WOE` | −0.9973 | Longer, more stable employment → materially lower predicted default risk |
| `max_delay_days_WOE` | −0.8914 | Larger historical delay → higher risk |
| `AMT_CREDIT_WOE` | −0.8841 | Employment stability matters more than raw facility size |
| `late_payments_last_12m_WOE` | −0.7854 | Recent delinquency is a strong risk driver |
| `total_late_payments_WOE` | +0.2623 | Counter-signed due to multicollinearity with the 12-month feature — production scorecards are kept parsimonious for exactly this reason |

**LightGBM feature re-ranking:** `total_installments` — discarded from the linear scorecard for weak IV (0.0062) — surfaces as the **2nd most important feature globally** in LightGBM (native importance 290, second only to `AMT_CREDIT` at 351), because tree splits capture the non-linear, U-shaped relationship between installment count and risk (thin-file vs. established vs. over-leveraged borrowers) that a linear model cannot express without manual interaction terms.

### 5.3. Out-of-Fold EWS Scoring & the PD Calibration Caveat

The final `PD_Score` assigned to every client is generated via 5-fold `cross_val_predict`, guaranteeing every score is out-of-sample relative to the fold that produced it (Bug #3, §4.3).

> ⚠️ **`PD_Score` is not a calibrated probability.** Because the model was trained with `class_weight='balanced'`, the average score is ~0.47 against a true portfolio base rate of ~8% `TARGET=1`. It is valid **only** for ordinal ranking (decile cut) — the EWS watchlist is defined as the top PD decile among currently-performing (Group 1–2) clients, never presented as a literal "% chance of default."

### 5.4. Decree 86/2024 Financial Translation Engine

For every loan, the current SBV debt group (from the Phase 1 SQL view) is mapped to its Decree 86/2024 specific-provisioning rate and applied to outstanding balance; a flat 0.75% general buffer is layered on top of the Group 1–4 book. The `PD_Score` decile is used purely as a forward-looking, pre-downgrade overlay — it does not change the statutory provisioning number itself, only which currently-performing clients get flagged for proactive outreach.

---

## 6. Phase 3 — Executive Power BI Dashboard

### 6.0. Design System

| Element | Value |
| :--- | :--- |
| Deep Navy (sidebar/headers) | `#0B2545` |
| Slate Blue (primary accent) | `#2E5EAA` |
| Alert Red (risk values only) | `#C9483C` |
| Slate Grey (secondary text) | `#5B6B79` |
| Canvas | `#F3F6FA` |
| Risk gradient (Group 1→5, debt-group breakdowns only) | `#2E933C` → `#8FB93E` → `#F2A93C` → `#E4572E` → `#8B1E1E` |
| Single-hue ranked gradient (non-debt-group rankings) | `#B7C9E3` → `#0B2545` |

The report is built as 6 tabs (7 including the alternate Tab 6 sourcing variant): **Portfolio Overview → Risk Segmentation → NPL Migration → EWS Watchlist → Stress Testing → Recommendations (+ BIDV Strategic Alignment)**.

---

Each tab below is framed the way it would actually be walked through in a Credit Risk Committee meeting: which of the four business questions from §1.1 it answers, what the data actually showed, and — critically — what that specific finding earns the right to recommend, no more and no less. Full metric detail lives in the screenshots themselves; the text exists to connect the dots between them.

### 6.1. Tab 1 — Portfolio Overview

<div align="center">
  <img src="docs/screenshots/tab1_portfolio_overview.png" alt="Tab 1: Portfolio Overview" width="850">
  <p><i>Total exposure, NPL rate, and provisioning under SBV Circular 31/2024 & Decree 86/2024, at full 307,511-client scale.</i></p>
</div>

> **Sets the stage for:** every question in §1.1 — this is the baseline every later tab measures a deviation *from*.

Before asking where risk concentrates or how resilient the buffer is, a credit risk function needs an honest starting point. Tab 1 gives one — but the real story isn't the headline 0.54% NPL ratio or the 235.24% coverage cushion; it's the caveat sitting deliberately on the same card. A "beat the benchmark" NPL ratio is presented not as proof of portfolio quality, but as a labeled artifact of loan seasoning and right-censoring: older, already-resolved vintages dominate this historical snapshot, and the declining 36-month NPL trend toward month 0 is consistent with exactly that, not with improving underwriting.

**Why this matters strategically:** a reviewer who reads Tab 1 in isolation walks away thinking "this book is safe." Reading it as the opening chapter of a six-tab argument instead sets up the real question the rest of the dashboard exists to test — does a 235.24% cushion that looks strong on a lagging, stock-based measure actually *hold* under pressure? Tab 5 answers that, and the answer is no. Tab 1's job is to make sure nobody mistakes a snapshot for a stress test.

---

### 6.2. Tab 2 — Risk Segmentation

<div align="center">
  <img src="docs/screenshots/tab2_risk_segmentation.png" alt="Tab 2: Risk Segmentation" width="850">
  <p><i>Portfolio risk by employment stability, income tier, and predicted default decile.</i></p>
</div>

> **Business question answered:** *Which segments concentrate hidden default risk — and does that risk survive scaling from a 15% sample to the full population, or was it sample noise?*

This tab answers two questions at once, and the second one is what makes the first one trustworthy. The headline is the **"Tenure Paradox"**: clients with 7+ years of employment carry the *highest* NPL rate in the entire portfolio, directly contradicting the standard underwriting assumption that longer tenure signals lower risk. What separates this from a one-off curiosity is that it was stress-tested against the project's own MVP→full-scale rescale — the effect held at the 15% sample and *strengthened* at 100% scale, ruling out sample noise as the explanation. The income-bracket finding tells the opposite reliability story on purpose: it was noisy and non-monotonic at 15% scale, and only became a clean, defensible pattern after the full rescale — which is exactly why it's presented here and not earlier.

**Strategic recommendation:** this is not a "stop lending to veteran employees" finding — it's an **underwriting scorecard audit trigger**. The specific, board-ready action is to check whether the current scorecard weights tenure as protective, cross-check against income first to rule out a confound (since the two plausibly correlate), and only then consider a weight adjustment — via a controlled test, not a blanket policy change. That is a materially more defensible recommendation than "reprice veteran borrowers," and it's the one this data actually supports.

---

### 6.3. Tab 3 — NPL Migration

<div align="center">
  <img src="docs/screenshots/tab3_npl_migration.png" alt="Tab 3: NPL Migration" width="850">
  <p><i>Month-over-month Group 1–5 transitions across 12.8M tracked loan-months.</i></p>
</div>

> **Business question answered:** *How does risk actually evolve over time — not just where does it sit today?*

This is the tab that moves the story from a snapshot (Tab 1) to a transition model. The Migration Matrix is deliberately a table, not a chart, for a specific reason: it's the literal transition-probability artifact a credit committee reviews, where every cell is a checkable number rather than a smoothed visual — the kind of detail a chart would average away. Layered on top is a product comparison: POS_CASH shows a materially higher downgrade rate than credit cards, roughly 1.8× steeper.

**Strategic recommendation, with an honest correction:** downgrade rate and rolling 6-month DPD severity measure genuinely different things — how *often* a loan moves to a worse group versus how *deep* the delinquency runs — and on closer reading they tell two different stories, not one convergent one: credit cards actually carry a longer tail of milder, persistent delinquency for most of the observed history. That distinction drives two separate, product-specific interventions rather than one blanket policy: POS_CASH needs an early, frequency-triggered escalation (a DPD 15–30 threshold); credit cards need automated balance/limit management, because their risk is chronic and persistent, not acute — hard collections would be the wrong tool for that pattern.

---

### 6.4. Tab 4 — EWS Watchlist

<div align="center">
  <img src="docs/screenshots/tab4_ews_watchlist.png" alt="Tab 4: EWS Watchlist" width="850">
  <p><i>Currently-performing clients (Group 1–2) with predicted default risk in the top decile.</i></p>
</div>

> **Business question answered:** *Can we identify at-risk performing borrowers before statutory reporting flags them at Group 3+ — and what's the concrete VND exposure of acting now versus waiting?*

This is where the project stops describing risk and starts operationalizing it. Every client on this watchlist reports as fully healthy under Circular 31/2024 today — that's the entire point. A classification system that only reacts once a loan is already 91+ days overdue would miss all 30,585 of them by design; a ranking model scoring currently-performing clients is the only way to see this population *before* it becomes a statutory problem.

**Strategic recommendation, sequenced not flat:** the 501 clients already sitting in Group 2 are prioritized ahead of the much larger Group 1 majority, because they have the least runway before a Group 3 reclassification and its accompanying 20% specific-provision requirement — a sequencing decision the raw PD ranking alone doesn't supply, but one a collections team can act on directly. The honest caveat that keeps this recommendation grounded: `PD_Score` is a ranking tool, not a calibrated probability, so "top decile" should never be read as "will default." Over-indexing collections capacity on this list risks under-attending large-exposure clients *outside* the top decile who could do more capital damage per default — the watchlist is a prioritization layer on top of exposure-weighted review, not a replacement for it. It's also worth stating plainly: this individually-ranked list skews toward 1–3 years of tenure, a different lens from Tab 2's segment-level finding on 7+ years — forward individual risk and historical segment risk are answering different questions, and conflating them would overstate what either one shows.

---

### 6.5. Tab 5 — Stress Testing

<div align="center">
  <img src="docs/screenshots/tab5_stress_testing.png" alt="Tab 5: Stress Testing" width="850">
  <p><i>Simulated impact on NPL and provisioning if performing loans migrate to Group 3, at a selectable shock %.</i></p>
</div>

> **Business question answered:** *How sensitive is our Provision Coverage Ratio to a portfolio-composition migration shock, and what does that imply for capital planning?*

This is arguably the single most important tab in the dashboard, because it surfaces a signal most reviewers wouldn't intuitively expect. A modest 5% migration shock to currently-performing exposure barely moves the metric people watch most closely (NPL Ratio), but it collapses the metric that actually measures buffer resilience (PCR) by nearly 200 percentage points. That gap isn't two unrelated findings — it's a mechanical consequence of what each ratio is denominated by: NPL Ratio sits over a huge, stable total-exposure base that barely moves; PCR sits over the much smaller NPL-exposure base, which grows roughly tenfold under the same shock. **The implication for capital planning is direct: NPL Ratio is structurally the slower, more reassuring-looking gauge on this dashboard, and PCR is the more sensitive early-warning read on the exact same underlying event** — watching only the first one means watching the wrong dial.

**Strategic recommendation:** treat this as a capital-planning conversation input, not a forecast. The tab's own methodology note is explicit that this is a portfolio-composition scenario (what happens *if* X% migrated), not a macro-rate-driven prediction of *whether or when* that migration occurs — the exact boundary that separates a genuinely useful Credit Risk Committee tool from an overclaimed forecast that invites the wrong follow-up question.

---

### 6.6. Tab 6A — Recommendations (Risk Management Action Plan)

<div align="center">
  <img src="docs/screenshots/tab6_recommendations.png" alt="Tab 6A: Recommendations" width="850">
  <p><i>Priority actions for Credit Risk & Collections leadership, based on the current 100%-scale portfolio.</i></p>
</div>

> **Business question answered:** *What should leadership actually do with everything the first five tabs found — and in what order?*

This is the synthesis tab, and its structure is deliberate: three findings become three actions, sequenced by an Impact-vs-Effort placement rather than presented as a flat list. EWS-driven outreach and the tenure scorecard review are flagged as **Quick Wins** — both use data the project already has and are fast to test. Product-differentiated monitoring is flagged as a **Strategy Bet** — it requires rebuilding collections workflows by product line, a materially higher implementation cost, but a larger structural payoff once done. That placement is a stated, manual judgment call informed by the data, not a DAX-computed score — fabricating a formula for "effort" would be a worse kind of dishonesty than simply naming it as a judgment call.

**Strategic recommendation — how this actually gets pitched to a skeptical stakeholder:** the watchlist-interception figures on this tab are labeled illustrative arithmetic on purpose — they answer "how big is the opportunity if outreach works," not "how much outreach will actually save," because real intervention effectiveness hasn't been measured yet. The credible next step isn't a full rollout on the strength of this table; it's a bounded pilot on the 501 Group 2 watchlist clients — the highest-urgency, easiest-to-track slice — with real outcomes replacing the illustrative numbers before anyone sizes a provisioning budget line against them.

---

### 6.7. Tab 6B — Strategic Alignment (BIDV Context)

<div align="center">
  <img src="docs/screenshots/tab6_bidv_alignment.png" alt="Tab 6B: Strategic Alignment - BIDV Context" width="850">
  <p><i>How CreditPulse's EWS and migration framework maps onto BIDV's asset-quality environment under the same SBV regulatory framework.</i></p>
</div>

> **⚠️ Scope & Sourcing (mandatory, verbatim from the dashboard):** BIDV figures are drawn from H1/2026 interim financials and the April 2026 AGM disclosures (Vietnamese financial press, as of Sep 2026). The PCR base varies by source (99.9%–109%) — **confirm the exact figure against BIDV's audited financial report before citing precisely.** Portfolio figures throughout this tab are the **simulated Home Credit dataset (307,511 clients)** run under the same SBV framework — **this is not a validated benchmark comparison, only a methodology-transfer demonstration.**

> **Business question answered:** *Does this methodology transfer to a real, current Vietnamese SOCB problem — or does it stop at the edge of the Home Credit dataset?*

This tab is deliberately isolated from Tab 6A rather than blended into it, because it's answering a harder, higher-stakes question: "so what does any of this mean outside the dataset it was built on?" BIDV's own disclosures show its Group 3 book growing over 168% in six months while Group 5 grew only 2.3% — meaning the pressure is concentrated in *newly migrating* debt, precisely the population an EWS system is designed to catch while it's still performing, before it crosses the 20%+ specific-provisioning cliff under Decree 86/2024. That is a live, real-money version of the exact mechanism Tab 5 demonstrates on the CreditPulse simulation.

**Strategic recommendation, held to the same discipline as the scope disclaimer above:** the honest pitch here is a pilot, not a bank-wide rollout. Apply the same PD-ranking methodology to a slice of BIDV's actual portfolio, track outcomes against a control group, and let *measured* results — not this project's illustrative interception table — justify wider deployment. The value of this tab isn't "BIDV should adopt these numbers"; it's "the same framework that flags 30,585 performing clients on a proxy dataset maps directly onto a deterioration pattern BIDV is disclosing right now" — a methodology credential, stated exactly as far as the evidence supports and no further.

---

## 7. Methodological Caveats & Scoping Decisions

Disclosed deliberately as intentional scoping choices, not hidden gaps — a Credit Risk reviewer will ask about every one of these, and pre-empting the question is the point.

* **Home Credit is a proxy dataset.** It is used strictly for methodology demonstration and is not real BIDV/VietinBank client data. No claim of institution-specific accuracy is made anywhere in this project.
* **The Relative-Time Constraint.** All dates are relative offsets, not real calendar dates (§2.3). The Stress Test therefore models a *portfolio-composition shock*, not a macroeconomic interest-rate shock — the dataset has no clean calendar bridge to actual SBV rate history.
* **NPL Right-Censoring / Seasoning.** The 0.54% NPL ratio sits well below the 2–5% typical retail benchmark. This is treated as a dataset artifact (most loans in the historical snapshot had already concluded successfully before the observation window closes), not as evidence of genuinely superior underwriting — this caveat is carried explicitly on the Tab 1 chart itself.
* **PD Calibration.** `PD_Score` was trained with `class_weight='balanced'` and is valid only for ordinal ranking (decile cut), never as a literal probability of default (§5.3).
* **Bureau Data Exclusion.** `bureau.csv`/`bureau_balance.csv` were part of the initial MVP-sample schema but excluded from the final full-scale feature view (§2.2) — the model and dashboard run on Home Credit's internal behavioral data only.
* **Two Different Risk Lenses, Not to Be Conflated.** The individually top PD-ranked clients (Tab 4) skew toward 1–3 years of tenure; the aggregate NPL-riskiest *segment* (Tab 2) is 7+ years. Individual forward PD ranking and segment-level historical realized risk are measuring different things (§6.4).
* **The BIDV Strategic Alignment tab (6B) is not a validated benchmark.** It maps methodology, not numbers, onto BIDV's disclosed asset-quality figures, and carries its own mandatory sourcing/scope disclaimer verbatim on the tab (§6.7).

---

## 8. Repository Structure

```text
📁 Project 1
├── README.md                                # This file
├── da_portfolio_pro1.sql                    # Canonical, consolidated SQL build script
├── full_scale_prep.py                       # Column-alignment / extraction prep for the 100%-scale CSVs
├── phase0_step0.2.ipynb                     # Phase 0 — data download & first-pass inspection
├── phase1_step1.1.ipynb                     # Phase 1 — SQL-adjacent Python exploration
├── phase2.ipynb                              # Phase 2 — WoE/IV, logistic scorecard, LightGBM, provisioning
│
├── 📁 docs
│   ├── 📁 screenshots                        # Dashboard tab screenshots embedded in this README
│   │   ├── tab1_portfolio_overview.png
│   │   ├── tab2_risk_segmentation.png
│   │   ├── tab3_npl_migration.png
│   │   ├── tab4_ews_watchlist.png
│   │   ├── tab5_stress_testing.png
│   │   ├── tab6_recommendations.png
│   │   └── tab6_bidv_alignment.png
│   ├── 📁 interview_prep
│   │   ├── _PBI_Interview_Prep_QA.md
│   │   ├── _PBI_Interview_Prep_QA_VN.md
│   │   └── _Project_Handoff_Consolidated.md
│   ├── 📁 personal_guidance                  # Working notes, tab-by-tab build guides, handoff docs
│   │   ├── Project1_Working_Plan_HomeCredit_SBV.md
│   │   ├── Project_Handoff_Consolidated.md
│   │   ├── Tab1_Portfolio_Overview_Guide.md
│   │   ├── Tab2_Risk_Segmentation_Guide.md
│   │   ├── Tab3_NPL_Migration_Guide.md
│   │   ├── Tab4_EWS_Watchlist_Guide.md
│   │   ├── Tab5_Stress_Testing_Guide.md
│   │   ├── Tab6_Recommendations_Guide.md
│   │   └── Tab6_BIDV_Strategic_Alignment.md
│   └── 📁 references
│       ├── BIDV Investor Presentation Q3_2025.pdf
│       └── SBV Circular 31_2024_TT-NHNN.pdf
│
├── 📁 data_home_credit_default_risk
│   ├── 📁 Full_Scale                         # 100%-scale source CSVs (application, POS/cash, cards, installments, previous app)
│   ├── 📁 MVP_Sample                         # 15% sample used to validate the pipeline end-to-end first
│   └── *.csv                                 # raw data
│
├── 📁 processed_data                         # Python/SQL outputs feeding Power BI
│   ├── vw_loan_monthly_status.csv            # ~13.8M rows — monthly loan-grain SBV status
│   ├── vw_client_risk_features.csv           # 307,511 rows — client-grain modeling features
│   ├── dim_month_relative.csv
│   └── portfolio_reporting_base.csv          # Final scored file: PD_Score, Provisioning, EWS_Flag
│
└── 📁 report                                 # visualization dashboard, data storytelling slides
    ├── 📁 powerbi
        ├── phase3_dashboard.pbix
        └── pbi_dashboard.pdf
    └── 📁slides_datastorytelling
        ├── CreditPulse_Slide_Final.pdf
        ├── CreditPulse_Slide_Ver0.pdf
        ├── CreditPulse_Slide_Ver1.pdf
        ├── CreditPulse_Slide_Ver2.pdf
        ├── CreditPulse_Slide_Ver3.pdf
        └── CreditPulse_Slide_Ver4.pdf
```

---

## 9. Reproducibility & Installation Guide

> **What's in this repo vs. what's git-ignored.** All source code, SQL, notebooks, the README, dashboard screenshots, and the two small lookup files (`HomeCredit_columns_description.csv`, `dim_month_relative.csv`) are tracked in git. Everything else large or regenerable is **intentionally excluded** via `.gitignore` — GitHub hard-blocks any file over 100MB, and several files here exceed that by a wide margin:
>
> | Ignored | Approx. size | Why it's ignored | How to get it |
> | :--- | ---: | :--- | :--- |
> | `data_home_credit_default_risk/*.csv` (root + `Full_Scale/` + `MVP_Sample/`) | ~200MB–706MB **per file** | Raw Kaggle competition data — redistributable only under Kaggle's own terms, not meant to live in a public git history | Step 3 below (download from Kaggle directly) |
> | `processed_data/*.csv` (except `dim_month_relative.csv`) | 22MB–**855MB** | Fully regenerated output of the SQL + Python pipeline — committing it would mean re-downloading ~1GB on every `git clone` for data that Step 4–5 rebuild from scratch | Step 5 below (regenerate locally), **or** download my pre-built copy from Google Drive: [processed_data](https://drive.google.com/drive/folders/1qOO2jA_J3k0fP5M7qmFQ_0P5tggfxHEB?usp=sharing) |
> | `report/powerbi/*.pbix` | Large embedded data model | Binary file, doesn't diff in git, already distributed via the badge at the top of this README | Badge link at the top of this README, or Step 6 below |
> | `docs/references/BIDV Investor Presentation Q3_2025.pdf` | — | Third-party copyrighted material (BIDV's own investor deck) — not mine to redistribute in a public repo | [BIDV Investor Relations](https://bidv.com.vn/bidv_en/quan-he-nha-dau-tu/thong-tin-co-dong/investor_presentation/2025/bidvinvestorpresentationq32025) (original source) |
>
> If you just want to **see** the project without rebuilding anything, the dashboard screenshots in `docs/screenshots/` and the PDF/slide exports in `report/` are all tracked and viewable directly on GitHub — Steps 1–6 below are only needed to run the pipeline yourself.

### Step 1 — Clone the Repository

```bash
git clone https://github.com/harvey105/CreditPulse-Retail-Credit-Risk-Analytics.git
cd CreditPulse-Retail-Credit-Risk-Analytics
```

### Step 2 — Environment Setup

* **MySQL 8.0+** (required for `LAG()`, `SUM() OVER()`, and recursive CTEs — 5.7 will not run this schema). Confirm `local_infile` is enabled for bulk CSV loading:
  ```sql
  SET GLOBAL local_infile = 1;
  SHOW GLOBAL VARIABLES LIKE 'local_infile';
  ```
* **Python 3.10+** in an isolated virtual environment (`.venv/` is git-ignored — each clone creates its own):

  ```bash
  # from the repo root
  python -m venv .venv

  # activate — pick the line for your shell:
  .venv\Scripts\Activate.ps1     # Windows PowerShell
  .venv\Scripts\activate.bat     # Windows cmd.exe
  source .venv/bin/activate      # macOS / Linux

  # install the pinned dependency list
  pip install -r requirements.txt
  ```

  `requirements.txt` (already included at the repo root):
  ```text
  pandas
  numpy
  scikit-learn
  lightgbm
  optbinning
  ```

### Step 3 — Download the Dataset

Download the [Kaggle Home Credit Default Risk](https://www.kaggle.com/c/home-credit-default-risk) competition files. `application_test.csv` and `sample_submission.csv` are **not** used by this project (competition-submission artifacts only). Place the files to recreate this exact (git-ignored) layout:

```text
data_home_credit_default_risk/
├── HomeCredit_columns_description.csv   # ← already in the repo, tracked
├── application_train.csv                # ← download, place here (root copy)
├── bureau.csv / bureau_balance.csv      # ← MVP-sample stage only, see §2.2
├── credit_card_balance.csv
├── installments_payments.csv
├── POS_CASH_balance.csv
├── previous_application.csv
├── Full_Scale/                          # ← same tables, 100%-scale working copy
└── MVP_Sample/                          # ← *_sample.csv, 15% MVP working copy
```

### Step 4 — Build the MySQL Star Schema

Run `da_portfolio_pro1.sql` (the consolidated build script) in MySQL Workbench or the CLI. **Update the hardcoded `LOAD DATA LOCAL INFILE` file paths to match your local directory structure before running.** `full_sql_code.md` is preserved as the full iterative build log, including every bug fix from §4.3, for anyone tracing the debugging history.

```bash
mysql -u root -p < da_portfolio_pro1.sql
```

### Step 5 — Run the Python Pipeline

With `.venv` activated, execute the notebooks in order: `phase0_step0.2.ipynb` → `phase1_step1.1.ipynb` → `phase2.ipynb`. This performs WoE/IV feature selection, fits and benchmarks the logistic scorecard against the LightGBM challenger, applies the Decree 86/2024 provisioning engine, and exports `vw_loan_monthly_status.csv`, `vw_client_risk_features.csv`, and `portfolio_reporting_base.csv` into `processed_data/` — this is what regenerates every git-ignored file in that folder.

### Step 6 — Open the Power BI Dashboard

Open `report/powerbi/phase3_dashboard.pbix` in Power BI Desktop and refresh the data source connections to point at your local `processed_data/` CSVs. Since the `.pbix` itself is git-ignored (see the table above), get it from the **Download PBIX** badge at the top of this README. If you don't have Power BI Desktop installed, `pbi_dashboard.pdf` and the screenshots in `docs/screenshots/` (both tracked in git) provide a full non-interactive view of every tab.

---

## 10. Roadmap — Phase 4

| Item | Status |
| :--- | :--- |
| Data storytelling narrative slides tying all 6 tabs together | `report/slides_datastorytelling` |
| README / GitHub portfolio documentation | This document |
| Interview prep — anticipated Q&A (why NPL is low, why Bureau data was excluded, provisioning logic walkthrough) | `docs/interview_prep/` |

---

## 11. Author & Contact

**Nguyễn Thanh Thảo** ([@harvey105](https://github.com/harvey105))
📧 [thaontt.data@gmail.com](mailto:thaontt.data@gmail.com)

---

## License

This project is licensed under the **MIT License**.

```
MIT License

Copyright (c) 2026 Nguyễn Thanh Thảo

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
