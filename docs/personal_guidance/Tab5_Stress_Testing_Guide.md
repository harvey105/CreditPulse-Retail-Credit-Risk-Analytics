# Tab 5 — Stress Testing: Full Build Guide

Same color system as prior tabs — copy exactly:
- Deep Navy `#0B2545` | Slate Blue `#2E5EAA` | Alert Red `#C9483C` | Slate Grey `#5B6B79` | Canvas `#F3F6FA` | Card White `#FFFFFF`
- Risk gradient (Nhóm 1→5): `#2E933C` `#8FB93E` `#F2A93C` `#E4572E` `#8B1E1E`

**Storytelling continuity:** Tabs 1-4 described the portfolio as it stands today. Tab 5 asks *"what if it gets worse?"* — simulating a migration shock on the currently-performing (Nhóm 1-2) book and showing the resulting NPL/provisioning impact. This is the forward-looking companion to Tab 4's EWS watchlist: Tab 4 identified *which* clients are highest-risk; Tab 5 quantifies *what happens to the balance sheet* if a slice of the performing book migrates.

You should already have `10_Stressed NPL Exposure`, `11_Stressed Provisioning`, and the `Migration Shock %` parameter table from earlier setup — confirm these exist before starting (Model view → check `_Key Measures` and the `Migration Shock %` table).

---

## 0. New Measures + Table Needed

**Right-click `_Key Measures` → New Measure:**

```dax
32_Stressed NPL Ratio = 
DIVIDE([10_Stressed NPL Exposure], [1_Total Exposure], 0)
```

```dax
33_Incremental Provisioning Needed = 
[11_Stressed Provisioning] - [4_Total Provisioning]
```

**Create a disconnected "Scenario" table** (this is the standard Power BI pattern for baseline-vs-scenario comparison charts):
1. **Home** ribbon → **Enter Data**
2. Table name: `Scenario Comparison`
3. Column name: `Scenario`, two rows: `Baseline`, `Stressed`
4. Click **Load** — do **not** create any relationship from this table to anything else; it stays disconnected

**Add two more measures that switch based on the Scenario table:**
```dax
34_Provisioning by Scenario = 
SWITCH(
    SELECTEDVALUE('Scenario Comparison'[Scenario]),
    "Baseline", [4_Total Provisioning],
    "Stressed", [11_Stressed Provisioning]
)
```
```dax
35_NPL Exposure by Scenario = 
SWITCH(
    SELECTEDVALUE('Scenario Comparison'[Scenario]),
    "Baseline", [2_NPL Exposure],
    "Stressed", [10_Stressed NPL Exposure]
)
```

---

## 1. Page Setup

- Duplicate Tab 4's page → rename `5. Stress Testing`
- Update sidebar active-tab styling: highlight moves to `Stress Testing`
- Delete Tab 4's specific visuals — keep the shell

---

## 2. Header Banner

- **Text Box 1** (title): `STRESS TESTING — MIGRATION SHOCK SIMULATOR`
  - Bold, size 18, color `#0B2545`
- **Text Box 2** (subtitle): `Simulated impact on NPL and provisioning if performing loans migrate to Nhóm 3`
  - Regular, size 10, color `#5B6B79`

---

## 3. Filter Panel + Shock Control

