# CreditPulse — Data Storytelling Script (Deliverable 2 of 3)

*Governs the eventual HTML slide deck (Deliverable 3). Every number below traces to
`README.md`, `Project_Handoff_Consolidated.md`, or `_PBI_Interview_Prep_QA.md` — nothing here
is a new estimate. Structure: **Hook → Complication → Climax → Resolution**, per
`01_Data_Storytelling_Framework.md`.*

**Runtime target:** Acts 0–III + Closing ≈ 21 slides, ~17–18 minutes at natural pace (per-slide
timing noted). Appendix is unlimited-length backup, skipped unless asked for.

**How to read this script:** each slide has four parts — **Visual Spec** (what's built:
screenshot / diagram / table / callout, with Mermaid code where a diagram is needed),
**On-Screen Text** (what appears on the slide itself — short), **Speaker Narrative** (what gets
said out loud — this is the actual script, first person), and a bolded **→ Insight** line that
every slide ends on, per the framework's requirement that no slide leaves its takeaway implicit.

---

## Visual Identity Legend (applies to every slide — reference, not repeated per slide)

| Element | Color | Use |
|---|---|---|
| Background / headers | Deep Navy `#0B2545` | Section dividers, headers |
| Primary accent | Slate Blue `#2E5EAA` | Body accents, non-risk highlights |
| Risk values only | Alert Red `#C9483C` | NPL, downgrades, the Climax number |
| Secondary text | Slate Grey `#5B6B79` | Captions, footnotes, disclaimers |
| Canvas | `#F3F6FA` | Slide background |
| Debt-group gradient (Nhóm 1→5) | `#2E933C → #8FB93E → #F2A93C → #E4572E → #8B1E1E` | Any Group 1–5 visual |
| Judgment-call label | Amber outline, no fill | Anything that is opinion, not a measure (Quick Win/Strategy Bet, quadrant placement) |

---

# ACT 0 — HOOK (Context) · ~3 min

*Framework requirement: a non-banking reviewer must be fully onboarded here, before any
SBV/DPD/Nhóm terminology appears unexplained.*

## Slide 0 — Title

**Visual Spec:** Full Deep Navy background. Centered white title text. Tech-stack badges
(MySQL, Python, LightGBM, Power BI) in a single row at the bottom, matching README's badge row.

**On-Screen Text:**
> # CreditPulse
> ### An Early Warning System for Retail Credit Risk
> Built on **307,511 real loan clients** · Mapped to **Vietnam's SBV regulatory framework**
> Nguyễn Thanh Thảo

**Speaker Narrative:** *"Good [morning/afternoon]. I'm going to walk you through a project
called CreditPulse — an early warning system I built for retail credit risk, using a real
307,511-client lending dataset, mapped onto Vietnam's actual banking regulations. I'll keep this
to about 15 minutes, and I'll show you not just what I found, but exactly where I was careful
not to overclaim it."*

**→ Insight:** **This is a risk-detection story, not a dashboard tour — the dashboard is the proof, this is the argument.**

---

## Slide 1 — The Cold Open (The Hook)

**Visual Spec:** Minimal. One large rhetorical question, centered, white text on Navy. No
jargon, no numbers yet.

**On-Screen Text:**
> ### "What if your safest-looking number is the one lying to you?"

**Speaker Narrative:** *"Here's the question this whole project answers. Imagine you run a
lending business, and every month you check one number to know if you're safe: what
percentage of your loans are bad. That number looks great. It's been looking great for months.
**Here's the problem: that number can look perfectly healthy right up until the moment it
isn't** — because of how it's built, not because your risk actually went away. That gap — between
what a number looks like and what it's actually telling you — is what this entire project is
about."*

**→ Insight:** **A "healthy" headline number and a "healthy" portfolio are not always the same thing — the rest of this deck is about closing that gap.**

---

## Slide 2 — Plain-English Onboarding

**Visual Spec:** Simple horizontal concept diagram — a row of 5 boxes in the risk gradient
colors, unlabeled with jargon yet, captioned only in plain English.

```mermaid
flowchart LR
    A["🟢 Paying fine"] --> B["🟡 A little late"] --> C["🟠 Really late"] --> D["🔴 Very overdue"] --> E["⚫ Written off"]
```

**On-Screen Text:**
> Every loan a bank holds sits somewhere on a health spectrum — from **paying normally** to
> **written off as a loss**. Regulators require banks to sort every loan into one of these
> stages, and to set aside money (**provisioning**) in proportion to how bad it's gotten.
> **The later a bank catches a problem loan, the more expensive it becomes to cover.**

**Speaker Narrative:** *"Quick grounding, for anyone who isn't from banking: every loan a bank
holds gets sorted into a health stage, from paying-fine to written-off. Banks are required to
set aside money against each stage — the worse the stage, the more money. That's called
provisioning. The core idea I'll come back to again and again: **the earlier you catch a
problem, the cheaper it is to deal with.** Everything in this project is built around catching
problems earlier than the standard system does."*

**→ Insight:** **Risk isn't binary (good/bad loan) — it's a ladder, and where you catch a loan on that ladder determines the cost.**

---

## Slide 3 — Project Snapshot

**Visual Spec:** Simplified 3-node pipeline (full detail lives in Appendix B), plus a small
stat strip.

