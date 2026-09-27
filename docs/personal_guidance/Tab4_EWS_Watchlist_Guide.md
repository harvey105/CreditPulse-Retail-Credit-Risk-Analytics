# Tab 4 — EWS Watchlist: Full Build Guide

Same color system as prior tabs — copy exactly:
- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`
- Single-hue ranked gradient: light `#B7C9E3` → dark `#0B2545`

**Storytelling continuity:** Tab 1 showed the current NPL picture. Tab 2 showed where risk concentrates. Tab 3 showed how loans degrade over time. Tab 4 is where the dashboard becomes *actionable*: a ranked, exportable list of currently-healthy (Nhóm 1-2) clients whose predicted default probability puts them in the top 10% of the portfolio — the collections/monitoring team's actual worklist.

---

## 0. New Measures Needed

Right-click `_Key Measures` → **New Measure** → paste each:

```dax
26_Avg PD Score (Watchlist) = 
CALCULATE(AVERAGE('portfolio_reporting_base'[PD_Score]), 'portfolio_reporting_base'[EWS_Flag] = 1)
```

```dax
27_Watchlist Risk Multiplier = 
DIVIDE([26_Avg PD Score (Watchlist)], [14_Avg PD Score (Portfolio)], 0)
```

```dax
28_Avg Tenure (Watchlist, Years) = 
CALCULATE(AVERAGE('portfolio_reporting_base'[Employment Tenure (Years)]), 'portfolio_reporting_base'[EWS_Flag] = 1)
```

```dax
29_Watchlist Potential Additional Provisioning = 
[7_EWS Watchlist Exposure] * 0.20
```
*(If every watchlist client migrated to Nhóm 3 tomorrow, this is the incremental specific provisioning the bank would need to book — a direct bridge into Tab 5's stress testing and Tab 6's recommendations.)*

```dax
30_Watchlist Share of Total Exposure = 
DIVIDE([7_EWS Watchlist Exposure], [1_Total Exposure], 0)
```

---

## 1. Page Setup

- Duplicate Tab 3's page → rename `4. EWS Watchlist`
- Update sidebar active-tab styling: highlight moves to `EWS Watchlist`
- Delete Tab 3's specific visuals — keep the shell

---

## 2. Header Banner

- **Text Box 1** (title): `EWS WATCHLIST — PROACTIVE MONITORING TARGET LIST`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle): `Currently performing clients (Nhóm 1–2) with predicted default risk in the top decile`
  - Regular, size 10, color `#5B6B79`

---

## 3. Filter Panel

- Keep `Debt Group` synced slicer
- Add two new local slicers:
  - Field: `portfolio_reporting_base[Employment Stability Segment]`, label `Employment Tenure`
  - Field: `portfolio_reporting_base[Income Bracket]`, label `Income Bracket`
- Same slicer styling as prior tabs

---

## 4. Row 1 — KPI Cards (4 cards, left to right)

| # | Callout field | Card Title | Subtitle / secondary label | Value color |
|---|---|---|---|---|
| 1 | `6_EWS Watchlist Clients` | `EWS Watchlist Clients` | `Top 10% PD, currently Nhóm 1–2` | `#C9483C` |
| 2 | `7_EWS Watchlist Exposure` | `EWS Watchlist Exposure` | `30_Watchlist Share of Total Exposure — as % of book` | `#C9483C` |
| 3 | `27_Watchlist Risk Multiplier` | `Watchlist Risk Multiplier` | `Avg PD Score vs portfolio average` | `#C9483C` |
| 4 | `29_Watchlist Potential Additional Provisioning` | `Potential Additional Provisioning` | `If watchlist migrates to Nhóm 3 (20% rate)` | `#0B2545` |

- Format `27_Watchlist Risk Multiplier` with custom format `"0.0×"`
- For Card 2's subtitle, either add `30_Watchlist Share of Total Exposure` as a second measure in the Card (New) visual's secondary field, or write it directly as a text box beneath the card if the visual only supports one subtitle field — format as Percentage

---

## 5. Row 2, Left — EWS Watchlist Ranked Table

- Visual type: **Table**
- **Columns** (drag in this exact order):
  1. `portfolio_reporting_base[SK_ID_CURR]`
  2. `portfolio_reporting_base[Debt Group (Current)]`
  3. `portfolio_reporting_base[PD_Score]`
  4. `portfolio_reporting_base[PD Decile]`
  5. `portfolio_reporting_base[AMT_CREDIT]`
  6. `portfolio_reporting_base[Employment Stability Segment]`
- Table title: `EWS Watchlist — Ranked by Predicted Risk`
- Table subtitle: `Top-ranked flagged clients, highest PD first`
- Add a visual-level filter: `portfolio_reporting_base[EWS_Flag]` **is** `1`
- Sort: click the `PD_Score` column header to sort **descending**
- Optional but recommended — cap the list length for readability:
  - Filters pane → click `SK_ID_CURR` (or add PD_Score as a Top N filter) → **Top N** → **Top** `50` by `PD_Score`