- Keep `Debt Group` synced slicer (optional on this tab — it's fine to leave it, though it has limited relevance here since the shock always applies specifically to Nhóm 1-2 regardless of the slicer)
- **Add the shock control prominently, not tucked in the sidebar** — place it directly under the header banner, full width:
  - Insert a **Slicer** visual → field: `'Migration Shock %'[Migration Shock %]`
  - Slicer style: **Between** or the single-value slider style (not a dropdown/list — this should read as a physical dial)
  - Label above it: `Migration Shock %` in `#0B2545`, bold, size 12
  - Default position: `0%` (matches the parameter's default)

---

## 4. Row 1 — KPI Cards (5 cards, left to right)

| # | Callout field | Card Title | Subtitle / secondary label | Value color |
|---|---|---|---|---|
| 1 | `3_NPL Ratio` | `Baseline NPL Ratio` | `Current, no shock applied` | `#0B2545` |
| 2 | `32_Stressed NPL Ratio` | `Stressed NPL Ratio` | `At selected migration shock %` | `#C9483C` |
| 3 | `4_Total Provisioning` | `Baseline Provisioning` | `Current, Decree 86/2024` | `#0B2545` |
| 4 | `11_Stressed Provisioning` | `Stressed Provisioning` | `At selected migration shock %` | `#C9483C` |
| 5 | `33_Incremental Provisioning Needed` | `Incremental Provisioning Needed` | `Additional capital buffer required` | `#C9483C` |

- Same card styling as prior tabs
- Cards 1/3 (baseline) stay Deep Navy; Cards 2/4/5 (stressed/delta) use Alert Red, since these move as the slicer moves and represent the "what could go wrong" half of the story

---

## 5. Row 2, Left — Provisioning Sensitivity Curve (Line Chart)

This is the centerpiece visual — a genuine what-if sensitivity chart, not a single-point simulation.

- Visual type: **Line Chart**
- **X-axis:** `'Migration Shock %'[Migration Shock %]`
- **Y-axis:** `11_Stressed Provisioning`
- Chart title: `Provisioning Sensitivity to Migration Shock`
- Chart subtitle: `How required provisioning scales as more of the performing book migrates to Nhóm 3`
- X-axis title: `Migration Shock (%)`
- Y-axis title: `Required Provisioning`
- Line color: `#C9483C`
- **Important:** this chart ignores whatever the slicer is currently set to — it plots the *entire* parameter range (0-20%) as a curve, giving the reader the full sensitivity picture at a glance, while the KPI cards above show the single point corresponding to the slicer's current position. Both views complementing each other is intentional, not a conflict — consider a one-line note under the subtitle: *"Curve shows full 0-20% range; cards above reflect the slider's current position."*

---

## 6. Row 2, Right — Baseline vs. Stressed Comparison (Clustered Column)

- Visual type: **Clustered Column Chart**
- **X-axis:** `'Scenario Comparison'[Scenario]`
- **Values:** `34_Provisioning by Scenario` and `35_NPL Exposure by Scenario`
- Chart title: `Baseline vs. Stressed Scenario`
- Chart subtitle: `Provisioning and NPL exposure at selected shock level`
- X-axis title: `Scenario`
- Y-axis title: `Amount (VND)`
- Colors: `34_Provisioning by Scenario` → `#2E5EAA`, `35_NPL Exposure by Scenario` → `#C9483C`
- Data labels: **On**

---

## 7. Row 3, Left — Shock-Eligible Exposure (Matrix)

- Visual type: **Matrix**
- **Rows:** `portfolio_reporting_base[Debt Group (Current)]`
- Visual-level filter: `current_debt_group` **is** `Nhom 1` **or** `Nhom 2`
- **Values:** `1_Total Exposure`
- Matrix title: `Exposure Eligible for Migration Shock`
- Matrix subtitle: `Only Nhóm 1–2 loans are subject to this simulation`
- Rename `1_Total Exposure` → `Exposure`
- Format Visual → Column headers: background `#0B2545`, font `#FFFFFF`, bold

---

## 8. Row 3, Right — Methodology Note (Text Box)

Not a chart — a plain text box, but essential for credibility. This is the same scoping caveat established when the stress measures were first built:

> **Methodology:** This simulation applies the selected shock percentage to currently-performing (Nhóm 1–2) exposure and assumes all shocked exposure migrates at the Nhóm 3 specific-provisioning rate (20%). This is a portfolio-composition stress test, not a rate-driven forecast — it does not model macroeconomic drivers, timing, or which specific clients would migrate. Treat outputs as a directional capital-planning input, not a point prediction.

- Font: size 9, color `#5B6B79`, background `#F3F6FA`, light border `#E3E9F0`, padded box

---

## 9. Final Check

- [ ] `Scenario Comparison` table created and loaded, no relationship to the model
- [ ] All 4 new measures (`32_`–`35_`) created and correctly formatted
- [ ] Shock slicer is visually prominent, not buried in the sidebar
- [ ] KPI cards visibly change when you move the slicer
- [ ] Sensitivity line chart shows a smooth curve across the full 0-20% range regardless of slicer position
- [ ] Baseline vs. Stressed clustered column updates correctly as the slicer moves
- [ ] Matrix confirms only Nhóm 1-2 exposure is included in the eligible base
- [ ] Methodology text box present and legible — this is what turns "here's a number" into "here's a defensible number"