```mermaid
flowchart LR
    classDef sql fill:#E3F2FD,stroke:#1565C0,color:#0B2545;
    classDef ml fill:#F3E5F5,stroke:#7B1FA2,color:#4A148C;
    classDef bi fill:#ffe4e6,stroke:#C9483C,color:#7A1E17;
    A["SQL<br/>Data Warehouse"]:::sql --> B["Python / ML<br/>Risk Scoring"]:::ml --> C["Power BI<br/>Executive Dashboard"]:::bi
```

**On-Screen Text:**
> **307,511** clients · **~12.8M** loan-month observations tracked · **6-tab** executive dashboard
> Mapped to **SBV Circular 31/2024** (classification) & **Decree 86/2024** (provisioning)

**Speaker Narrative:** *"The project has three layers: a SQL data warehouse that tracks every
loan month by month, a Python model layer that scores risk, and a Power BI dashboard that turns
that into something a credit committee can actually use. It runs on **307,511 real clients** and
**roughly 12.8 million** individual loan-month observations — and everything is built against
Vietnam's real regulatory framework, not a generic risk score."*

**→ Insight:** **This isn't a toy dataset exercise — it's built end-to-end against the exact rules a Vietnamese bank operates under.**

---

# ACT I — COMPLICATION (The Problem) · ~4 min

*Framework requirement: one named villain in plain language — statutory classification is
lagging by design — not a scattered list of issues.*

## Slide 4 — The Villain

**Visual Spec:** The same 5-stage ladder from Slide 2, now labeled with real terminology, plus
a "you are only told here →" marker on stage 3.

```mermaid
flowchart LR
    classDef g1 fill:#2E933C,color:#fff; classDef g2 fill:#8FB93E,color:#fff;
    classDef g3 fill:#F2A93C,color:#fff; classDef g4 fill:#E4572E,color:#fff; classDef g5 fill:#8B1E1E,color:#fff;
    A["Nhóm 1<br/>Standard<br/>&lt;10 days overdue"]:::g1 --> B["Nhóm 2<br/>Special Mention<br/>10–90 days"]:::g2 --> C["Nhóm 3<br/>Substandard<br/>91–180 days ⚠️ STATUTORY ALERT FIRES HERE"]:::g3 --> D["Nhóm 4<br/>Doubtful<br/>181–360 days"]:::g4 --> E["Nhóm 5<br/>Loss<br/>&gt;360 days"]:::g5
```

**On-Screen Text:**
> **The Villain: Statutory classification is *lagging* — by design, not by flaw.**
> Under **Circular 31/2024/TT-NHNN**, a loan is only formally flagged once it's **91+ days
> overdue** (Nhóm 3 / Group 3). Everything before that is invisible to standard reporting.

**Speaker Narrative:** *"Here's the structural problem this whole project exists to solve.
Vietnam's regulation — **Circular 31/2024** — is clear and sensible, but it's a **lagging**
system by design: a loan officially becomes a 'problem' only once it's **91 days or more
overdue**. That's not a bug in the regulation — it's how classification systems work everywhere.
But it means that by the time a loan shows up as a statutory problem, **three months of warning
signs already happened and nobody was required to look at them.** That's the gap this project is
built to close."*

**→ Insight:** **The regulation tells you a loan is sick after it's already been sick for three months — the opportunity is everything that happens before that point.**

---

## Slide 5 — Tab 1: The Healthy-Looking Baseline

**Visual Spec:** Embed `docs/screenshots/tab1_portfolio_overview.png` (Tab 1: Portfolio
Overview), large, left side. Right side: 3 headline stats pulled straight from the tab.

**On-Screen Text:**
> | Metric | Value |
> |---|---|
> | NPL Ratio | **0.54%** |
> | Provision Coverage (PCR) | **235.24%** |
> | Total Exposure | **VND 184.21bn** (307,511 clients) |
>
> ⚠️ **Caveat, same slide:** this sits well below the **2–5%** typical retail benchmark — a
> labeled dataset artifact (loan seasoning / right-censoring), **not proof of superior
> underwriting.**

**Speaker Narrative:** *"This is where the dashboard starts — Tab 1, Portfolio Overview. On the
surface, this book looks extremely healthy: **0.54% NPL ratio**, well under the typical **2 to
5%** retail benchmark, and a **235% coverage ratio** — meaning, for every dollar of bad debt,
there's more than two dollars set aside. If I stopped here, the story would be 'this portfolio is
in great shape.' I'm not going to stop here — and I want to be upfront about why: this low NPL
number is most likely a **dataset artifact**, from older loan vintages that already resolved
before the observation window closed. I say that on the record because a credit risk reviewer
will ask, and I'd rather answer it before it's asked."*

**→ Insight:** **A snapshot that looks safe and a portfolio that is safe are not the same claim — and mistaking one for the other is exactly the trap Act I is about.**

---

## Slide 6 — Why a Snapshot Lies (Decision Tree)

**Visual Spec:** Decision-tree diagram contrasting the two ways to read Tab 1.

```mermaid
flowchart TD
    A["You see: NPL Ratio = 0.54%"] --> B{"Do you stop here?"}
    B -->|"Yes"| C["❌ Conclusion: 'book is safe'<br/>— but this is a lagging, stock-based measure"]
    B -->|"No — ask how loans are MOVING"| D["✅ Check the Migration Matrix (Tab 3)<br/>and the Stress Test (Tab 5)"]
    D --> E["Real answer: coverage looks strong on paper<br/>but is fragile under even a small shock"]
```

**On-Screen Text:**
> A **stock** measure (NPL Ratio today) tells you where things stand. A **flow** measure
> (how loans are moving) tells you where things are headed. **Tab 1 only gives you the stock.**

