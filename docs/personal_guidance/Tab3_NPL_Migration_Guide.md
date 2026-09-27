# Tab 3 — NPL Migration: Full Build Guide

Same color system as Tabs 1-2 — copy exactly:
- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`
- Single-hue ranked gradient: light `#B7C9E3` → dark `#0B2545`

**Storytelling continuity:** Tab 1 established the *point-in-time* NPL picture (0.54%), Tab 2 showed *where* risk concentrates by segment. Tab 3 answers the natural next question: *how does a loan get from healthy to NPL, and how fast?* This tab uses `vw_loan_monthly_status` (monthly grain) — it is **not** affected by the `current_debt_group` fix from Tab 1/2, so these numbers stand independently.

---

## 0. New Calculated Columns + Measures Needed

**On `vw_loan_monthly_status`, add two calculated columns** (New Column):

```dax
Debt Group Rank (Current) = 
SWITCH(
    'vw_loan_monthly_status'[sbv_debt_group],
    "Nhom 1", 1, "Nhom 2", 2, "Nhom 3", 3, "Nhom 4", 4, "Nhom 5", 5,
    BLANK()
)
```

```dax
Debt Group Rank (Prior) = 
SWITCH(
    'vw_loan_monthly_status'[previous_month_debt_group],
    "Nhom 1", 1, "Nhom 2", 2, "Nhom 3", 3, "Nhom 4", 4, "Nhom 5", 5,
    BLANK()
)
```

**On `_Key Measures`, add these** (you already have `9_Loan-Month Transitions`, keep it):

```dax
19_Downgrade Transitions = 
CALCULATE(
    [9_Loan-Month Transitions],
    FILTER('vw_loan_monthly_status', 
        'vw_loan_monthly_status'[Debt Group Rank (Current)] > 'vw_loan_monthly_status'[Debt Group Rank (Prior)]
    )
)
```

```dax
20_Upgrade Transitions = 
CALCULATE(
    [9_Loan-Month Transitions],
    FILTER('vw_loan_monthly_status', 
        'vw_loan_monthly_status'[Debt Group Rank (Current)] < 'vw_loan_monthly_status'[Debt Group Rank (Prior)]
    )
)
```

```dax
21_Downgrade Rate = 
DIVIDE([19_Downgrade Transitions], [9_Loan-Month Transitions], 0)
```

```dax
22_Upgrade Rate = 
DIVIDE([20_Upgrade Transitions], [9_Loan-Month Transitions], 0)
```

```dax
23_Avg Rolling 6M Max DPD = 
AVERAGE('vw_loan_monthly_status'[rolling_6m_max_dpd])
```

```dax
24_Downgrade Rate by Month = 
DIVIDE([19_Downgrade Transitions], [9_Loan-Month Transitions], 0)
```
*(Identical formula to `21_` for now — kept separate so the trend-line definition can diverge later without touching the KPI card.)*

**New — dynamic "worst product type" measures** (same pattern as the Tab 2 fix, so this tab doesn't go stale after your full-scale rerun):
```dax
Highest Risk Product Type = 
VAR SegmentTable = 
    ADDCOLUMNS(
        VALUES('vw_loan_monthly_status'[product_type]),
        "DG", [21_Downgrade Rate]
    )
VAR TopSegment = TOPN(1, SegmentTable, [DG], DESC)
RETURN MAXX(TopSegment, 'vw_loan_monthly_status'[product_type])
```
```dax
Highest Risk Product Downgrade Rate = 
VAR SegmentTable = 
    ADDCOLUMNS(
        VALUES('vw_loan_monthly_status'[product_type]),
        "DG", [21_Downgrade Rate]
    )
VAR TopSegment = TOPN(1, SegmentTable, [DG], DESC)
RETURN MAXX(TopSegment, [DG])
```

---

## 1. Page Setup

- Duplicate Tab 2's page → rename `3. NPL Migration`
- Update sidebar active-tab styling: highlight moves to `NPL Migration`
- Delete Tab 2's specific visuals (cards, bar, heatmap, column chart, matrix) — keep the shell

---

## 2. Header Banner

- **Text Box 1** (title): `NPL MIGRATION — TRACKING LOAN DEGRADATION OVER TIME`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle): `Month-over-month Nhóm 1–5 transitions across the observed loan history`
  - Regular, size 10, color `#5B6B79`

---

## 3. Filter Panel

- Keep `Debt Group` synced slicer (from Tab 1)
- Add one new local slicer:
  - Field: `vw_loan_monthly_status[product_type]`
  - Style: horizontal button chips, label `Product Type`
- Same slicer styling as prior tabs

---

## 4. Row 1 — KPI Cards (4 cards, left to right)

Use **Card (New)** visual for all 4. Card 4 uses the dynamic measures above so it stays accurate after rescaling.

| # | Callout field | Card Title | Subtitle / secondary label | Value color |
|---|---|---|---|---|
| 1 | `9_Loan-Month Transitions` | `Loan-Month Transitions Tracked` | `Total observed month-over-month changes` | `#0B2545` |
| 2 | `21_Downgrade Rate` | `Downgrade Rate` | `Share of transitions moving to a worse group` | `#C9483C` |
| 3 | `22_Upgrade Rate` | `Upgrade Rate` | `Share of transitions moving to a better group` | `#2E933C` |
| 4 | `Highest Risk Product Downgrade Rate` | Dynamic: `"Highest Risk: " & [Highest Risk Product Type]` | `Product line with the steepest degradation` | `#C9483C` |

