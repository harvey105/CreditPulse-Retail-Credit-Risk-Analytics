# Project Handoff — CreditPulse Credit Risk EWS & NPL Portfolio Analytics

Consolidated context for continuing in a new chat session. This version is self-contained —
it does not depend on any separately-attached guide files, since the actual built dashboard
now differs from those early drafts in real ways. Bring 5 tab screenshots (current state)
alongside this document instead.

---

## 1. Project Identity & Scope Boundary

- **Portfolio project name:** CreditPulse | **Dataset:** Kaggle Home Credit Default Risk
- **Target roles:** Data Analyst Intern/Fresher, Big 4 Vietnamese SOCBs — BIDV primary,
  VietinBank secondary
- **This is Project 1 of a planned multi-project portfolio site** (a second project + prior
  school projects will join it later — see Section 8, this affects how Phase 4 output should
  be formatted)
- **Regulatory anchor:** SBV Circular 31/2024/TT-NHNN (debt classification, Nhóm 1-5) and
  Decree 86/2024/NĐ-CP (provisioning: 0%/5%/20%/50%/100% specific + 0.75% general buffer on
  Nhóm 1-4). Confirmed still current/unamended as of Aug 2026 via direct search.
- **Explicit scope boundary — do not let Phase 4 overclaim this:** the original working plan
  named "SBV Loan Dataset & SBV Macro Data" as a data source, but the actual build uses **only
  Home Credit + the regulatory mapping** — no real macroeconomic time series (rates, GDP, etc.)
  was integrated. The Stress Testing tab is explicitly a *portfolio-composition* shock, not a
  macro-driven forecast (this is stated in-dashboard, on Tab 5 itself — keep that framing
  in any Phase 4 copy). Also: this project's scope is NPL/Provisioning/EWS only — it does
  **not** cover NIM, CASA, or LDR (those belong to a separate Treasury-focused project in the
  original 3-project brief). Don't let Phase 4 narrative imply broader KPI coverage than what
  was actually built.
- **Scale:** Full 100% dataset, 307,511 clients (rescaled from an initial 15% MVP sample — the
  rescale itself surfaced and fixed real bugs, see Section 4)

---

## 2. The Business Questions This Project Set Out to Answer

Reconstructed from the original working plan brief and the actual analytical arc that followed.
Six questions, mapped one-to-one to the six dashboard tabs. This is the framework Phase 4's
storytelling should be built around — not a generic "here's what I built" walkthrough.

| # | Business Question | Answering Tab | Answered? |
|---|---|---|---|
| 1 | What is the current health of the credit portfolio under SBV's regulatory classification? | 1. Portfolio Overview | **Yes, cleanly.** NPL 0.54%, PCR 235.24%, fully verified and internally consistent |
| 2 | Where does default risk concentrate — which client segments carry disproportionate risk? | 2. Risk Segmentation | **Yes, with a caveat.** Tenure and income findings are solid and held up under the 15%→100% rescale. Caveat: individual PD-ranking (Tab 4) and aggregate segment NPL (Tab 2) point to different populations — don't conflate "riskiest segment on average" with "highest individual risk scores" |
| 3 | How does loan quality evolve over time — what does credit deterioration actually look like? | 3. NPL Migration | **Yes, mostly.** Migration matrix and downgrade/upgrade rates are solid. **New open item:** the product-type risk story (POS_CASH vs. credit card) currently has two metrics pointing in different directions — needs reconciling before Phase 4 states it as a clean finding (see Section 5) |
| 4 | Can we proactively flag at-risk clients before they become NPL, and is doing so worthwhile? | 4. EWS Watchlist | **Directionally yes, not proven.** We can identify *who* (30,585 clients, top-decile PD, currently performing) and *how much is at stake* (7.45% of exposure, ~2.74bn potential provisioning). We do **not** have real intervention-effectiveness data — the illustrative interception table says this explicitly. State this as an honest scoping limit, not a gap to hide |
| 5 | How resilient is the provisioning position under adverse scenarios? | 5. Stress Testing | **Yes, decisively.** The single strongest finding in the whole project: PCR collapses ~194pp from a mere 5% migration shock. This should likely be the lead insight in Phase 4's narrative, not a supporting one |
| 6 | Given all of the above, what should Credit Risk & Collections leadership actually do? | 6. Recommendations | **Yes, produced — pending the Section 5 fix and a planned deeper BIDV-specific rebuild** |

