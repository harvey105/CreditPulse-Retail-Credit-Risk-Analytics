# Tab 1 — Portfolio Overview: Full Build Guide

Colors used throughout (from the design system — copy these hex codes as-is, adjust later if you want):

- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`

---

## 0. Two Fixes First (do before anything else)

### 0.1 Set relationship to bidirectional
- Go to **Model view**
- Double-click the line between `portfolio_reporting_base` and `vw_loan_monthly_status`
- **Cross filter direction** → change **Single** to **Both**
- Click **OK**

### 0.2 Create the disambiguated NPL trend measure
- Right-click `_Key Measures` → **New Measure** → paste:
```dax
12_Monthly NPL Rate (% of Loans) = 
DIVIDE(
    CALCULATE(
        COUNTROWS('vw_loan_monthly_status'), 
        'vw_loan_monthly_status'[sbv_debt_group] IN {"Nhom 3", "Nhom 4", "Nhom 5"}
    ),
    COUNTROWS('vw_loan_monthly_status'),
    0
)
```
- Format → **Percentage**, 2 decimal places
- The `(% of Loans)` in the name is intentional — keeps it visually distinct from `3_NPL Ratio` (which is exposure-based), so the two numbers are never confused

---

## 1. Page Shell

- Rename **Page 1** → `1. Portfolio Overview`
- Page background: **Format Page → Canvas background** → `#F3F6FA`
- Insert **Rectangle** shape, full page height, left edge, width ~180px → fill `#0B2545`, no border
- Add **Text Box** on top of rectangle:
  - Text: `CreditPulse`
  - Font: bold, size 20, color `#FFFFFF`
- Below logo, add 6 **Text Box** buttons stacked vertically (one per tab, for now only Tab 1's is "active"):
  - Active tab (`Portfolio Overview`): background rectangle `#16345C`, text `#FFFFFF`, bold
  - Inactive tabs (placeholders for now — `Risk Segmentation`, `NPL Migration`, `EWS Watchlist`, `Stress Testing`, `Recommendations`): text color `#AFC1D6`, no background
  - Later: right-click each → **Edit interactions / Bookmarks + Buttons** to make them clickable page links once other tabs exist

---

## 2. Header Banner (top of canvas, right of sidebar)

- **Text Box 1** (title): `PORTFOLIO CREDIT RISK — EXECUTIVE OVERVIEW`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle, directly below): `Portfolio exposure, NPL rates, and provisioning under SBV Circular 31/2024 & Decree 86/2024`
  - Regular, size 10, color `#5B6B79`

---

## 3. Filter Panel

Place below the sidebar logo, above the tab buttons, OR as a slim horizontal strip under the header — pick one location and reuse it on every tab later.

- **Slicer 1**
  - Field: `portfolio_reporting_base[Debt Group (Current)]`
  - Style: dropdown or vertical list
  - Label: `Debt Group`
- **Slicer 2**
  - Field: `vw_loan_monthly_status[product_type]`
  - Style: horizontal button chips
  - Label: `Product Type`
- Slicer background: `#FFFFFF`, selected chip color: `#2E5EAA`, text color: `#0B2545`
- Right-click each slicer → **Sync Slicers** (View ribbon → Sync Slicers pane) → check **Sync** and **Visible** so `Debt Group` carries across future tabs

---

## 4. Row 1 — KPI Cards (5 cards, left to right)

Use the **Card (New)** visual (not the classic Card) for all 5 — it supports a title, callout value, and a secondary label in one visual.

| # | Callout field | Card Title | Subtitle / secondary label text | Value color |
|---|---|---|---|---|
| 1 | `1_Total Exposure` | `Total Exposure` | `Across full MVP sample` | `#0B2545` |
| 2 | `2_NPL Exposure` | `NPL Exposure (G3–G5)` | `Current classification` | `#C9483C` |
| 3 | `3_NPL Ratio` | `Portfolio NPL Ratio` | `Retail benchmark: 2–5%` | `#C9483C` |
| 4 | `4_Total Provisioning` | `Total Provisioning Cost` | `Specific + General, Decree 86/2024` | `#0B2545` |
| 5 | `5_Provision Coverage Ratio` | `Provision Coverage Ratio (PCR)` | `Provisions ÷ NPL exposure` | `#0B2545` |