- Same card styling as prior tabs: white background, `#E3E9F0` border, title `#5B6B79` size 10, value bold size 28, subtitle `#8D99AE` size 9
- Format `21_Downgrade Rate` and `22_Upgrade Rate` as Percentage

---

## 5. Row 2, Left — Migration Matrix Heatmap

- Visual type: **Matrix**
- **Rows:** `vw_loan_monthly_status[Debt Group (Prior Month)]`
- **Columns:** `vw_loan_monthly_status[Debt Group (Monthly)]`
- **Values:** `9_Loan-Month Transitions`
- Matrix title: `Migration Matrix — Prior Month → Current Month`
- Matrix subtitle: `Rows = starting group, columns = ending group`
- Apply conditional formatting:
  1. Click `9_Loan-Month Transitions` in Values well → **Conditional formatting → Background color**
  2. Style: **Gradient**, Minimum `#F3F6FA`, Maximum `#0B2545`
  3. Click **OK**
- Format Visual → Column/Row headers: background `#0B2545`, font `#FFFFFF`, bold
- Small text box under the matrix: *"Diagonal = no change. Above diagonal = downgrade. Below diagonal = upgrade. Cell counts reflect current 15% sample — interpret sparse cells cautiously."*

---

## 6. Row 2, Right — Downgrade Rate Trend (Line Chart)

- Visual type: **Line Chart**
- **X-axis:** `dim_month_relative[MONTHS_BALANCE]` — set **Axis type: Continuous** immediately (confirmed fix from Tab 1's earlier debugging)
- **Y-axis:** `24_Downgrade Rate by Month`
- Chart title: `Downgrade Rate Trend`
- Chart subtitle: `Share of loans worsening a debt group, by relative month — recent months may reflect loan seasoning, not improving risk`
  *(same right-censoring caveat identified on Tab 1's NPL trend line — this chart shares the same axis, so expect a similar pattern near month 0)*
- X-axis title: `Relative Month (0 = Most Recent)`
- Y-axis title: `Downgrade Rate (%)`
- Line color: `#C9483C`

---

## 7. Row 3, Left — Rolling Severity by Product Type (Bar Chart)

- Visual type: **Clustered Bar Chart** (horizontal)
- **Y-axis:** `vw_loan_monthly_status[product_type]`
- **X-axis:** `23_Avg Rolling 6M Max DPD`
- Chart title: `Rolling 6-Month Severity by Product Type`
- Chart subtitle: `Which product line carries the worst trailing delinquency`
- Y-axis title: `Product Type`
- X-axis title: `Avg Rolling 6M Max DPD (days)`
- Colors: single-hue ranked gradient (`#B7C9E3` lowest → `#0B2545` highest)
- Data labels: **On**, position **Outside end**
- Sort: **`...`** → Sort by `23_Avg Rolling 6M Max DPD` → Descending
- Add `9_Loan-Month Transitions` to the **Tooltips** well — shows underlying sample size per bar so small-sample bars aren't over-read (same safeguard applied to Tab 2's heatmap)

---

## 8. Row 3, Right — Product Type Migration Summary (Matrix)

- Visual type: **Matrix**
- **Rows:** `vw_loan_monthly_status[product_type]`
- **Values** (drag in this exact order):
  1. `9_Loan-Month Transitions`
  2. `19_Downgrade Transitions`
  3. `21_Downgrade Rate`
- Matrix title: `Product Type Migration Summary`
- Matrix subtitle: `Transition volume and downgrade share by product line`
- Rename column headers (click each → **Rename for this visual**):
  - `9_Loan-Month Transitions` → `Total Transitions`
  - `19_Downgrade Transitions` → `Downgrades`
  - `21_Downgrade Rate` → `Downgrade Rate (%)`
- Format Visual → Column headers: background `#0B2545`, font `#FFFFFF`, bold
- Format Visual → Specific column → `Downgrade Rate (%)` → Display units: **Percentage**
- Conditional formatting on `Downgrade Rate (%)`: Background color gradient, min `#F3F6FA` → max `#C9483C`

---

## 9. Final Check

- [ ] Both calculated columns (`Debt Group Rank (Current)`, `Debt Group Rank (Prior)`) created on `vw_loan_monthly_status`
- [ ] All measures (`19_`–`24_`, plus the two dynamic "Highest Risk Product Type" measures) created and correctly formatted
- [ ] Migration matrix diagonal (same-group cells) holds the largest values — if downgrades/upgrades outnumber "stable," re-check the rank logic
- [ ] Line chart uses **Continuous** X-axis type — verify immediately
- [ ] Product Type slicer filters all 4 visuals + cards correctly
- [ ] Card 4 dynamically names the worst product type rather than a hardcoded label
- [ ] Tooltip on the bar chart shows transition counts, so sparse bars are visibly sparse
- [ ] All 4 visual titles + subtitles present, axis titles renamed, no raw column names visible
- [ ] Downgrade Rate trend subtitle carries the seasoning/right-censoring caveat

---

## Note Before You Build This

Same caveat as Tab 1/2: this will look sparse on the current 15% sample (very few loans reach Nhóm 3+), so expect the migration matrix to be dominated by the Nhóm 1→Nhóm 1 diagonal cell right now. That's expected. Re-verify every number on this tab after your full-scale re-run — and since none of this tab's measures reference `current_debt_group`, this tab doesn't need to wait for the Tab 1/2 SQL fix to be re-validated; it only needs the same full-scale data refresh.
