# Project Handoff — CreditPulse Credit Risk EWS & NPL Portfolio Analytics

Consolidated context for continuing work in a new chat session. Covers Phases 0-3 (complete,
verified) and sets up Phase 3 Tab 6 (in progress) and Phase 4 (not started).

---

## 1. Project Identity

- **Portfolio project name:** CreditPulse (deliberately not "BIDV Analytics" — avoids trademark
  issues, reads as an internal risk-tech product)
- **Dataset:** Kaggle Home Credit Default Risk (application_train, bureau, bureau_balance,
  previous_application, POS_CASH_balance, credit_card_balance, installments_payments)
- **Target roles:** Data Analyst Intern/Fresher, Big 4 Vietnamese SOCBs — **BIDV primary,
  VietinBank secondary**
- **Regulatory anchor:** SBV Circular 31/2024/TT-NHNN (debt classification, Nhóm 1-5) and
  Decree 86/2024/NĐ-CP (provisioning rates: 0%/5%/20%/50%/100% specific + 0.75% general
  buffer on Nhóm 1-4). **Verified still current and unamended as of Aug 2026** — searched
  specifically to confirm no supersession before building Tab 6.
- **Scale:** Full 100% dataset now loaded — **307,511 clients** (rescaled from an initial 15%
  MVP sample; the rescale surfaced and fixed real bugs, see Section 3)

---

## 2. Architecture Summary

**Stack:** MySQL (star schema + views) → Python (pandas/LightGBM for feature engineering,
WoE, PD scoring, provisioning) → Power BI (6-tab dashboard, DAX measures)

**Key tables/views (MySQL):**
- `dim_client`, `dim_previous_loan`, `dim_month_relative` (dimensions)
- `fact_loan_snapshot` (POS_CASH + credit_card unioned, monthly grain), `fact_installment_behavior`
- `vw_loan_monthly_status` — monthly grain, includes `sbv_debt_group`, `previous_month_debt_group`
  (via `LAG()`), `rolling_6m_max_dpd` (via `ROWS BETWEEN 5 PRECEDING`) — **~13.8M rows at full
  scale**
- `vw_client_risk_features` — client grain, includes `current_debt_group`, `worst_historical_debt_group`,
  behavioral aggregates — **307,511 rows at full scale**

**Key Python outputs (in `processed_data` folder, feeding Power BI):**
- `vw_loan_monthly_status.csv`, `vw_client_risk_features.csv` (exported from MySQL)
- `portfolio_reporting_base.csv` — final scored file: `PD_Score` (LightGBM, `class_weight='balanced'`,
  **out-of-fold via `cross_val_predict`**), `Specific_Provision`, `General_Provision`,
  `Total_Provision`, `EWS_Flag` (top 10% PD among currently-performing Nhóm 1-2 clients)

---

## 3. Critical Bugs Found & Fixed (for context — do not reintroduce)

1. **`current_debt_group` grain bug:** originally used a fixed `MONTHS_BALANCE = -1` cutoff,
   which defaulted most loans (those that ended earlier) to Nhóm 1 by omission. **Fixed** by
   using each loan's own latest `MONTHS_BALANCE`, and excluding `NAME_CONTRACT_STATUS = 'Completed'`
   (paid-off) loans from the "current" snapshot so genuinely closed-clean loans don't count as NPL.
2. **WoE target leakage:** original scorecard computed WoE bins on the full dataset before
   train/test split. Fixed to fit WoE only on training data.
3. **In-sample PD scoring:** original EWS used a model trained and scored on the same 100% of
   data. Fixed via `cross_val_predict` for honest out-of-fold scores.
4. **NPL Ratio tautology (Tab 1):** per-debt-group rows showed a meaningless 100% "NPL Ratio."
   Replaced with a `% of Total Book` measure instead.
5. **DAX blank-comparison bug (Tab 3):** `Downgrade Rate` was inflated ~16x because DAX treats
   `BLANK()` as `0` in comparisons, miscounting every loan's first-observed month (no prior
   state) as a "downgrade." Fixed with explicit `NOT ISBLANK()` guards in `19_Downgrade Transitions`/
   `20_Upgrade Transitions`.
6. **Watchlist Client Count bug (Tab 4):** `18_Client Count` (generic `DISTINCTCOUNT`, no
   built-in `EWS_Flag` filter) showed the full Nhóm 1 population instead of just the watchlist
   subset when the visual's filter was missing. Fixed with a dedicated `31_Watchlist Client Count`
   measure with `EWS_Flag = 1` hardcoded inside `CALCULATE`.
