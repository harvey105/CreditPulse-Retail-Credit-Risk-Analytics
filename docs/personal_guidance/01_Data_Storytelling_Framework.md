# CreditPulse — Data Storytelling Deliverable: Task Framework

*Phase 4, Deliverable 1 of 3 — governs the script (Deliverable 2) and the eventual HTML slide deck (Deliverable 3).*

---

## 1. Objective

The Power BI dashboard (README §6) already **shows** what CreditPulse found. It does not, on its own, **argue** anything — a viewer has to click through six tabs and assemble the logic themselves. This deliverable exists to close that gap.

**Objective:** produce a self-contained, persuasive narrative — built *on top of* the dashboard, not a re-presentation of it — that walks a banking audience from "why should I care" to "here's exactly what to do next," using the dashboard's real findings as evidence, not as the structure. The dashboard is the proof; this deck is the argument.

**Definition of done:** a reviewer who has never opened Power BI can watch/read this deck once and correctly explain, unprompted: (1) why the portfolio's headline health metric is misleading on its own, (2) what the single most important insight in the project is and why it's counter-intuitive, (3) what the candidate is recommending and at what cost/scale, and (4) where the candidate deliberately stopped short of overclaiming.

---

## 2. Target Audiences

| Audience | What they're really evaluating | Which Act(s) land hardest for them |
| :--- | :--- | :--- |
| **DA Lead** (technical interviewer) | Is the methodology honest — leakage-free, out-of-fold, bug-aware? | Climax (§15 model build), Appendix (bugs, benchmarking) |
| **Head of Retail/Credit Risk Division** (business judgment) | Can this person prioritize and act, not just describe? | Complication → Resolution (the "so what" arc) |
| **CFO** (capital/provisioning/regulatory) | Does this person understand what moves capital, and where the boundary of the model's authority is? | Climax (PCR collapse, denominator mechanics), Resolution (sizing the ask honestly) |
| **Secondary: general recruiter / portfolio reviewer** (no banking background) | Can this person communicate a technical project to a non-specialist? | Hook — must fully onboard this reader in the first 5 slides before any SBV/DPD jargon appears |

The deck is written so that **all four audiences can sit in the same room** — the Hook is written for the recruiter, the Climax's model detail satisfies the DA Lead, the Resolution's sequencing satisfies the Head of Division, and the caveats threaded throughout satisfy the CFO. No audience-specific version is built; one script serves all four, in the order a real presentation would.

---

## 3. Expected Outcome — "Must-Achieve" Success Criteria

This is the bar Deliverable 2 (script) and Deliverable 3 (HTML deck) are graded against. Every box must be checkable before either is considered finished.

