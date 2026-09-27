# Tab 2 — Risk Segmentation: Full Build Guide

Same color system as Tab 1 — copy exactly:
- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`
- New for this tab — **single-hue ranked gradient** (for segment/decile bars that are NOT a debt-group breakdown): light `#B7C9E3` (lowest) → dark `#0B2545` (highest)

---

## 0. New Measures Needed (create all before building visuals)

Right-click `_Key Measures` → **New Measure** → paste each:

```dax
12_NPL Ratio (Under 1yr Tenure) = 
CALCULATE([3_NPL Ratio], 'portfolio_reporting_base'[Employment Stability Segment] = "< 1 year")
```

```dax
13_Avg PD Score (Decile 10) = 
CALCULATE(AVERAGE('portfolio_reporting_base'[PD_Score]), 'portfolio_reporting_base'[PD Decile] = "Decile 10")
```

```dax
14_Avg PD Score (Portfolio) = 
AVERAGE('portfolio_reporting_base'[PD_Score])
```

```dax
15_PD Multiplier (Decile 10 vs Avg) = 
DIVIDE([13_Avg PD Score (Decile 10)], [14_Avg PD Score (Portfolio)], 0)
```

```dax
16_Exposure Share (Bottom Income Bracket) = 
DIVIDE(
    CALCULATE([1_Total Exposure], 'portfolio_reporting_base'[Income Bracket] = "< 100K"),
    [1_Total Exposure], 0
)
```

```dax
17_Total Clients Profiled = 
DISTINCTCOUNT('portfolio_reporting_base'[SK_ID_CURR])
```

```dax
18_Client Count = 
DISTINCTCOUNT('portfolio_reporting_base'[SK_ID_CURR])
```

**Note:** if your `Income Bracket` breakpoints haven't been sanity-checked against the real `AMT_INCOME_TOTAL` distribution yet, do that first (Data view → right-click the column → **Column statistics**, or a quick `.describe()` in Python on your exported CSV) — adjust the `< 100K` cutoff in the `Income Bracket` calculated column if it doesn't roughly correspond to your bottom quartile.

---

## 1. Page Setup

- Duplicate Tab 1's page (right-click page tab → **Duplicate page**) so the sidebar/header shell carries over — don't rebuild it from scratch
- Rename the new page → `2. Risk Segmentation`
- In the sidebar, update the active-tab styling: swap the highlight background (`#16345C`) from "Portfolio Overview" onto "Risk Segmentation"; the other 5 tab labels return to inactive style (`#AFC1D6`, no background)
- Delete Tab 1's specific visuals (cards, donut, line, bar, matrix) — keep the shell (rectangle, logo, sidebar buttons, canvas background) only

---

## 2. Header Banner

- **Text Box 1** (title): `RISK SEGMENTATION — WHERE DEFAULT RISK CONCENTRATES`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle): `Portfolio risk by employment stability, income tier, and predicted default decile`
  - Regular, size 10, color `#5B6B79`

---

## 3. Filter Panel

Reuse the sidebar filter area from Tab 1. Keep `Debt Group` synced (it should already auto-appear here via **Sync Slicers**). Add two new slicers local to this tab:

- **Slicer 1**
  - Field: `portfolio_reporting_base[Employment Stability Segment]`
  - Style: horizontal button chips
  - Label: `Employment Tenure`
- **Slicer 2**
  - Field: `portfolio_reporting_base[Income Bracket]`
  - Style: horizontal button chips
  - Label: `Income Bracket`
- Same slicer styling as Tab 1: background `#FFFFFF`, selected chip `#2E5EAA`, text `#0B2545`
- Do **not** sync these two across other tabs — they're local to Tab 2's segmentation story

---

## 4. Row 1 — KPI Cards (4 cards, left to right)

Use **Card (New)** visual for all 4.

| # | Callout field | Card Title | Subtitle / secondary label | Value color |
|---|---|---|---|---|
| 1 | `12_NPL Ratio (Under 1yr Tenure)` | `NPL Ratio — <1yr Tenure` | `vs 3_NPL Ratio portfolio average` | `#C9483C` |
| 2 | `15_PD Multiplier (Decile 10 vs Avg)` | `Top Decile Risk Multiplier` | `Avg PD Score, Decile 10 vs portfolio` | `#C9483C` |
| 3 | `16_Exposure Share (Bottom Income Bracket)` | `Exposure in Lowest Income Tier` | `Share of total book, <100K bracket` | `#0B2545` |
| 4 | `17_Total Clients Profiled` | `Total Clients Profiled` | `With full demographic + behavioral data` | `#0B2545` |

- Card styling identical to Tab 1: white background, `#E3E9F0` border, title `#5B6B79` size 10, value bold size 28, subtitle `#8D99AE` size 9
- Format `12_NPL Ratio` and `3_NPL Ratio` reference as Percentage where used; format `15_PD Multiplier` with `"0.0×"` custom format so it reads e.g. `2.3×`