**Speaker Narrative:** *"The reason I don't stop at Tab 1 comes down to one distinction:
**stock versus flow.** NPL Ratio is a stock measure — a photo of where things stand right now.
It says nothing about which direction things are moving. To know that, you need a flow measure —
how loans are actually transitioning month to month. That's what the rest of this dashboard is
built to answer, and it's why a reviewer who only reads Tab 1 walks away with the wrong
conclusion."*

**→ Insight:** **Never trust a photo to tell you about motion — you need the video, which is exactly what Tab 3's migration matrix provides.**

---

## Slide 7 — The Regulatory Cliff

**Visual Spec:** Bar/step chart showing the Decree 86/2024 provisioning ladder as an actual
cliff — flat, flat, then a jump.

```mermaid
flowchart LR
    classDef cliff fill:#F3F6FA,stroke:#5B6B79;
    A["Nhóm 1<br/>0% provision"]:::cliff --> B["Nhóm 2<br/>5% provision"]:::cliff --> C["Nhóm 3<br/>⚡ 20% provision<br/>THE CLIFF"]:::cliff --> D["Nhóm 4<br/>50% provision"]:::cliff --> E["Nhóm 5<br/>100% provision"]:::cliff
```

**On-Screen Text:**
> **Decree 86/2024/NĐ-CP specific provisioning:** Nhóm 1: **0%** → Nhóm 2: **5%** → Nhóm 3: **20%**
> → Nhóm 4: **50%** → Nhóm 5: **100%** (plus a flat **0.75%** general buffer, Nhóm 1–4)
> **The jump from Nhóm 2 to Nhóm 3 is the single most expensive step on this ladder.**

**Speaker Narrative:** *"Here's why the lag in Slide 4 actually costs money. Under **Decree
86/2024**, provisioning goes 0%, 5%, **then jumps to 20%** the moment a loan crosses into Nhóm 3
— that's a four-times jump in one step, and it's also exactly the point where statutory
reporting first notices the loan. So the system is structured so that the first moment you're
*required* to act is also the most expensive moment to act. **Catching a loan one stage earlier —
while it's still Nhóm 1 or 2 — is the entire economic case for an early warning system.**"*

**→ Insight:** **The cliff and the blind spot sit at exactly the same place — which is precisely the opportunity CreditPulse's EWS is built to capture.**

---

# ACT II — CLIMAX (The Insight) · ~7–8 min — heaviest section

*Framework requirement: the single strongest, most counter-intuitive finding gets the most
visual and narrative weight. Everything in Act I built toward this.*

## Slide 8 — From Snapshot to Motion

**Visual Spec:** Embed `docs/screenshots/tab3_npl_migration.png` (Tab 3: NPL Migration).
Callout box highlighting the migration matrix as a table, not a chart.

**On-Screen Text:**
> **12.8 million** loan-month transitions tracked · **Downgrade Rate: 0.46%** · **Upgrade Rate:
> 0.31%**
> The Migration Matrix is a **table on purpose** — every cell (e.g., Nhóm 3 → Nhóm 4: **5,183
> loans**) is a checkable number a credit committee can act on, not a smoothed visual.

**Speaker Narrative:** *"This is Tab 3 — the first flow measure. Instead of asking 'what % of
loans are bad right now,' it asks 'how did every single loan move, month over month, across
**12.8 million** observed transitions.' I built this as a table, deliberately — a chart would
average away the exact cell-level detail — like **5,183 loans** moving from Nhóm 3 to Nhóm 4 in
a given month — that a real credit committee actually reviews."*

**→ Insight:** **Once you can see loans moving, not just sitting, you can start asking who's about to move next — which is exactly where Tab 4 picks up.**

---

## Slide 9 — Where Risk Concentrates

**Visual Spec:** Embed `docs/screenshots/tab2_risk_segmentation.png` (Tab 2: Risk
Segmentation). Side callout box labeled "Two lenses — kept separate."

**On-Screen Text:**
> **The Tenure Paradox:** clients with **7+ years employment** carry the **highest** NPL rate in
> the portfolio (**0.68%**, a **1.64×** multiplier over the safest 1–3yr band) — the opposite of
> standard underwriting assumptions.
> **Income tier:** cleanly monotonic — Q1 (<112.5K) at **0.63%** down to Q4 (>202.5K) at **0.44%**.
> ✅ **This finding was stress-tested**: it held (and strengthened) across a rescale from a 15%
> sample to the full 307,511-client population — ruling out sample noise.

**Speaker Narrative:** *"Tab 2 found something genuinely counter-intuitive: the **safest-looking**
segment by conventional wisdom — clients with 7 or more years of job tenure — actually has the
**highest** default rate in the entire portfolio, one-point-six-four times higher than the
supposedly riskier 1-to-3-year group. I want to flag something about *how* I know this isn't
noise: I originally built this project on a 15% sample, then rescaled to the full 307,511
clients — and this finding didn't just survive that rescale, it got **stronger**. That's the bar
I hold every finding to before I call it real."*

**→ Insight:** **The riskiest-looking segment and the actually-riskiest segment can be exact opposites — which is why a scorecard audit, not intuition, has to settle this.**

---

## Slide 10 — Seeing It Before Statutory Reporting Does

**Visual Spec:** Embed `docs/screenshots/tab4_ews_watchlist.png` (Tab 4: EWS Watchlist).