- [ ] **Structure:** Explicitly follows **Hook → Complication → Climax → Resolution** — not a Tab 1→6 recap with a different font.
- [ ] **Cold open:** Opens with a hook a non-banking reviewer understands in under 60 seconds, *before* any SBV/DPD/Nhóm terminology is introduced unexplained.
- [ ] **One clear villain:** The Complication act names a single structural problem in plain language (statutory classification is *lagging* by design) that everything downstream exists to solve — not a scattered list of "issues."
- [ ] **One clear climax:** The single strongest, most counter-intuitive finding (PCR collapses 194.23pp while NPL Ratio moves only 4.97pp) gets the most visual and narrative weight in the deck — it is not buried as one bullet among many.
- [ ] **External stakes:** The simulation is explicitly tied to a live, current, real disclosure (BIDV's Nhóm 3 book +168.3% in H1/2026) so the audience understands this isn't a closed-loop academic exercise.
- [ ] **Zero fabricated numbers:** Every figure on every slide traces to a value already verified in `Project_Handoff_Consolidated.md`, the README, or `_PBI_Interview_Prep_QA.md`. No new estimates are introduced for narrative convenience.
- [ ] **Every strong claim gets its own caveat, on the same slide:** overselling a finding to make the story cleaner is treated as a defect, not a style choice — a Credit Risk reviewer will test exactly the claims that *aren't* hedged.
- [ ] **Resolution is sized, not just stated:** the ask ends in a specific, bounded next step (a named pilot cohort, not "let's do more analysis").
- [ ] **Every diagram carries explanatory load:** concept maps / decision trees / quadrant charts are used where they clarify a mechanism (e.g., *why* PCR is more sensitive than NPL Ratio) — never as decoration.
- [ ] **Self-contained:** viewable start to finish with zero dependency on Power BI being open; dashboard screenshots are embedded directly where the story needs the underlying evidence.
- [ ] **Presentable length:** despite an unlimited slide count, the core walkthrough (Acts I–IV + Closing) targets ~15–20 minutes at a natural pace; anything purely defensive/backup lives in the Appendix and is skipped unless asked for.

---

## 4. Format & Deliverable Structure

| Stage | Deliverable | Format | Status |
| :--- | :--- | :--- | :--- |
| 1 | This framework | `.md` | ✅ This document |
| 2 | Full storytelling script — every slide's visual spec, on-screen text, and speaker narrative | `.md` | Next in this response |
| 3 | The actual slide deck, built from the approved script | Single self-contained `.html` file, published as an Artifact | Pending approval of Deliverable 2 |

**Structural spine (mandatory, all four acts present in this order):**

```mermaid
flowchart LR
    H["🎬 HOOK<br/>Context"] --> C["⚠️ COMPLICATION<br/>The Problem"] --> K["💥 CLIMAX<br/>The Insight"] --> R["✅ RESOLUTION<br/>The Action"]
    R -.->|"backup, on demand"| A["📎 APPENDIX<br/>Q&A Reserve"]
```

**Visual language required throughout** (all must appear at least once, used where they genuinely clarify something):
- **PBI-derived evidence:** the 7 dashboard screenshots already saved at `docs/screenshots/`, embedded directly where a slide needs the underlying proof.
- **Concept maps / decision trees / flowcharts:** for mechanisms and structures (the Nhóm 1–5 cliff, the WoE→model→score pipeline, the NPL-Ratio-vs-PCR denominator mechanic).
- **Summary / comparison tables:** for anything that's genuinely a side-by-side (model benchmarking, bug log, peer PCR context).
- **Text/callout boxes:** for disclaimers, honest scope boundaries, and single-stat "so what" moments.
- **Right-arrow (→) concluding-insight lines:** every slide ends with one bolded takeaway sentence, never left implicit.
- **Bold keywords:** load-bearing terms and numbers bolded in both on-screen text and speaker narrative.

**Visual identity:** reuses the CreditPulse Design System already locked in README §6.0 (Deep Navy `#0B2545`, Slate Blue `#2E5EAA`, Alert Red `#C9483C` for risk values only, the Nhóm 1→5 risk gradient) so the deck reads as one continuous product with the dashboard, not a separate artifact.

---

## 5. Content Guardrails

These are non-negotiable, carried over directly from README §7 and the interview prep file — a persuasive narrative is not license to loosen any of them:

1. **No new numbers.** If a figure isn't already verified in an existing project document, it does not appear on a slide — including "illustrative" placements on diagrams (e.g., quadrant-chart positioning), which must be labeled as qualitative judgment calls, not computed scores.
2. **Every mandatory disclaimer survives, verbatim where required** — the BIDV scope/sourcing caveat, the `PD_Score` calibration caveat, and the portfolio-composition-not-macro-forecast caveat are not permitted to be trimmed for narrative pacing.
3. **Claims vs. judgment calls are visually distinguished.** Anything that is the candidate's prioritization opinion (e.g., Quick Win vs. Strategy Bet placement) is explicitly labeled as such on-slide, matching the project's own stated principle: *"fabricating a formula for effort would be worse than admitting it's a judgment call."*
4. **Two different lenses are never conflated** — the Tab 2 (segment-level, historical) vs. Tab 4 (individual, forward-PD) tenure finding is preserved as two distinct, reconciled findings, never merged into one cleaner-sounding claim.
5. **The Resolution never promises an outcome it can't back.** The watchlist interception figures remain framed as "size of opportunity if outreach works," not a projected return.

---

## 6. Next Steps

Deliverable 2 (full script, structured slide-by-slide against this framework) follows immediately in this response. On approval, Deliverable 3 (the HTML deck) is built directly from the approved script and published as an Artifact.