---

## 5. Row 2, Left — NPL Ratio by Employment Stability (Bar Chart)

- Visual type: **Clustered Bar Chart** (horizontal)
- **Y-axis (categories):** `portfolio_reporting_base[Employment Stability Segment]`
- **X-axis (values):** `3_NPL Ratio`
- Chart title: `NPL Ratio by Employment Tenure`
- Chart subtitle: `Job stability vs default risk concentration`
- Y-axis title: `Tenure Segment`
- X-axis title: `NPL Ratio (%)`
- Colors: single-hue ranked gradient (`#B7C9E3` lowest NPL → `#0B2545` highest NPL) — Format Visual → Colors → set per-category manually after checking which segment ranks highest
- Data labels: **On**, format as Percentage, position **Outside end**
- Sort: click **`...`** → **Sort by** `3_NPL Ratio` → **Descending** (worst segment appears first/top)

---

## 6. Row 2, Right — NPL Heatmap: Income × Tenure (Matrix)

- Visual type: **Matrix**
- **Rows:** `portfolio_reporting_base[Income Bracket]`
- **Columns:** `portfolio_reporting_base[Employment Stability Segment]`
- **Values:** `3_NPL Ratio`
- Matrix title: `NPL Risk Heatmap — Income × Tenure`
- Matrix subtitle: `Darker = higher default concentration`
- Apply conditional formatting as a color scale:
  1. Click the `3_NPL Ratio` value field in the Values well → **Conditional formatting → Background color**
  2. Format style: **Gradient**
  3. Minimum: `#F3F6FA` (near-white, matches canvas)
  4. Maximum: `#C9483C` (alert red)
  5. Click **OK**
- Format Visual → Column/Row headers: background `#0B2545`, font color `#FFFFFF`, bold
- Format Visual → Values → font size 10, format `3_NPL Ratio` cells as Percentage

---

## 7. Row 3, Left — Client Distribution by PD Decile (Column Chart)

- Visual type: **Clustered Column Chart**
- **X-axis:** `portfolio_reporting_base[PD Decile]`
  - Click the field in the X-axis well → confirm **Sort by column** is set to `PD Decile Number` (should already be set from earlier setup — verify)
- **Y-axis:** `18_Client Count`
- Chart title: `Client Distribution by PD Risk Decile`
- Chart subtitle: `Decile 10 = highest predicted default probability`
- X-axis title: `PD Decile`
- Y-axis title: `Number of Clients`
- Colors: single-hue ranked gradient, light `#B7C9E3` (Decile 1) → dark `#0B2545` (Decile 10) — set manually per category in Format Visual → Colors
- Data labels: **On**, position **Outside end**

---

## 8. Row 3, Right — Income Bracket Summary (Matrix)

- Visual type: **Matrix**
- **Rows:** `portfolio_reporting_base[Income Bracket]`
- **Values** (drag in this exact order):
  1. `1_Total Exposure`
  2. `3_NPL Ratio`
  3. `14_Avg PD Score (Portfolio)` *(will auto-recalculate per row context to show avg PD for that income bracket)*
  4. `18_Client Count`
- Matrix title: `Income Bracket Summary`
- Matrix subtitle: `Exposure, risk, and client volume by income tier`
- Rename column headers (click each → **Rename for this visual**):
  - `1_Total Exposure` → `Total Exposure`
  - `3_NPL Ratio` → `NPL Ratio (%)`
  - `14_Avg PD Score (Portfolio)` → `Avg PD Score`
  - `18_Client Count` → `Clients`
- Format Visual → Column headers: background `#0B2545`, font `#FFFFFF`, bold
- Format Visual → Row headers: font `#0B2545`, background `#FFFFFF`
- Format Visual → Specific column → `NPL Ratio (%)` → Display units: **Percentage**

---

## 9. Final Check

- [ ] All 7 new measures (`12_` through `18_`) created and formatted correctly
- [ ] `Income Bracket` breakpoints verified against real `AMT_INCOME_TOTAL` distribution, not left as placeholder guesses
- [ ] Employment Tenure and Income Bracket slicers filter all cards + all 4 visuals correctly
- [ ] `Debt Group` slicer (synced from Tab 1) also correctly filters this page
- [ ] Bar chart sorted descending by NPL Ratio (worst segment on top)
- [ ] Heatmap matrix shows a visible color gradient, not a flat single color (if flat, check that `Income Bracket` actually has more than one populated value in the current sample)
- [ ] PD Decile column chart reads 1 → 10 left to right, not alphabetically
- [ ] All 4 chart titles + subtitles present, all axis titles renamed (no raw column names visible)