**On-Screen Text:**
> **30,585 clients** — currently **Nhóm 1–2, fully "healthy" under Circular 31/2024** — flagged
> in the **top PD decile**. **VND 13.72bn** exposure (**7.45%** of total book).
> ⚠️ **Caveat, same slide:** `PD_Score` is a **ranking tool, not a calibrated probability** —
> "top decile" means relatively riskiest, never "will default."

**Speaker Narrative:** *"This is the payoff of Act I's problem statement. Every one of these
**30,585 clients** reports as completely healthy under official classification today — that's
the entire point. A system that only reacts at Nhóm 3 would miss all of them, by design. A
ranking model that scores currently-performing clients is the only way to see this population
*before* it becomes a statutory problem. One honest caveat I want on the same slide as the claim:
this score is a ranking, not a probability — I'm not telling you these 30,585 people will
default, only that they rank highest-risk among people who currently look fine."*

**→ Insight:** **30,585 people who look fine on paper are exactly the population a lagging system is structurally blind to — and now we can see them anyway.**

---

## Slide 11 — ★ THE CLIMAX ★ — The Number That Should Worry You

**Visual Spec:** This is the single most visually dominant slide in the deck — full-bleed, Alert
Red `#C9483C` numbers on Deep Navy. Embed `docs/screenshots/tab5_stress_testing.png` (Tab 5:
Stress Testing) alongside two giant stat callouts, side by side, deliberately mismatched in
size to make the contrast visceral.

**On-Screen Text:**
> ### A 5% migration shock to currently-performing loans:
>
> | | Moves this much |
> |---|---:|
> | NPL Ratio (the number everyone watches) | 0.54% → 5.51% *(**+4.97pp**)* |
> | **Provision Coverage Ratio** *(the number that actually protects you)* | 235.24% → 41.01% *(**−194.23pp**)* |
>
> **The metric everyone watches barely moves. The metric that actually matters collapses.**

**Speaker Narrative:** *"Here's the single most important finding in this entire project. I
simulated a modest shock — just **5%** of currently-performing loans migrating to Nhóm 3 — and
looked at what happens to two numbers. NPL Ratio, the number most people watch, moves from
**0.54% to 5.51%** — up **about 5 points.** Concerning, but not alarming. Provision Coverage
Ratio, the number that tells you how protected you actually are, goes from **235% down to 41%**
— a **194-percentage-point collapse.** Same event. Two completely different stories, depending
on which number you're watching. **If you were only watching NPL Ratio, you would have missed
this entirely.**"*

**→ Insight:** **The number that looks scariest to watch (NPL Ratio) is actually the slowest, most reassuring gauge on the dashboard — the number that quietly collapses is the one nobody's trained to watch.**

---

## Slide 12 — The Mechanism (Why This Happens)

**Visual Spec:** Concept-map diagram explaining the denominator mechanic — this is the slide
that "carries explanatory load," per the framework's non-negotiable requirement.

```mermaid
flowchart TD
    subgraph NPL["NPL Ratio"]
    N1["Numerator: NPL Exposure<br/>grows under shock"] 
    N2["Denominator: TOTAL Exposure<br/>184.21bn — huge, barely moves"]
    N1 -.->|"small ratio change"| N3["Result: 0.54% → 5.51%<br/>looks manageable"]
    end
    subgraph PCR["Provision Coverage Ratio"]
    P1["Numerator: Total Provisioning<br/>2.33bn → 4.16bn — modest rise"]
    P2["Denominator: NPL Exposure only<br/>990.94M — TINY, grows ~10× under shock"]
    P1 -.->|"huge ratio change"| P3["Result: 235.24% → 41.01%<br/>collapses"]
    end
```

**On-Screen Text:**
> **Same event, two denominators of wildly different size.**
> NPL Ratio's denominator (**Total Exposure, 184.21bn**) is huge and stable.
> PCR's denominator (**NPL Exposure, only 990.94M** at baseline) is tiny and grows **~10×** under
> the same shock.
> **A tiny denominator makes a ratio hypersensitive — that's not a flaw in the math, it's exactly what makes PCR the better early-warning gauge.**

**Speaker Narrative:** *"Why does this happen? It's mechanical, not mysterious. NPL Ratio's
denominator is Total Exposure — **184.21 billion VND** — a huge, stable base that barely moves
no matter what shock you apply. PCR's denominator is NPL Exposure specifically, which starts
tiny — under a billion — and grows roughly tenfold under the same shock. **A small denominator
makes a ratio far more sensitive to the same underlying event.** That's not a weakness of PCR —
it's exactly why it's the better early-warning signal. If I'm advising a capital planning
conversation, I'm telling them to watch PCR, not NPL Ratio, for early signs of stress."*

**→ Insight:** **Understanding *why* a metric moves the way it does is what separates a real analytical finding from a coincidence — this is the difference between reporting a number and explaining a mechanism.**

---

## Slide 13 — Model Rigor (For the Technical Reviewer)

**Visual Spec:** Two-column comparison table + a bordered caveat callout box.

**On-Screen Text:**
> | Model | ROC-AUC | Role |
> |---|---:|---|
> | Logistic Scorecard (WoE-binned, 5 features) | **0.6131** | **Production** — credit-committee explainable |
> | LightGBM Challenger | **0.6501** | Benchmark only — not the production choice |
>
> ⚠️ **Calibration caveat, verbatim:** `PD_Score` is trained with `class_weight='balanced'` —
> average score ~0.47 against a true ~8% base rate. **Valid for ranking only, never as a literal
> probability.**
> Scored **out-of-fold** via `cross_val_predict` — no client is scored by a model that saw their
> own row in training.