- Card background: `#FFFFFF`, thin border `#E3E9F0`, rounded corners
- Card Title font: size 10, color `#5B6B79`
- Callout value font: size 28, bold
- Subtitle font: size 9, color `#8D99AE`

---

## 5. Row 2, Left — Exposure by Debt Group (Donut Chart)

- Visual type: **Donut Chart**
- **Legend:** `portfolio_reporting_base[Debt Group (Current)]`
- **Values:** `1_Total Exposure`
- Chart title: `Exposure Breakdown by SBV Debt Group`
- Chart subtitle: `% of total book, by current classification`
- Colors: Format Visual → Colors → set manually per legend value using the risk gradient (Nhóm1 `#2E933C` → Nhóm5 `#8B1E1E`)
- Format Visual → Detail Labels → Label contents: **Category, percent of total**

---

## 6. Row 2, Right — Historical NPL Trend (Line Chart)

- Visual type: **Line Chart**
- **X-axis:** `dim_month_relative[MONTHS_BALANCE]`
- **Y-axis:** `12_Monthly NPL Rate (% of Loans)`
- Chart title: `Historical Monthly NPL Rate Trend`
- Chart subtitle: `% of loan-months in Nhóm 3–5 (count-based, last 36 relative months)`
- X-axis title: `Relative Month (0 = Most Recent)`
- Y-axis title: `NPL Rate (%)`
- Line color: `#2E5EAA`
- Filters pane → drag `MONTHS_BALANCE` in → **Advanced filtering** → is greater than or equal to `-36`
- `...` menu (top right of visual) → **Sort axis** → `MONTHS_BALANCE` → **Sort ascending**

---

## 7. Row 3, Left — Active Loans by Product Type (Bar Chart)

- Visual type: **Clustered Bar Chart** (horizontal)
- **Y-axis (categories):** `vw_loan_monthly_status[product_type]`
- **X-axis (values):** `8_Active Loans (Current Month)`
- Chart title: `Active Loan Volume by Product Type`
- Chart subtitle: `Loans with a snapshot in the most recent relative month`
- Y-axis title: `Product Type`
- X-axis title: `Active Loan Count`
- Bar color: `#2E5EAA` (single flat color — this is a category comparison, not a risk breakdown)
- Format Visual → Data Labels → **On**, position **Outside end**

---

## 8. Row 3, Right — Debt Group Financial Summary (Matrix)

- Visual type: **Matrix**
- **Rows:** `portfolio_reporting_base[Debt Group (Current)]`
- **Values** (drag in this exact order):
  1. `1_Total Exposure`
  2. `2_NPL Exposure`
  3. `3_NPL Ratio`
  4. `4_Total Provisioning`
- Matrix title: `SBV Debt Group Financial Summary`
- Matrix subtitle: `Exposure, NPL, and provisioning by current classification`
- Rename column headers (click each value field → **Rename for this visual**):
  - `1_Total Exposure` → `Total Exposure`
  - `2_NPL Exposure` → `NPL Exposure`
  - `3_NPL Ratio` → `NPL Ratio (%)`
  - `4_Total Provisioning` → `Provisioning Cost`
- Format Visual → Row headers → font color `#0B2545`, background `#FFFFFF`
- Format Visual → Values → font size 10
- Format Visual → Specific column → `NPL Ratio (%)` → Display units: **Percentage**
- Format Visual → Column headers → background `#0B2545`, font color `#FFFFFF`, bold

---

## 9. Final Check

- [ ] Relationship set to **Both**
- [ ] `12_Monthly NPL Rate (% of Loans)` created and formatted as %
- [ ] Both slicers filter all 4 visuals + all 5 cards correctly when tested
- [ ] Donut and Matrix use the exact same 5 risk-gradient colors for the same debt groups
- [ ] Line chart shows -36 to 0 only, ascending left to right
- [ ] All 4 chart titles + subtitles present; all axis titles renamed (no raw column names like `MONTHS_BALANCE` visible on axes)