**Bottom line for Phase 4:** 5 of 6 questions are cleanly and defensibly answered. Question 4's
answer is honest-but-incomplete (a real limitation, not a flaw), and Question 3's product-type
finding needs a wording fix before it's presented as settled. This is a genuinely strong
result — the goal for Phase 4 is to present it with this same level of honesty, not to smooth
over the two open items.

---

## 3. Architecture Summary

**Stack:** MySQL (star schema + views) → Python (pandas/LightGBM: feature engineering, WoE,
out-of-fold PD scoring, provisioning) → Power BI (6-tab dashboard, DAX measures)

**Key tables/views:**
- `dim_client`, `dim_previous_loan`, `dim_month_relative` (dimensions)
- `fact_loan_snapshot` (POS_CASH + credit_card unioned, monthly grain), `fact_installment_behavior`
- `vw_loan_monthly_status` — monthly grain (~13.8M rows), includes `sbv_debt_group`,
  `previous_month_debt_group` (via `LAG()`), `rolling_6m_max_dpd` (via `ROWS BETWEEN 5 PRECEDING`)
- `vw_client_risk_features` — client grain (307,511 rows), includes `current_debt_group`,
  `worst_historical_debt_group`, behavioral aggregates

**Key Python outputs (`processed_data` folder):**
- `vw_loan_monthly_status.csv`, `vw_client_risk_features.csv` (exported from MySQL, server-side
  `INTO OUTFILE` after a hung GUI-export attempt at full scale)
- `portfolio_reporting_base.csv` — final scored file: `PD_Score` (LightGBM, `class_weight='balanced'`,
  out-of-fold via `cross_val_predict`), `Specific_Provision`, `General_Provision`,
  `Total_Provision`, `EWS_Flag`

---

## 4. Critical Bugs Found & Fixed — Context Only, Do Not Reintroduce

1. **`current_debt_group` grain bug:** fixed a fixed `-1` month cutoff that defaulted most
   closed loans to Nhóm 1 by omission. Now uses each loan's own latest month, excluding
   `NAME_CONTRACT_STATUS = 'Completed'` loans.
2. **WoE target leakage:** fixed — WoE bins now fit on training data only.
3. **In-sample PD scoring:** fixed via `cross_val_predict` for honest out-of-fold scores.
4. **NPL Ratio tautology (Tab 1):** per-group rows showed a meaningless 100%. Replaced with
   `% of Total Book`.
5. **DAX blank-comparison bug (Tab 3):** `Downgrade Rate` was inflated ~16x because DAX treats
   `BLANK()` as `0` in comparisons. Fixed with explicit `NOT ISBLANK()` guards.
6. **Watchlist Client Count bug (Tab 4):** showed full Nhóm 1 population instead of the
   watchlist subset. Fixed with a dedicated measure hardcoding `EWS_Flag = 1`.
7. **Coverage Erosion showing 0.00pp (Tab 6):** caused by a disconnected What-If parameter with
   no slicer on Tab 6 to pin it. Fixed with a hardcoded 5%-reference version of the measure,
   independent of Tab 5's slicer state. **Confirmed fixed and correctly displaying 194.23pp
   in the latest screenshots.**
8. **Full-scale ingestion column-order bug:** `POS_CASH_balance.csv`/`credit_card_balance.csv`
   native column order needed explicit column lists in `LOAD DATA` to avoid silent misalignment.
9. **`vw_loan_monthly_status` MySQL export hung at full scale:** window functions were being
   recomputed live on every query; GUI CSV export isn't built for ~13.8M rows. Resolved via
   `CREATE TABLE ... AS SELECT` materialization + `SELECT ... INTO OUTFILE`.

---

## 5. Verified Numbers & Open Items (Full Scale, 307,511 clients)

**Core portfolio:**
- Total Exposure: VND 184,207,084,196 | NPL Exposure: VND 990,936,526 | **NPL Ratio: 0.54%**
- Total Provisioning: VND 2,331,042,852 | **PCR: 235.24%**
- `current_debt_group`: Nhóm 1: 303,908 | Nhóm 2: 2,066 | Nhóm 3: 113 | Nhóm 4: 140 | Nhóm 5: 1,284