7. **Coverage Erosion showing 0.00pp on Tab 6:** `38_Coverage Erosion` depends on the disconnected
   `Migration Shock %` What-If parameter; Tab 6 has no slicer to pin it, so `SELECTEDVALUE()`
   returns blank. Fixed with a new `41_Stressed Coverage (5% Reference)` / `42_Coverage Erosion
   (5% Reference)` pair that hardcodes a fixed 5% reference shock, independent of Tab 5's slicer state.
8. **Full-scale ingestion column-order bug:** `POS_CASH_balance.csv`/`credit_card_balance.csv`
   native column order has `NAME_CONTRACT_STATUS` before `SK_DPD`/`SK_DPD_DEF` — `LOAD DATA`
   without explicit column lists silently misaligns these. Always specify explicit column order
   in `LOAD DATA` statements.
9. **`vw_loan_monthly_status` MySQL export hung indefinitely at full scale** — root cause was
   window functions being recomputed live on every query (view, not materialized), and the
   Workbench GUI CSV export isn't built for ~13.8M rows. Resolved via `CREATE TABLE ... AS SELECT`
   materialization + `SELECT ... INTO OUTFILE` (server-side, fast) instead of GUI export or `pymysql`.

---

## 4. Verified Full-Scale Numbers (all cross-checked by hand, confirmed internally consistent)

- **Total Clients:** 307,511
- **Total Exposure:** VND 184,207,084,196
- **NPL Exposure (Nhóm 3-5):** VND 990,936,526
- **NPL Ratio:** 0.54% (well under the 2-5% retail benchmark — explainable via loan seasoning/
  right-censoring, see Tab 1 chart caveat)
- **Total Provisioning:** VND 2,331,042,852
- **Provision Coverage Ratio (PCR):** 235.24%
- **`current_debt_group` distribution:** Nhóm 1: 303,908 | Nhóm 2: 2,066 | Nhóm 3: 113 |
  Nhóm 4: 140 | Nhóm 5: 1,284

**Key findings that held up (or improved) after the 15%→100% rescale — safe to build Tab 6
narrative on these:**
- **Employment tenure "7+ years" is the highest-NPL segment** (0.68% at full scale, vs. 0.51%
  at 15% sample) — confirmed stable across the rescale, not sample noise. Counter-intuitive
  (conventional wisdom says longer tenure = safer).
- **Income Bracket NPL pattern became cleanly monotonic** at full scale (Q1 <112.5K: 0.63% →
  Q4 >202.5K: 0.44%) — was noisy/non-monotonic at 15% sample. Now a defensible finding.
- **POS_CASH riskier than Credit Card** on two independent signals: downgrade rate (0.53% vs
  0.29%) and rolling 6-month severity — convergent evidence, good story for Tab 6.
- **EWS Watchlist:** 30,585 clients (~7.4% of total exposure, VND 13.72bn), potential
  incremental provisioning of ~VND 2.74bn if 100% migrated to Nhóm 3.
- **Stress test:** even a modest 5% migration shock collapses PCR from 235% to ~41% (a ~194pp
  erosion) — the single strongest "so what" number for Tab 6.
- **Caveat to preserve:** Tab 4's top individual PD-ranked clients skew toward "1-3 years"
  tenure, while Tab 2's aggregate NPL ratio flags "7+ years" as riskiest — these are different
  lenses (individual forward PD vs. segment historical realized risk), don't conflate them in
  Tab 6 copy.
- **PD_Score is not a calibrated probability** (model uses `class_weight='balanced'`, so average
  score ~0.47 vs. true base rate ~8%) — valid for ranking/deciles only, never state it as a
  literal "% chance of default."

---

## 5. Design System (locked, do not re-litigate unless asked)

- **Colors:** Deep Navy `#0B2545` (sidebar/headers) | Slate Blue `#2E5EAA` (primary accent) |
  Alert Red `#C9483C` (risk values only) | Slate Grey `#5B6B79` (secondary text) | Canvas
  `#F3F6FA` | Card White `#FFFFFF`
- **Risk gradient (Nhóm 1→5, use ONLY for debt-group breakdowns):** `#2E933C` `#8FB93E`
  `#F2A93C` `#E4572E` `#8B1E1E`
