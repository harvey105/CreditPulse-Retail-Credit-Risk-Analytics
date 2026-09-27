# Tab 6 — Recommendations: Full Build Guide

Same color system as prior tabs — copy exactly:
- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`
- Success green (new, for "avoided cost" framing): `#2E933C`

**Framing:** this tab is written as an internal capital-planning and risk-monitoring memo — the kind a Head of Retail Credit Risk would present to a Credit Committee — not an interview showcase. Every number on this tab already exists somewhere in Tabs 1-5; this tab's job is synthesis and action, not new analysis. All figures below are drawn directly from your verified 100%-scale run (307,511 clients, 184,207,084,196 total exposure, 0.54% NPL ratio) and cross-checked against the confirmed-current Circular 31/2024/TT-NHNN and Decree 86/2024/NĐ-CP.

---

## 0. New Measures + Tables Needed

**On `_Key Measures`, add:**
```dax
36_Tenure Risk Multiplier = 
DIVIDE(
    CALCULATE([3_NPL Ratio], 'portfolio_reporting_base'[Employment Stability Segment] = "7+ years"),
    CALCULATE([3_NPL Ratio], 'portfolio_reporting_base'[Employment Stability Segment] = "1-3 years"),
    0
)
```
*(Quantifies the Tab 2 finding: how much riskier the highest-NPL tenure segment is vs. the lowest, as a clean multiplier rather than two separate percentages the reader has to divide themselves.)*

**Create a disconnected scenario table** (same pattern as `Migration Shock %`/`Scenario Comparison` from Tab 5):
1. **Home** ribbon → **Enter Data**
2. Table name: `Interception Scenario`
3. Column name: `Rate`, four rows: `0.25`, `0.50`, `0.75`, `1.00`
4. **Load** — no relationship to the model

**Add one more measure:**
```dax
40_Illustrative Provisioning Avoided = 
SELECTEDVALUE('Interception Scenario'[Rate]) * [29_Watchlist Potential Additional Provisioning]
```
*(This is explicitly a scenario calculator, not a forecast — see the disclaimer text box in Section 6. It reuses your already-verified `29_` measure at different hypothetical interception rates, rather than inventing a new claimed success rate.)*

---

## 1. Page Setup

- Duplicate Tab 5's page → rename `6. Recommendations`
- Update sidebar active-tab styling: highlight moves to `Recommendation`
- Delete Tab 5's specific visuals — keep the shell
- **No filter panel on this tab.** Every number here is meant to read as the single, final portfolio-level position — introducing slicers would let a reader "filter away" an inconvenient finding, which undermines the tab's purpose as a fixed point-in-time recommendation memo.

---

## 2. Header Banner

- **Text Box 1** (title): `RECOMMENDATIONS — RISK MANAGEMENT ACTION PLAN`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle): `Priority actions for Credit Risk & Collections leadership, based on the current 100%-scale portfolio`
  - Regular, size 10, color `#5B6B79`

---

## 3. Row 1 — Headline Finding Cards (3 cards)

These are the tab's "so what" numbers — each one is a fact from an earlier tab, restated as a decision-relevant framing.

| # | Callout field | Card Title | Subtitle / secondary label | Value color |
|---|---|---|---|---|
| 1 | `36_Tenure Risk Multiplier` | `Tenure Is the Strongest Risk Signal` | `7+ years tenure NPL rate vs. safest segment (1-3 years)` | `#C9483C` |
| 2 | `30_Watchlist Share of Total Exposure` | `EWS Watchlist Concentrates Forward Risk` | `Of total book carries top-decile predicted risk, still performing` | `#C9483C` |
| 3 | `38_Coverage Erosion` | `Coverage Is Fragile Under Stress` | `Provision coverage collapses at just a 5% migration shock` | `#C9483C` |