**Findings confirmed stable/strengthened across the 15%→100% rescale:**
- Employment tenure "7+ years" = highest-NPL segment (0.68%), ~1.64-1.7× the safest segment
  (1-3 years, 0.41%) — counter-intuitive, held up under rescale, not sample noise
- Income Bracket NPL is now cleanly monotonic (Q1 <112.5K: 0.63% → Q4 >202.5K: 0.44%) — was
  noisy/non-monotonic at 15% sample
- Stress test: 5% migration shock → NPL Ratio 5.51% (+4.97pp), PCR 41.01% (**-194.23pp**),
  Provisioning 4.16bn (+1.83bn) — this is the project's strongest single finding

**EWS Watchlist:** 30,585 clients (30,084 Nhóm 1 + 501 Nhóm 2), VND 13.72bn exposure (7.45%
of total book), up to VND 2.74bn potential incremental provisioning if 100% migrate to Nhóm 3.
Illustrative interception-rate table: 25% → 686M avoided, 50% → 1.37bn, 75% → 2.06bn, 100% → 2.74bn
— **explicitly labeled illustrative arithmetic, not a predicted success rate.**

**Open items Phase 4 must handle carefully, not paper over:**
1. **Product-type risk signal divergence (Tab 3):** Downgrade rate says POS_CASH is riskier
   (0.53% vs. credit card's 0.29%). The rolling 6-month severity trend shows credit cards with
   *higher* raw average DPD for most of the observed history, converging with POS_CASH only
   near the most recent month. Tab 6's current copy ("two independent signals agree") is not
   accurate as worded — fix before finalizing any Phase 4 narrative built on this claim.
2. **Individual PD ranking vs. segment aggregate NPL (Tab 2 vs. Tab 4):** Tab 4's top
   individual PD-ranked clients skew toward "1-3 years" tenure; Tab 2's aggregate NPL ratio
   flags "7+ years" as riskiest. Different lenses (forward individual prediction vs. historical
   segment realization) — don't conflate them in copy.
3. **PD_Score is not a calibrated probability** (model uses `class_weight='balanced'`; average
   score ~0.47 vs. true base rate ~8%). Valid for ranking/deciles only — never state as a
   literal "% chance of default" anywhere in Phase 4 materials.
4. **EWS effectiveness is unproven** (Section 2, Question 4) — present as a stated next step
   ("track actual outreach outcomes to replace this illustrative table with a measured one"),
   not as a completed ROI case.

---

## 6. Design System (reference only, no separate file needed)

- **Colors:** Deep Navy `#0B2545` (sidebar/headers) | Slate Blue `#2E5EAA` (primary accent) |
  Alert Red `#C9483C` (risk values only) | Slate Grey `#5B6B79` (secondary text) | Canvas
  `#F3F6FA` | Card White `#FFFFFF`
- **Risk gradient (Nhóm 1→5, debt-group breakdowns only):** `#2E933C` `#8FB93E` `#F2A93C`
  `#E4572E` `#8B1E1E`
- **Sidebar name:** CreditPulse

---

## 7. Tab-by-Tab Data Storytelling Flow (self-contained — read this instead of old guide files)

### Tab 1 — Portfolio Overview
**Answers Question 1.** Header KPI row (Total Exposure, NPL Exposure, NPL Ratio vs. 2-5%
benchmark, Total Provisioning, PCR) establishes the baseline health picture in one glance.
Donut (exposure by Nhóm group) and matrix (financial summary per group, with `% of Total Book`
instead of a tautological ratio) show composition. Line chart (Historical Monthly NPL Rate
Trend) shows a declining trend toward month 0 — **explicitly caveated in-chart as loan
seasoning/right-censoring, not genuinely improving risk**, since `MONTHS_BALANCE = 0` is
anchored per-client, not a shared calendar date. Bar chart (Active Loan Volume by Product Type)
gives simple composition context. *Why these values:* this tab exists to answer "is the
portfolio healthy right now," so every visual is point-in-time and exposure-weighted.

### Tab 2 — Risk Segmentation
**Answers Question 2.** Cards lead with the *comparison*, not the raw number (`36_Tenure Risk
Multiplier`, top-decile PD multiplier, lowest-income-tier exposure share) — each answers "is
this good or bad" without the reader doing arithmetic. Bar chart (NPL by Employment Tenure) and
heatmap (Income × Tenure) triangulate the same finding two ways — cross-verified numbers
matched exactly across visuals when checked. Column chart (Client Distribution by PD Decile)
shows the model produces roughly equal-sized deciles, confirming the scoring approach is sound.
*Why these values:* segmentation only matters if the finding is stable, so this tab is built
around comparisons/multipliers rather than isolated percentages, making stability across the
rescale easy to verify (and it was).

### Tab 3 — NPL Migration
**Answers Question 3.** Cards (Transitions Tracked, Downgrade/Upgrade Rate, Highest Risk
Product) are dynamically computed (not hardcoded), so they self-correct if the underlying
"riskiest product" changes on a future data refresh. Migration matrix (Prior→Current Month)
is the literal transition-probability table a credit committee would want. Downgrade Rate
Trend line carries the same seasoning caveat as Tab 1. Rolling 6-Month Severity chart was
recently upgraded from a static bar to a full trend — **this upgrade surfaced the open item
in Section 5, item 1, not yet resolved in copy.** *Why these values:* migration (not just
snapshot classification) is what actually predicts future NPL, hence the emphasis on rates and
matrices over static counts.

### Tab 4 — EWS Watchlist
**Answers Question 4.** Cards establish scale (client count, exposure, risk multiplier,
potential provisioning) before the ranked table shows the literal actionable list a collections
team would work from, sorted by PD Score. Donut (Watchlist Composition) and scatter (Risk vs.
Exposure Map) show where the flagged population sits — the scatter revealed a genuine insight
(flagged clients cluster at *lower* individual exposure than the broader population's
high-exposure outliers), worth carrying into Phase 4 as a specific finding. Summary matrix ties
client count, exposure, and forward provisioning together per debt group. *Why these values:*
this tab must be immediately usable by a non-technical collections team, so it prioritizes a
literal ranked worklist over aggregate statistics.

### Tab 5 — Stress Testing
**Answers Question 5.** Now redesigned around delta cards (`Stressed X ▲/▼ vs. Baseline`)
rather than separate baseline/stressed card pairs — cleaner, and the comparison is the point.
Sensitivity line chart (with area shading) shows the *entire* 0-20% shock curve regardless of
the slicer's current position, so a reader gets the full picture, not just one scenario point.
Eligible Exposure table and Methodology text box make the scope explicit (Nhóm 1-2 only, flat
20% assumed migration rate) — this tab is the most heavily caveated on purpose, since it's the
easiest one to misread as a forecast rather than a sensitivity tool. *Why these values:* this
is the project's strongest finding (Section 5), so it's built to be unambiguous about what it
does and doesn't claim.

### Tab 6 — Recommendations
**Answers Question 6.** Three headline cards restate the project's most decision-relevant
findings as clean multipliers/percentages. Impact vs. Effort matrix is explicitly a manual,
judgment-based table (not derived from the data) — labeled as such, since fabricating an
"effort" formula would be worse than admitting it's a judgment call. Priority Actions (3 items,
number-badge format) tie each recommendation to a real measure elsewhere in the dashboard.
Illustrative interception-rate table carries a mandatory, non-skippable disclaimer. **Pending:**
the Section 5 wording fix on Priority Action 03, and a planned separate, more strategically
rigorous BIDV-context version (see Section 9 — the existing BIDV draft is considered
insufficient and will be rebuilt from scratch, not patched).

