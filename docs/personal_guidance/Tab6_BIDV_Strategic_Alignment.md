# Tab 6 (BIDV Context) — Enterprise Risk Strategy & Implementation Blueprint (v2)

**Supersedes:** `Tab6_BIDV_Context_Guide.md` (v1, static benchmark table) and Helper 1's first
rebuild draft. This version keeps Helper 1's strongest structural idea — replacing a naive
benchmark table with a "methodology transfer" narrative anchored in BIDV's real H1 2026
numbers — while correcting three factual issues, removing one scope-boundary overreach, and
adding a sourcing-verification layer that the earlier drafts skipped.

**Changelog from Helper 1's draft (read before building):**
1. Row 5 ("Enterprise Data Pipeline" — Oracle/Kafka/SAS/Microsoft Fabric) removed entirely.
   It listed infrastructure outside both the actual project stack (MySQL/Python/Power BI) and
   a DA fresher's plausible hands-on experience — the same category of overreach Helper 1
   correctly criticized Helper 2 for in the treasury/capital domain. Replaced with a
   scope-honest "What This Demonstrates" table (Section 5 below).
2. PCR base figure corrected from a confident "109%" to a flagged range (press reports vary
   99.9%–109% for end-2025; verify against BIDV's actual H1 2026 financial statement before
   presenting a precise Δpp claim).
3. The unsourced "CIC reclassification within 3 days" and "100% provisioning of restructured
   debt by Dec 31, 2024" claims are removed/softened — neither could be independently verified.
4. Department names (Khối/Phòng/Ban labels) are now framed as illustrative, not asserted as
   BIDV's actual org chart — softening a claim you likely can't verify as an outside candidate.