**Speaker Narrative:** *"For anyone evaluating the technical build: the production model is a
**logistic scorecard**, deliberately simpler than the LightGBM challenger, because it's
explainable to a credit committee — an AUC of **0.61** on a restricted 5-variable scorecard is a
realistic, defensible number; materially higher AUCs on this kind of dataset are usually a
symptom of leakage, not skill. LightGBM scores higher at **0.65** but stays a benchmark, not the
production model — that trade-off, explainability over raw lift, is itself a deliberate design
choice. And every score is generated **out-of-fold** — meaning no client was ever scored by a
model that had already seen their own data during training."*

**→ Insight:** **A 0.61 AUC that's honestly out-of-fold is worth more than a 0.90 AUC that's secretly leaked — the discipline behind the number matters as much as the number.**

---

## Slide 14 — External Stakes: This Isn't Just a Dataset Exercise

**Visual Spec:** Split slide — left: BIDV logo-free text callout with real disclosure figures;
right: small inset of the same Group 3 growth curve shape from Tab 5's mechanism (visual
echo — same shape, different institution).

**On-Screen Text:**
> **BIDV's own H1/2026 disclosures** (April 2026 AGM / interim financials):
> - Nhóm 3 (substandard) debt: **+168.3%** in six months (VND 4.47bn → 12.00bn)
> - Nhóm 5 (loss) debt: only **+2.3%** over the same period
> → **Deterioration is concentrated in *newly migrating* debt — precisely the population an EWS
> system is built to catch.**
> ⚠️ *Not a benchmark — a live, real-money version of the same mechanism. See Slide 17.*

**Speaker Narrative:** *"I want to close this section by showing this isn't a closed-loop
academic exercise. This is BIDV — a real Vietnamese state-owned bank — in its own H1 2026
disclosures: Nhóm 3 debt grew **168%** in six months, while Nhóm 5 grew only **2.3%**. That
means the pressure is concentrated in **newly migrating** debt — exactly the population this
project's early warning system is designed to flag while it's still healthy. I'll be very
precise about what I'm claiming here in a moment — but the shape of the problem is real, current,
and it's happening at one of the country's largest banks right now."*

**→ Insight:** **The mechanism in Slide 11 isn't hypothetical — a live version of it is visible in BIDV's own disclosed numbers today.**

---

# ACT III — RESOLUTION (The Action) · ~4 min

*Framework requirement: the ask ends in a specific, bounded next step — not "let's do more
analysis."*

## Slide 15 — Three Actions, Sequenced

**Visual Spec:** Embed `docs/screenshots/tab6_recommendations.png` (Tab 6A: Recommendations).
Impact-vs-Effort quadrant reproduced with an explicit amber "JUDGMENT CALL, NOT A DAX MEASURE"
label.

**On-Screen Text:**
> | Action | Type *(judgment call — not computed)* |
> |---|---|
> | EWS-driven proactive outreach | 🟢 **Quick Win** |
> | Tenure scorecard audit | 🟢 **Quick Win** |
> | Product-differentiated monitoring | 🔵 **Strategy Bet** |
>
> **"Fabricating a formula for 'effort' would be worse than admitting it's a judgment call."**

**Speaker Narrative:** *"Everything found across the last two acts becomes three concrete
actions. I sequenced them by impact versus effort — outreach to the watchlist and a scorecard
audit are **Quick Wins**, they use data we already have. Product-differentiated monitoring —
treating POS_CASH and credit cards differently, since POS_CASH degrades **1.8 times** faster —
is a **Strategy Bet**, it needs rebuilt workflows, higher effort, bigger structural payoff. I
want to be direct about something: that Quick Win/Strategy Bet placement is **my judgment call**,
not a formula. I could have invented a fake 'effort score' to make it look more rigorous — I
didn't, because that would be a worse kind of dishonesty than just labeling it as opinion."*

**→ Insight:** **A good recommendation and an honest one aren't in tension — labeling a judgment call as a judgment call is what makes the rest of the recommendation trustworthy.**

---

## Slide 16 — Sizing the Ask

**Visual Spec:** Illustrative table (labeled as such) + bounded-pilot callout box.

**On-Screen Text:**
> | Interception Rate | Provisioning Avoided *(illustrative arithmetic)* |
> |---:|---:|
> | 25% | VND 686,090,897 |
> | 50% | VND 1,372,181,794 |
> | 75% | VND 2,058,272,691 |
> | 100% | VND 2,744,363,588 |
>
> **This answers "how big is the opportunity if outreach works" — not "how much will actually be
> saved."** Real intervention effectiveness hasn't been measured yet.
> → **The Ask:** a bounded pilot on the **501 Nhóm 2 watchlist clients** — highest urgency,
> easiest to track — before any number here is used to size a budget line.

**Speaker Narrative:** *"Here's how I'd size this for a skeptical stakeholder. This table shows
what's avoidable in provisioning if outreach fully works — up to **2.74 billion VND**. I want to
be precise about what this number is: it's **illustrative arithmetic** on a verified exposure
figure, not a measured success rate, because we haven't run outreach yet. So the ask isn't 'roll
this out bank-wide.' The ask is a **bounded pilot** — start with the **501 clients** already in
Nhóm 2, the highest-urgency, easiest-to-track slice of the watchlist — track real outcomes, and
let *that* data replace this illustrative table before anyone commits a budget line against it."*

**→ Insight:** **A number attached to a pilot is a credible ask; the same number attached to a full rollout is a promise this project can't back — the ask has to match the evidence.**