---

## 8. Portfolio Website Context (affects how Phase 4 output should be formatted)

- This project will sit alongside **at least one more project** plus prior school work on a
  personal portfolio website — Phase 4 deliverables should be written so they can be lifted
  into a multi-project site layout, not just as a standalone document
- Desired site experience: **immediate visual hook, scrollable narrative flow, responsive,
  smooth embedding of interactive Power BI or GIFs**
- **Open question for the new chat to ask, not assume:** is Power BI being published to Power BI
  Service for a live embed, or will the site use static screenshots/GIFs? This materially
  changes what Phase 4 needs to prepare (embed code vs. exported animation assets) and should
  be asked directly rather than guessed.
- Also unconfirmed: the website's tech stack/hosting, whether a resume/CV needs to align in
  tone with this write-up, and timeline constraints — all should be asked, not assumed.

---

## 9. Phase 4 Requirements (detailed brief — new chat should treat this as the task list)

### 9.1 Data Storytelling (Problem–Insight–Action–Impact framework)
- **Context & Problem:** the business questions in Section 2, framed as what was at stake
- **Key Insights:** 3-4 defining breakthroughs — strong candidates from this project: the
  stress-test PCR collapse (Section 5), the counter-intuitive tenure finding, the EWS
  watchlist's exposure concentration, and (once resolved) the product-type finding