- Rename column headers (click each → **Rename for this visual**):
  - `SK_ID_CURR` → `Client ID`
  - `Debt Group (Current)` → `Current Group`
  - `PD_Score` → `Predicted Risk (PD)`
  - `PD Decile` → `Risk Decile`
  - `AMT_CREDIT` → `Exposure`
  - `Employment Stability Segment` → `Tenure`
- Format Visual → Column headers: background `#0B2545`, font `#FFFFFF`, bold
- Format `Predicted Risk (PD)` column: Conditional formatting → Background color → Gradient, min `#F3F6FA` → max `#C9483C`

---

## 6. Row 2, Right — Watchlist Split by Current Group (Donut)

- Visual type: **Donut Chart**
- **Legend:** `portfolio_reporting_base[Debt Group (Current)]`
- **Values:** `7_EWS Watchlist Exposure`
- Visual-level filter: `EWS_Flag` **is** `1`
- Chart title: `Watchlist Composition — Nhóm 1 vs Nhóm 2`
- Chart subtitle: `Which performing tier carries the flagged exposure`
- Colors: use the same risk gradient (`#2E933C` for Nhóm 1, `#8FB93E` for Nhóm 2) — since only two categories will appear here, this stays visually consistent with every other debt-group visual on the dashboard
- Format Visual → Detail Labels → **Category, percent of total**

---

## 7. Row 3, Left — Risk vs. Exposure Map (Scatter Chart)

- Visual type: **Scatter Chart**
- **X-axis:** `portfolio_reporting_base[PD_Score]`
- **Y-axis:** `portfolio_reporting_base[AMT_CREDIT]`
- **Legend:** `portfolio_reporting_base[EWS_Flag]` *(treat as category — 0/1)*
- **Details:** `portfolio_reporting_base[SK_ID_CURR]` *(so each client is a distinct point, not aggregated)*
- Chart title: `Risk vs. Exposure Map`
- Chart subtitle: `Each point = one client — red marks EWS-flagged`
- X-axis title: `Predicted Default Probability (PD Score)`
- Y-axis title: `Exposure (AMT_CREDIT)`
- Colors: `EWS_Flag = 0` → `#B7C9E3` (light, background), `EWS_Flag = 1` → `#C9483C` (alert red, stands out)
- Format Visual → Markers → reduce size slightly (e.g., 4px) given likely high point density

---

## 8. Row 3, Right — Watchlist Summary (Matrix)

- Visual type: **Matrix**
- **Rows:** `portfolio_reporting_base[Debt Group (Current)]`
- Visual-level filter: `EWS_Flag` **is** `1`
- **Values** (drag in this exact order):
  1. `18_Client Count`
  2. `7_EWS Watchlist Exposure`
  3. `26_Avg PD Score (Watchlist)`
  4. `29_Watchlist Potential Additional Provisioning`
- Matrix title: `Watchlist Summary by Current Group`
- Matrix subtitle: `Client volume, exposure, and forward provisioning risk`
- Rename column headers:
  - `18_Client Count` → `Clients`
  - `7_EWS Watchlist Exposure` → `Exposure`
  - `26_Avg PD Score (Watchlist)` → `Avg Risk Score`
  - `29_Watchlist Potential Additional Provisioning` → `Potential Add'l Provisioning`
- Format Visual → Column headers: background `#0B2545`, font `#FFFFFF`, bold

---

## 9. Final Check

- [ ] All 5 new measures (`26_`–`30_`) created and correctly formatted
- [ ] Ranked table filtered to `EWS_Flag = 1` only, sorted descending by PD Score, capped to a readable Top N
- [ ] Donut, scatter, and summary matrix all consistently filtered to `EWS_Flag = 1` where intended
- [ ] Scatter chart clearly visually separates flagged (red) from non-flagged (light blue) clients
- [ ] Employment Tenure / Income Bracket slicers correctly filter the whole page
- [ ] `30_Watchlist Share of Total Exposure` reads as a sensible small percentage of the total book, not the same number as `7_EWS Watchlist Exposure` itself
- [ ] All visual titles + subtitles present, axis/column titles renamed, no raw column names visible

---

## Note Before You Build This

`PD_Score` here is the same LightGBM output flagged earlier as **not a calibrated probability** (model trained with `class_weight='balanced'`, so the average score runs well above the true portfolio default rate). That's fine for *ranking* — which is exactly what this tab uses it for — but avoid any phrasing on this tab that states PD_Score as a literal "X% chance of default." Stick to relative-risk framing ("top decile," "risk multiplier vs. average"), consistent with how Tab 2 handles the same caveat.