---

## Slide 17 — The BIDV Extension: Pilot, Not Rollout

**Visual Spec:** Embed `docs/screenshots/tab6_bidv_alignment.png` (Tab 6B: BIDV Strategic
Alignment). Mandatory disclaimer reproduced **verbatim** in a bordered box — framework requires
this survive untrimmed.

**On-Screen Text:**
> ⚠️ **Scope & Sourcing (verbatim, mandatory):** *"BIDV figures are drawn from H1/2026 interim
> financials and the April 2026 AGM disclosures (Vietnamese financial press, as of Sep 2026). The
> PCR base varies by source (99.9%–109%) — confirm the exact figure against BIDV's audited
> financial report before citing precisely. Portfolio figures throughout this tab are the
> simulated Home Credit dataset (307,511 clients) run under the same SBV framework — this is not
> a validated benchmark comparison, only a methodology-transfer demonstration."*
>
> **The pitch:** apply the same PD-ranking method to a slice of BIDV's real portfolio, track
> against a control group, let *measured* results — not this project's numbers — justify scale.

**Speaker Narrative:** *"Extending this to BIDV specifically: I'm not claiming BIDV should
adopt my numbers. I'm claiming the **method** — flag currently-performing clients before
statutory reporting catches them — maps directly onto a deterioration pattern BIDV is disclosing
right now. The honest version of this pitch is a small pilot on a slice of BIDV's real
portfolio, with a control group, and letting *their* measured results decide whether to scale it
— never a claim that my simulation already proves it works on their book."*

**→ Insight:** **A methodology credential, stated exactly as far as the evidence supports and no further, is a stronger pitch than an inflated one — because it survives the first follow-up question.**

---

## Slide 18 — What This Deliberately Does NOT Claim

**Visual Spec:** Four-quadrant boundary map — each quadrant is a caveat, framed as a strength
("I checked this, on purpose"), not an apology.

```mermaid
flowchart TD
    subgraph B["Boundaries — Stated On Purpose"]
    direction LR
    X1["Stress Test = portfolio-composition shock<br/>NOT a macro/interest-rate forecast<br/>(no calendar bridge to real dates in this dataset)"]
    X2["PD_Score = ranking tool<br/>NOT a calibrated probability<br/>(class_weight='balanced')"]
    X3["Tab 6B (BIDV) = methodology transfer<br/>NOT a validated benchmark<br/>(different institution, different book)"]
    X4["Tab 2 vs Tab 4 tenure findings<br/>are TWO DISTINCT lenses<br/>(historical segment vs. individual forward PD)<br/>— never merged into one claim"]
    end
```

**On-Screen Text:**
> Four boundaries, stated on the record, not discovered under questioning:
> 1. **Stress test ≠ macro forecast**
> 2. **PD_Score ≠ calibrated probability**
> 3. **BIDV tab ≠ validated benchmark**
> 4. **Tenure paradox (Tab 2) ≠ EWS tenure skew (Tab 4)** — two different lenses, never merged

**Speaker Narrative:** *"Before I close, I want to put four boundaries on the table myself,
rather than wait for a reviewer to find them. The stress test models a composition shock, not a
macro forecast — this dataset has no real calendar to anchor an interest-rate scenario to. PD
score ranks risk, it doesn't quote a probability. The BIDV tab demonstrates a method, it doesn't
benchmark BIDV's numbers against mine. And two tenure findings — one from Tab 2, one from Tab 4 —
look similar but measure genuinely different things, and I kept them separate rather than
merging them into one cleaner-sounding claim. **Every one of these is a place I could have made
the story sound bigger, and chose not to.**"*

**→ Insight:** **Knowing exactly where your evidence stops is the same skill as knowing what your evidence shows — a reviewer who tests these boundaries will find they already hold.**

---

# CLOSING · ~2 min

## Slide 19 — Recap: The Four Questions

**Visual Spec:** Simple 4-row checklist, presented as answered — mirrors the framework's own
"Definition of Done" so the closing structurally proves its own success criteria.

**On-Screen Text:**
> | Question | Answer, in one line |
> |---|---|
> | Why is the headline health metric misleading alone? | **It's a stock measure hiding a flow problem — right-censoring makes 0.54% look safer than it is.** |
> | What's the single most important insight? | **PCR collapses 194.23pp while NPL Ratio moves only 4.97pp — same event, opposite visibility.** |
> | What's the recommendation, at what scale? | **A bounded pilot on 501 Nhóm 2 watchlist clients — not a bank-wide rollout.** |
> | Where did the candidate stop short of overclaiming? | **Four explicit boundaries — macro-forecast, PD calibration, BIDV benchmark, tenure-lens conflation.** |

**Speaker Narrative:** *"To bring it together: the headline number looked safe because it's a
stock measure hiding a flow problem. The single biggest insight is that the metric everyone
watches barely moves while the metric that actually protects the bank collapses. The
recommendation is sized to a pilot, not a rollout. And throughout, I've tried to be as clear
about where this project's evidence **stops** as where it's strong. That's the whole story."*

**→ Insight:** **This project's real deliverable isn't a dashboard — it's a demonstrated habit of finding a real signal and then being precise about exactly how far it goes.**

---

## Slide 20 — Thank You

**Visual Spec:** Deep Navy background, centered, matches Slide 0.

**On-Screen Text:**
> ### Thank you.
> **Nguyễn Thanh Thảo** · thaontt.data@gmail.com · github.com/harvey105
> Full dashboard, code, and documentation available on request.