- Format `36_Tenure Risk Multiplier` as `"0.0×"` — should read approximately **1.7×**
- Format `30_Watchlist Share of Total Exposure` as Percentage — should read approximately **7.4%**
- Format `38_Coverage Erosion` as `0.00"pp"` — should read approximately **194 pp** (reference the exact Tab 5 figure at whatever shock % you last had selected — note in the subtitle that this is "at 5% shock" to match Tab 5's default)
- Card styling identical to prior tabs

---

## 4. Row 2 — Impact vs. Effort Matrix (Scatter Chart)

This is a **manually-scored qualitative table**, not derived from your data — effort and impact are judgment calls a risk manager would make, and presenting them as if they were computed from the model would be dishonest. Build it transparently:

1. **Home** ribbon → **Enter Data**
2. Table name: `Recommendation Priorities`
3. Columns and rows:

| Initiative | Business_Impact | Implementation_Effort | Category |
|---|---|---|---|
| EWS-Driven Proactive Outreach | 8 | 3 | Quick Win |
| Tenure-Based Underwriting Review | 7 | 4 | Quick Win |
| Product-Level Risk Differentiation | 6 | 6 | Strategy Bet |
| Quarterly Stress-Test Governance | 7 | 5 | Strategy Bet |
| Income-Tier Pricing Adjustment | 4 | 6 | Nice to Have |
| Standalone Mid-Tenure Deep-Dive | 3 | 7 | Deprioritize |

(Scale: 1 = low, 10 = high, for both axes)

4. **Load**
5. Visual type: **Scatter Chart**
6. **X-axis:** `Recommendation Priorities[Implementation_Effort]`
7. **Y-axis:** `Recommendation Priorities[Business_Impact]`
8. **Legend:** `Recommendation Priorities[Category]`
9. **Details:** `Recommendation Priorities[Initiative]`
10. Chart title: `Impact vs. Effort — Initiative Prioritization`
11. Chart subtitle: `Business judgment, not model output — for prioritization discussion only`
12. X-axis title: `Implementation Effort →`
13. Y-axis title: `Business Impact →`
14. Colors: `Quick Win` → `#2E933C`, `Strategy Bet` → `#2E5EAA`, `Nice to Have` → `#F2A93C`, `Deprioritize` → `#8D99AE`
15. Add reference lines at the midpoint of each axis (Format Visual → Analytics → Constant Line, value 5, on both X and Y) to visually create the four quadrants

---

## 5. Row 3 — Priority Actions (3 numbered items, as text boxes)

Build as 3 stacked or side-by-side content blocks, each with a number badge, title, 2-3 bullet points, and an expected-impact line. Use text boxes with manual formatting (not a native Power BI "numbered list" visual):

**01 — EWS-Driven Proactive Outreach** *(Quick Win)*
- Deploy relationship-management contact to the 30,585-client EWS watchlist before migration, prioritized by `PD Decile` and `Predicted Risk` (see Tab 4 ranked table)
- Focus first on the 501 clients already in Nhóm 2 — closer to migration than the Nhóm 1 majority
- **Expected impact:** avoids up to VND 2.74bn in incremental provisioning if migration to Nhóm 3 is intercepted (see Section 6 scenario table for partial-success framing)

**02 — Tenure-Based Underwriting Review** *(Quick Win)*
- Investigate why the 7+ years tenure segment carries a ~1.7× higher NPL rate than the 1-3 years segment — counter to the conventional assumption that job stability reduces risk
- Cross-reference with income bracket (Tab 2 heatmap) to check whether this is a tenure effect or a confounded income/occupation-type effect before changing policy
- **Expected impact:** informs scorecard recalibration; low-cost investigation, high downstream value if the driver is identifiable

**03 — Product-Level Risk Differentiation** *(Strategy Bet)*
- POS_CASH loans show a materially higher downgrade rate (0.53%) than credit cards (0.29%) — consider differentiated monitoring thresholds or pricing by product line
- Pair with the Rolling 6-Month Severity finding (Tab 3) confirming POS_CASH also carries worse trailing delinquency — two independent signals pointing the same direction
- **Expected impact:** reduces blended portfolio downgrade rate by addressing the specific product driving it, rather than applying uniform policy across both products

Text formatting: number badge `#0B2545` background circle with white bold number, title bold size 14 color `#0B2545`, bullets size 11 color `#5B6B79`, "Expected impact" line bold size 11 color `#C9483C`

---

## 6. Row 4 — Illustrative Impact Scenario (Table + Disclaimer)

**Left: Table visual**
- Visual type: **Table**
- **Columns:** `Interception Scenario[Rate]`, `40_Illustrative Provisioning Avoided`
- Table title: `Provisioning Avoided by Watchlist Interception Rate`
- Table subtitle: `Illustrative arithmetic only — not a predicted outcome`
- Rename `Rate` → `Interception Rate`, format as Percentage
- Rename `40_Illustrative Provisioning Avoided` → `Provisioning Avoided (VND)`
- Format Visual → Values: font size 11

**Right: Disclaimer text box**
> **Note on this scenario table:** These figures apply hypothetical interception rates (25%/50%/75%/100%) to the already-verified EWS watchlist provisioning exposure (`29_Watchlist Potential Additional Provisioning`, VND 2.74bn). They illustrate the *scale* of the opportunity, not a predicted success rate — no historical intervention-effectiveness data exists yet for this portfolio. Track actual outreach outcomes going forward to replace this illustrative table with a measured one.

- Font: size 9, color `#5B6B79`, background `#F3F6FA`, bordered box — same style as Tab 5's methodology note, for visual consistency across the two most caveat-sensitive tabs

---

## 7. Final Check

- [ ] `36_Tenure Risk Multiplier` created — reads approximately 1.7×
- [ ] `Interception Scenario` table created and loaded, no relationship to the model
- [ ] `40_Illustrative Provisioning Avoided` correctly scales across the 4 rate rows (25% row ≈ 685M, 100% row ≈ 2.74bn)
- [ ] `Recommendation Priorities` table entered manually, scatter chart shows 4 visually distinct quadrants
- [ ] No filter panel present on this page (intentional — see Section 1)
- [ ] All 3 headline cards read as decision-relevant framings, not just repeated raw percentages
- [ ] Priority action text is legible, numbered, and each item's "Expected impact" line ties back to a real measure elsewhere in the dashboard
- [ ] Illustrative scenario table's disclaimer is present and not skippable — this is the tab most likely to be over-read as a forecast if the caveat is missing