5. Retail loan share reintroduced at the correct, better-sourced figure: 47.4% (end-2025, from
   BIDV's own April 2026 AGM disclosure — a first-party source), replacing the stale 47.5%
   Q3-2025 IR-deck figure from v1.
6. "2025 NPL Target ≤1.6%" relabeled: BIDV's own AGM statement frames this as a **2026**
   operating target, not 2025.

**Before you build this in Power BI, decide/confirm these three things** (they're your call,
not mine — flagged rather than assumed, per how this whole project has operated):
- Do you want the department-name framing kept (illustrative) or dropped entirely in favor of
  generic "Retail Risk / Collections" language? V2 defaults to illustrative + labeled as such.
- Is a precise PCR end-2025 base worth pulling from BIDV's actual BCTC footnote before this
  goes in front of an interviewer, or is the flagged range acceptable to present as-is?
- Do you want the retail-share card reinstated (v2 includes it) or left out, matching Helper
  1's leaner 4-card layout?

---

## 0. Design System & Page Specifications

- **Page Name in Power BI:** `6. Recommendations (BIDV Context)`
- **Sidebar Navigation Label:** `Recommendation` (kept consistent with the base Tab 6, per the
  original guide's rationale — same-looking nav when swapping pages before a presentation)
- **Canvas Size:** 16:9 (1280×720 or 1920×1080)
- **Background Canvas:** `#F3F6FA` | **Card/Container Fill:** `#FFFFFF` (12px radius, subtle shadow)
- **Colors (matches Handoff Section 6 design system exactly — do not deviate):**
  - Deep Navy `#0B2545` (headers, primary metrics, borders)
  - Slate Blue `#2E5EAA` (primary accent, strategic bets)
  - Alert Red `#C9483C` (risk values only — NPL, Group 3–5 spikes, downgrades)
  - Slate Grey `#5B6B79` (secondary text, captions)
  - Forest Green `#2E933C` (quick wins, positive framing)

---

## 1. Header Banner

- **Text Box 1 (Title):** `STRATEGIC ALIGNMENT — BIDV RISK & RETAIL PRIORITIES`
  Bold, 18pt, `#0B2545`
- **Text Box 2 (Subtitle):** `How CreditPulse's EWS and migration framework maps onto BIDV's current asset-quality environment under Circular 31/2024/TT-NHNN and Decree 86/2024/NĐ-CP`
  Regular, 10pt, `#5B6B79`

---

## 2. Row 1 — Headline Cards (5 cards, static typed values — not DAX-driven; these are external facts)

| # | Value | Card Title | Subtitle | Value Color |
|---|---|---|---|---|
| 1 | `+168.3%` | `BIDV Group 3 Spike (H1 2026)` | `Nợ nhóm 3 grew from ~4.47T to ~12.00T VND, 31 Dec 2025 → 30 Jun 2026 — leading edge of deterioration` | `#C9483C` |
| 2 | `~76%` | `BIDV Provision Coverage (PCR)` | `Down from an end-2025 base reported 99.9%–109% depending on source (verify exact figure before citing a precise Δpp)` | `#C9483C` |
| 3 | `30,585` | `CreditPulse Pre-NPL Targets` | `Performing clients (Nhóm 1–2) flagged in top-decile PD — before any Group 3 reclassification` | `#2E5EAA` |
| 4 | `~2.74bn` | `Addressable Buffer Protection` | `Specific provisioning avoidable if 100% of watchlist migration is intercepted (illustrative arithmetic, see Tab 4)` | `#2E933C` |
| 5 | `47.4%` | `BIDV Retail Loan Share` | `Of total book, end-2025 (BIDV's own AGM disclosure, Apr 2026) — retail remains BIDV's stated growth priority` | `#2E5EAA` |

**Sourcing note (small text box beneath the row, 8pt, `#5B6B79`):** *Figures 1, 2, 5 are drawn
from BIDV's H1 2026 interim consolidated financial statements and its April 2026 AGM
disclosures, as reported in Vietnamese financial press. Figure 2's end-2025 base varies across
outlets (99.9%–109%); confirm against BIDV's audited statement footnotes before quoting a
precise change. Figures 3–4 are CreditPulse model outputs (Home Credit dataset), not BIDV data.*

---

## 3. Row 2 — The Problem: Why Statutory Reporting Leaves a Blind Spot

### 3A. Diagnostic Table

**Title:** `Asset Quality Management: Statutory Snapshots vs. CreditPulse Granular Analytics`
Dark Navy header (`#0B2545`), alternate row shading, 9.5pt.

| Dimension | BIDV Statutory Disclosures (Current Reality) | CreditPulse Framework Capability | Why It Matters |
|---|---|---|---|
| **Measurement grain** | Net balance-sheet stock (aggregated quarterly Group 1–5 balances) | Loan-level monthly transition matrix (12.8M transitions tracked, Tab 3) | Net stocks can't distinguish new deterioration from write-offs/repayment offsetting each other — CreditPulse's gross flows can |
| **Lead time** | Lagging — recognized once a loan crosses into Group 3+ or CIC flags it | Leading — ML PD scorer (Tab 4) flags risk while a loan is still Group 1 | Earlier intervention window before mandatory specific provisioning kicks in |
| **Segment visibility** | Macro totals only; no public tenure/behavioral splits | Multi-dimensional segmentation (tenure, income, product — Tab 2) | Surfaces counter-intuitive risk (e.g., 7+yr tenure carrying 1.64× the NPL rate of the safest cohort) |
| **Stress testing** | Periodic regulatory reporting | Portfolio-composition shock simulator with live Decree 86 buffer erosion (Tab 5) | On-demand sensitivity view for a credit committee, not a batch cycle |

### 3B. Strategic Callout Box
Fill `#F3F6FA`, border 1.5px `#2E5EAA`

> **The Analytical Core:** In BIDV's H1 2026 results, Group 5 (loss) grew only 2.3% while Group 3
> (substandard) grew over 168% — asset-quality pressure is concentrated in *newly migrating*
> debt, not legacy write-off candidates. Statutory reporting only captures this after a loan
> crosses the Group 3 threshold. CreditPulse's EWS approach is built to flag that same
> population — while it's still performing and provisioning cost is 0% (Group 1) or 5%
> (Group 2) rather than the 20%+ specific-provision cliff that follows a Group 3 reclassification.

---

## 4. Row 3 — Prescriptive Action Plan

Three initiatives, framed as *illustrative applications of BIDV's stated retail-risk divisions*
— not asserted as BIDV's confirmed internal org chart. Adjust department labels to generic
"Retail Risk / Collections" language if you can't verify BIDV's actual structure.

**Priority Action 01 | Early Collections & Restructuring Interception**
*Illustrative target: Retail Risk Management & Debt Handling functions*
- **Context:** BIDV's Group 3 balance nearly tripled in H1 2026. Under Decree 86, a Group 3
  classification triggers an immediate 20% specific provision — a meaningful step up from
  Group 1–2.
- **Action:** Apply the Tab 4 EWS Watchlist logic to performing (Nhóm 1–2) borrowers scoring in
  PD Decile 10; prioritize proactive outreach before reclassification.
- **Expected Impact:** Intercepting 25% of the 30,585 flagged watchlist clients protects
  roughly VND 686M in simulated provisioning (illustrative arithmetic, see Tab 4/6 — not a
  predicted success rate).

**Priority Action 02 | Retail Scorecard Recalibration: The Tenure Paradox**
*Illustrative target: Retail Underwriting / Credit Model Development*
- **Context:** Conventional underwriting assumes longer tenure = lower risk. CreditPulse's
  Tab 2 shows 7+ year tenure carries the *highest* NPL ratio (0.68%), a 1.64× multiplier over
  the safest cohort (1–3 years).
- **Action:** Audit unsecured retail/overdraft scorecards for over-weighting tenure as a
  protective feature; investigate debt-capacity saturation among longer-tenure borrowers.
- **Expected Impact:** Reduces early-vintage delinquency in payroll-linked lending without
  penalizing younger, shorter-tenure applicants.

**Priority Action 03 | Product-Differentiated Monitoring**
*Illustrative target: Card Products / MyShop Pro & Household-Business Lending*
- **Context:** Tab 3 shows two distinct patterns, kept separate rather than conflated: POS_CASH
  has a steeper downgrade rate (0.53% vs. 0.29% for credit cards — 1.8×), while credit cards
  show *higher* chronic rolling delinquency for most of the observed history, converging with
  POS_CASH only near the most recent month.
- **Action:** Apply differentiated triggers — early hard-collections outreach for cash/
  installment products at first sign of delinquency; automated line-reduction for revolving
  credit-card balances at repeated missed cycles.
- **Expected Impact:** Targets each product's actual degradation shape rather than a uniform
  policy. *(Note: this reflects a real, current retail push — BIDV publicly launched MyShop Pro,
  a digital platform for household businesses/micro-merchants, alongside BIDV Home in
  August 2026, confirming retail-segment digitization is an active priority.)*

---

## 5. Row 4 — What This Project Demonstrates (replaces Helper 1's Enterprise IT table)

Scope-honest alternative to an infrastructure roadmap: shows the actual, verifiable skills this
project used, mapped to the BIDV problem — without claiming familiarity with enterprise tools
that weren't part of the build.

**Title:** `From Kaggle Prototype to a BIDV-Relevant Capability`

| This Project (Verified Build) | Maps to BIDV's Current Need | Evidence |
|---|---|---|
| MySQL star schema + window functions (`LAG()`, rolling 6-month aggregates) | Loan-level transition tracking vs. BIDV's quarterly net-stock reporting | Handoff Section 3; Tab 3 migration matrix |
| Python/LightGBM out-of-fold PD scoring (`cross_val_predict`, honest ranking) | Early identification of at-risk performing loans before Group 3 reclassification | Handoff Section 5; Tab 4 EWS watchlist |
| Decree 86-compliant provisioning engine (0/5/20/50/100% + 0.75% general buffer) | Direct mechanical mirror of the provisioning cliff BIDV is currently absorbing | Handoff Section 1; Tab 1 & 5 |
| Power BI stress-test simulator (portfolio-composition shock, not macro forecast) | Sensitivity tooling for a credit committee between quarterly disclosures | Handoff Section 5 (project's strongest finding); Tab 5 |

*Deliberately excluded: enterprise data-platform claims (Kafka, SAS Model Manager, Microsoft
Fabric, etc.) — none of these were part of the actual build, and claiming familiarity with them
here would be the same credibility risk as citing capital-planning expertise outside this
project's scope.*

---

## 6. Row 5 — Mandatory Scope & Sourcing Disclaimer

Full-width text box, bottom of page. Font 8.5pt, `#5B6B79`, background `#FFFFFF`, border 1px
`#E0E6ED`.

> **Scope & Sourcing Disclaimer:** BIDV figures above are drawn from BIDV's H1 2026 interim
> consolidated financial statements and April 2026 AGM disclosures, as reported in Vietnamese
> financial and securities press current as of September 2026. Some figures (notably the
> end-2025 provision coverage base) vary across secondary sources — verify against BIDV's
> audited statement footnotes before presenting a precise figure in an interview setting.
> Portfolio figures are derived from a simulated retail-lending dataset (Home Credit, 307,511
> clients) under the same SBV regulatory framework BIDV operates under. **This is not a
> validated benchmark comparison** — different institution, different loan mix, different data
> source. This tab presents a methodology-transfer argument (what this framework can do),
> not a claim to have modeled BIDV's actual book.

---

## 7. Final Check

- [ ] All Row 1 values match the sourcing note — no unqualified "109%" or similar single-source
      figures presented as settled fact
- [ ] Department/division names in Row 3 either verified against a real source or left generic
- [ ] Row 4 (What This Demonstrates) contains only tools/techniques actually used in this
      project — no enterprise infrastructure claims
- [ ] Retail loan share card cites end-2025 (47.4%, BIDV's own AGM), not the stale Q3-2025 47.5%
- [ ] Disclaimer box present, prominent, and unedited from Section 6 above
- [ ] Base Tab 6 (self-contained, non-BIDV version) still exists unmodified as a separate page
- [ ] Before finalizing for an interview: pull BIDV's exact end-2025 PCR and total-NPL figures
      directly from its H1 2026 BCTC (financial statement) rather than relying solely on
      secondary press — this project's own history (Handoff Section 4) shows real bugs get
      caught exactly by this kind of double-check, not by trusting a first pass