**Speaker Narrative:** *"Thank you — happy to go deeper into any part of this, whether that's
the SQL build, the model benchmarking, or the BIDV sourcing. I also have a full backup appendix
if anyone wants to go further into the bug log or the architecture."*

**→ Insight:** *(none — closing slide)*

---

# APPENDIX — Backup / Q&A Reserve

*Skipped in the core walkthrough; used on demand if a specific question calls for it.*

## Appendix A — Full Bug Log (9 defects, rescale 15%→100%)

| # | Bug | Root Cause | Fix |
|:-:|---|---|---|
| 1 | `current_debt_group` grain bug | Fixed `-1` month cutoff defaulted closed loans to Nhóm 1 by omission | Used each loan's own latest month; excluded `Completed` loans |
| 2 | WoE target leakage | WoE bins computed on full dataset pre-split | Refit strictly on training split only |
| 3 | In-sample PD scoring | Model trained and scored on same 100% of data | `cross_val_predict` for honest out-of-fold scores |
| 4 | NPL Ratio tautology (Tab 1) | Per-group rows showed meaningless 100% | Replaced with `% of Total Book` |
| 5 | DAX BLANK() bug (Tab 3) | Downgrade Rate inflated **~16×** — DAX treats `BLANK()` as `0` | Added `NOT ISBLANK()` guards |
| 6 | Watchlist Count bug (Tab 4) | Generic `DISTINCTCOUNT` showed full Group 1 population | Dedicated measure hardcoding `EWS_Flag = 1` |
| 7 | Coverage Erosion = 0.00pp (Tab 6) | Depended on disconnected What-If parameter | Hardcoded fixed 5% reference shock, independent of Tab 5 slicer |
| 8 | Ingestion column-order bug | Native CSV column order misaligned `SK_DPD`/`NAME_CONTRACT_STATUS` | Explicit column list in every `LOAD DATA` |
| 9 | `vw_loan_monthly_status` export hang | Window functions recomputed live on ~13.8M-row unmaterialized view | `CREATE TABLE ... AS SELECT` + `SELECT ... INTO OUTFILE` |

**→ Insight:** **Nine real bugs, found and documented rather than hidden, is the actual engineering signal — not a claim of zero bugs.**

---

## Appendix B — Full Architecture

```mermaid
graph TD
    classDef phase fill:#0B2545,stroke:#2E5EAA,color:#ffffff;
    classDef data fill:#E3F2FD,stroke:#1565C0,color:#0B2545;
    classDef process fill:#E8F5E9,stroke:#2E7D32,color:#1B5E20;
    classDef model fill:#F3E5F5,stroke:#7B1FA2,color:#4A148C;
    classDef reg fill:#FFF3E0,stroke:#E65100,color:#8B4B00;
    classDef bi fill:#ffe4e6,stroke:#C9483C,color:#7A1E17;
    RAW[("8 Raw Kaggle CSVs<br/>307,511 clients · ~13.8M loan-months")]:::data --> ETL["Bulk LOAD DATA<br/>explicit column order"]:::process --> STAR["Star Schema"]:::process --> SBV["Circular 31/2024 Mapping"]:::reg --> WIN["Window Functions<br/>LAG() · ROWS BETWEEN"]:::process --> VIEWS[("vw_loan_monthly_status (13.8M)<br/>vw_client_risk_features (307,511)")]:::data
    VIEWS --> WOE["WoE + IV"]:::process --> LOGIT["Logistic Scorecard<br/>AUC 0.6131"]:::model
    WOE --> LGBM["LightGBM<br/>AUC 0.6501"]:::model
    LOGIT & LGBM --> OOF["Out-of-Fold Scoring"]:::process --> DECREE["Decree 86 Provisioning"]:::reg --> EWS["EWS Watchlist"]:::model --> DAX["DAX Measures"]:::process --> TABS["6-Tab Report"]:::bi
```

**Tech stack rationale:** MySQL 8.0+ (window functions/recursive CTEs unavailable in 5.7) →
Python/pandas/scikit-learn/LightGBM (WoE, out-of-fold scoring, Decree 86 translation) → Power BI
(scenario-driven DAX reporting with a stress-test slicer).

**→ Insight:** **Every layer of this stack was chosen because the layer below it couldn't do the job — not because it's the trendiest tool.**

---

## Appendix C — Model Benchmarking Deep Dive

| Feature | Information Value | Verdict |
|---|---:|---|
| `DAYS_EMPLOYED` | **0.0991** | Strongest predictor — kept |
| `late_payments_last_12m` | 0.0481 | ~1.7× more predictive than lifetime count — kept |
| `max_delay_days` | 0.0363 | Kept |
| `total_late_payments` | 0.0283 | Kept (weaker, lifetime signal) |
| `AMT_INCOME_TOTAL` | 0.0095 | Below 0.02 floor — **dropped** |

**Logistic coefficients (WoE-transformed):** `DAYS_EMPLOYED_WOE` −0.9973 (longer tenure → lower
risk) · `max_delay_days_WOE` −0.8914 · `AMT_CREDIT_WOE` −0.8841 · `late_payments_last_12m_WOE`
−0.7854 · `total_late_payments_WOE` **+0.2623** (counter-signed due to multicollinearity —
production scorecards stay parsimonious for exactly this reason).

**LightGBM re-ranking:** `total_installments` — dropped from the linear scorecard (IV 0.0062) —
surfaces as the **2nd most important feature globally** in LightGBM (importance 290, behind only
`AMT_CREDIT` at 351), because tree splits capture the non-linear, U-shaped relationship a linear
model can't express without manual interaction terms.