- **Single-hue ranked gradient (for non-debt-group rankings):** light `#B7C9E3` → dark `#0B2545`
- **6 tabs:** 1. Portfolio Overview | 2. Risk Segmentation | 3. NPL Migration | 4. EWS Watchlist |
  5. Stress Testing | 6. Recommendations
- Full spec: see `Phase3_Dashboard_Design_Guide.md`

---

## 6. Tab-by-Tab Status

| Tab | Status | Guide file |
|---|---|---|
| 1. Portfolio Overview | ✅ Built, fully verified at full scale | `Tab1_Portfolio_Overview_Guide.md` |
| 2. Risk Segmentation | ✅ Built, fully verified, findings strengthened by rescale | `Tab2_Risk_Segmentation_Guide.md` |
| 3. NPL Migration | ✅ Built, fully verified, blank-comparison bug fixed and confirmed at scale | `Tab3_NPL_Migration_Guide.md` |
| 4. EWS Watchlist | ✅ Built, fully verified, Client Count bug fixed and confirmed at scale | `Tab4_EWS_Watchlist_Guide.md` |
| 5. Stress Testing | ✅ Built, fully verified, "pp" formatting fix applied | `Tab5_Stress_Testing_Guide.md` |
| 6. Recommendations (general) | 🔶 In progress — content locked, visual polish ongoing | `Tab6_Recommendations_Guide.md` |
| 6. Recommendations (BIDV Context) | 🔶 In progress — alternate version, real sourced BIDV data | `Tab6_BIDV_Context_Guide.md` |

**Tab 6 general version — outstanding items:**
- Card 3 "Coverage Erosion" fix (new `41_`/`42_` measures) not yet applied in the actual `.pbix`
- Impact vs. Effort scatter needs: bubble size variance, data labels, corner-style axis
  (Olist-style, replacing native axis with drawn shapes), quadrant name labels layered on top,
  legend removed
- Priority Actions section needs rebuilding as Olist-style number-badge + pill + short-bullet
  cards (latest condensed copy provided in-chat, not yet in a file — see Section 8 below)

**Tab 6 BIDV Context version — outstanding items:**
- Same Impact vs. Effort / visual polish needs likely don't apply here (this version uses tables,
  not a scatter) — but verify once built
- Real BIDV figures sourced from BIDV's Q3 2025 Investor Presentation (Nov 2025, bidv.com.vn):
  NPL ratio 1.87%, NPL coverage 95.0%, 2025 NPL target ≤1.6%, retail loan share 47.5% of book.
  **These are dated figures — if resuming much later, re-verify currency before reusing.**
- Explicit scope disclaimer is mandatory on this tab (not a validated benchmark comparison,
  different institution/loan-mix/data-source) — do not let this get diluted in future edits

---

## 7. Phase 4 — Not Started

Three components discussed but not yet begun:
1. **Data storytelling** — narrative write-up tying all 6 tabs together (likely reuses/extends
   Tab 6's findings)
2. **README file** — project documentation for the GitHub/portfolio repo, should document known
   limitations (PD calibration caveat, seasoning/right-censoring effect, scope of BIDV comparison)
   as intentional scoping decisions, not hidden gaps
3. **Interview prep** — anticipating and preparing answers for likely interviewer questions
   (e.g., "why is your NPL so low," "why didn't you use Bureau data," "walk me through your
   provisioning logic")

---

## 8. Latest In-Chat Content Not Yet Saved to a File

The most recent condensed Priority Actions copy (shorter than the version in
`Tab6_Recommendations_Guide.md`, but same meaning) was provided directly in chat, not yet
saved to a file. Paste this into the new chat if continuing Tab 6 visual work:

> **01 — EWS-Driven Outreach** (Quick Win) — Primary Impact: Nhóm 2 Watchlist
> - Contact 30,585-client watchlist pre-migration
> - Prioritize Decile 10, Nhóm 2 first
> - Expected Impact: ~2.74bn (VND provisioning avoided)
>
> **02 — Tenure Scorecard Review** (Quick Win) — Primary Impact: Underwriting Policy
> - 7+yrs tenure = 1.7× NPL vs 1-3yrs
> - Check income-bracket confound first
> - Expected Impact: Scorecard reweight
>
> **03 — Product Risk Differentiation** (Strategy Bet) — Primary Impact: POS_CASH Book
> - POS_CASH downgrade rate 1.8× credit card
> - Differentiate monitoring/pricing by product
> - Expected Impact: Lower blended downgrade rate