- **Recommendations:** Tab 6's 3 priority actions, presented with concrete projections
  (already computed, see Section 5) — not new numbers, reuse verified ones
- **Technical Depth:** star schema diagram (dimensions/facts from Section 3), key DAX
  measures (the ones listed across Sections 4-7), ETL logic summary (15%→100% rescale story
  is itself a legitimate technical narrative — shows real engineering judgment, not just a
  clean first pass)

### 9.2 GitHub README
- Technical audit & methodology & limitations section — the "open items" in Section 5 belong
  here explicitly, framed as documented scoping decisions, not hidden gaps

### 9.3 Interview Prep
- **20-25 question/answer pairs**, covering three distinct interviewer personas: **DA Lead**
  (technical/methodology depth — SQL, DAX, model choices, bug-fix stories), **Head of Division**
  (business judgment, prioritization, "why does this matter" framing), **CFO** (capital/
  provisioning impact, regulatory compliance, risk-adjusted decision-making)
- Should explicitly prepare for the two open items in Section 5 being asked about directly
  (e.g., "why do your two risk signals disagree on which product is riskier" is a *good*
  question to be ready for, not one to hope doesn't come up)

### 9.4 Tab 6 BIDV-Context Rebuild (separate task, do first)
- The existing BIDV Context draft is considered too general and not strategically deep enough
  — full rebuild expected, not incremental editing
- New chat should ask what "more strategic" should specifically mean before rebuilding (e.g.,
  deeper regulatory positioning, more specific BIDV organizational context, a different
  action-plan structure) rather than assuming the same shape with more words

---

## 10. Instruction for the New Chat Session

**Before building anything in Phase 4, ask for whatever is missing** — this project has a
history of catching real bugs specifically because numbers were double-checked rather than
assumed, and Phase 4 should hold the same standard. Do not guess at: exact final figures if any
further changes were made after this handoff, the portfolio website's tech stack/embed method,
target tone/audience specifics beyond what's stated in Section 9, or the intended shape of the
BIDV-context rebuild. Ask directly, the way this whole project has operated so far.

---

## 11. Files to Bring to the New Chat

1. This document
2. Current screenshots of all 6 tabs (Tabs 1, 2, 4 as last verified; Tabs 3, 5, 6 reflect the
   latest edits referenced in Section 7)
3. **Do not bring** `Phase3_Dashboard_Design_Guide.md`, `Tab6_Recommendations_Guide.md`, or
   `Tab6_BIDV_Context_Guide.md` — all three are superseded by this document and the actual
   built dashboard; bringing them risks the new session referencing stale specifics

---

## 12. Starting Prompt for New Chat

---

*I'm continuing a Power BI portfolio project (credit risk analytics dashboard, "CreditPulse,"
built on the Home Credit Kaggle dataset, targeting BIDV/VietinBank Data Analyst roles). I've
attached a comprehensive handoff document and current screenshots of all 6 tabs. Please read
the handoff fully before responding — it includes the actual business questions this project
answers, verified numbers, known open items that still need resolving, and a detailed Phase 4
task list.*

*Two things before we start Phase 4: first, rebuild the Tab 6 BIDV-context version — the
existing draft was too general, and I want it more strategically rigorous this time. Second,
for the Phase 4 deliverables (data storytelling writeup, GitHub README, 20-25 interview Q&As),
please ask me directly for anything you need that isn't already in the handoff doc — don't
guess at portfolio website details, exact figures, or scope. Treat the handoff doc as ground
truth; don't re-verify numbers or re-litigate locked design decisions unless I ask.*

---