**→ Insight:** **A feature can be statistically weak in a linear model and strong in a tree model at the same time — that's not a contradiction, it's the model detecting a different shape of relationship.**

---

## Appendix D — BIDV Sourcing & Peer PCR Context

- BIDV Nhóm 3 growth: VND 4.47bn → 12.00bn (**+168.3%**), H1/2026
- BIDV Nhóm 5 growth: **+2.3%**, same period
- BIDV PCR: fell to **~76%** by 30 Jun 2026; end-2025 base **disputed across sources (99.9%–109%)**
- Peer PCR (same period, press-reported): Vietcombank ~279%, VietinBank ~134%
- BIDV retail loan share: **47.4%** of total book, end-2025 (BIDV's own April 2026 AGM disclosure)

⚠️ All figures sourced from Vietnamese financial press/AGM disclosures as of Sep 2026 — **not
independently audited by this project.** Confirm precise figures against BIDV's own financial
statements before quoting in a high-stakes setting.

**→ Insight:** **A lower PCR than peers isn't automatically worse-positioned — BIDV's own Group 3/Group 5 split suggests newly-forming, potentially more recoverable debt, not legacy write-off risk — which is exactly the kind of nuance a headline ratio alone would miss.**

---

## Appendix E — Full Methodological Caveats (README §7)

1. Home Credit is a **proxy dataset** — not real BIDV/VietinBank client data.
2. All dates are **relative offsets**, no real calendar — Stress Test is a composition shock,
   not a macro-rate forecast.
3. **0.54% NPL is right-censoring/seasoning**, not proof of superior underwriting.
4. `PD_Score` is **ranking-only**, never a literal probability.
5. `bureau.csv`/`bureau_balance.csv` were in the MVP sample but **excluded from the final
   full-scale feature view**.
6. Tab 2 (segment-level) and Tab 4 (individual forward-PD) tenure findings are **two different
   lenses**, never conflated.
7. Tab 6B (BIDV) is **methodology transfer, not a validated benchmark**.

**→ Insight:** **Every caveat here was written into the project before anyone asked for it — that's the difference between a disclosed scoping decision and a discovered gap.**

---

## Appendix F — Reconciling the Two Tenure Findings

```mermaid
flowchart LR
    A["Tab 2: Segment-level, historical<br/>'Of clients who ARE 7+yr tenure,<br/>what % realized NPL?'<br/>Answer: 0.68% — highest of 4 bands"] 
    B["Tab 4: Individual, forward-looking<br/>'Of ALL clients, who does the model<br/>currently think is highest-risk?'<br/>Answer: skews toward 1–3yr tenure"]
    A -.->|"different question, not a contradiction"| B
```

**→ Insight:** **"Riskiest segment on average" and "highest individual risk score right now" are different questions — a good analyst keeps them separate even when a merged answer would sound cleaner.**

---

## Appendix G — Product Signal Divergence (Tab 3)

| Measure | POS_CASH | Credit Card | What it means |
|---|---:|---:|---|
| Downgrade Rate | **0.53%** | 0.29% | POS_CASH degrades **1.8×** more *often* |
| Rolling 6-Month Severity | Lower for most of history | **Higher** for most of history | Credit cards carry a **longer tail of milder, persistent** delinquency |

**→ Insight:** **Frequency and depth of delinquency are different failure patterns — POS_CASH needs fast, frequency-triggered escalation; credit cards need chronic balance management, not hard collections.**

---

## Appendix H — Reproducibility Quick Reference

`git clone` → MySQL 8.0+ (`SET GLOBAL local_infile = 1`) → `da_portfolio_pro1.sql` → Python 3.10+
(`pip install pandas numpy scikit-learn lightgbm optbinning`) → run notebooks in order
(`phase0_step0.2.ipynb` → `phase1_step1.1.ipynb` → `phase2.ipynb`) → open
`report/powerbi/phase3_dashboard.pbix`, refresh sources. Non-interactive fallback: `pbi_dashboard.pdf`
and `docs/screenshots/`.

---

# Self-Audit Against the Framework's "Must-Achieve" Checklist

| Criterion (from `01_Data_Storytelling_Framework.md` §3) | Where satisfied |
|---|---|
| Hook → Complication → Climax → Resolution structure | Act 0 / Act I / Act II / Act III headers, explicit |
| Cold open, non-banking reviewer, <60s, no unexplained jargon | Slides 1–2 |
| One clear villain, plain language | Slide 4 |
| One clear climax, most visual/narrative weight | Slide 11 (largest, reddest, most dominant slide in the deck) |
| External stakes, live disclosure | Slide 14 |
| Zero fabricated numbers | Every figure traces to README / Handoff / Interview Prep — see inline sourcing |
| Every strong claim gets its own caveat, same slide | Slides 5, 10, 13, 17 each pair claim + caveat in one slide |
| Resolution sized, not just stated | Slide 16 (501-client bounded pilot, named) |
| Every diagram carries explanatory load | Slide 12 (denominator mechanic) is the clearest example — never decorative |
| Self-contained, screenshots embedded | All 7 screenshots embedded at the point of evidence |
| ~15–20 min core length | 21 core slides, ~17–18 min at stated pace |

---

**Next step (per framework §6):** on your approval of this script, Deliverable 3 — the actual
HTML slide deck, published as an Artifact — gets built directly from what's above. Flag anything
you want re-sequenced, cut, or expanded before I move to that build.
