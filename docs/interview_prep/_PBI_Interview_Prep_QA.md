# CreditPulse Interview Prep — 45 Q&A Pairs

For a Data Analyst Intern/Fresher application, Vietnamese SOCB (BIDV primary, VietinBank
secondary). 15 questions each for three interviewer personas — **DA Lead**, **Head of
Division**, **CFO** — split Easy/Medium/Hard. Every answer is grounded in the actual numbers
shown across the 7 tabs (Tabs 1–6 of CreditPulse, plus the Tab 6 BIDV Context page), so you can
say these numbers from memory without guessing.

**How to use this:** don't memorize word-for-word. Memorize the *numbers* and the *shape* of
each answer (what comes first, what caveat comes last), then say it in your own words. The
hard questions are deliberately the ones that catch people off guard — those are the ones worth
rehearsing out loud, not just reading.

---

## Part 1 — DA Lead (technical/methodology depth)

### Easy

**Q1. Walk me through your data pipeline, start to finish.**
MySQL holds a star schema built from the raw Home Credit tables: `dim_client`,
`dim_previous_loan`, `dim_month_relative` as dimensions, and `fact_loan_snapshot`
(POS_CASH + credit_card unioned, monthly grain) plus `fact_installment_behavior` as facts. Two
views do the heavy lifting: `vw_loan_monthly_status` (~13.8M rows — monthly grain, computes
`sbv_debt_group`, `previous_month_debt_group` via `LAG()`, and `rolling_6m_max_dpd` via a
`ROWS BETWEEN 5 PRECEDING` window) and `vw_client_risk_features` (307,511 rows, client grain).
Python (pandas + LightGBM) takes those exports and does feature engineering, WoE binning, and
out-of-fold PD scoring, producing `portfolio_reporting_base.csv` with `PD_Score`,
`Specific_Provision`, `General_Provision`, `Total_Provision`, and `EWS_Flag`. That feeds a
6-tab Power BI dashboard built on DAX measures.

**Q2. What's your NPL Ratio and how is it defined?**
0.54% — NPL Exposure (VND 990,936,526.50, Groups 3–5) divided by Total Exposure (VND
184,207,084,195.50), across the full 307,511-client book. It's below the 2–5% benchmark shown
on Tab 1, though I'm careful not to over-read that: this is a curated unsecured-retail dataset,
not a live production book with the same origination mix BIDV runs.

**Q3. Why Nhóm 1–5, and where does that classification come from?**
It's SBV's regulatory debt classification under Circular 31/2024/TT-NHNN — Standard, Special
Mention, Substandard, Doubtful, Loss. I mapped Home Credit's raw days-past-due data onto that
5-group system so the whole project speaks the same regulatory language a Vietnamese bank
actually reports in, rather than an arbitrary internal risk score.

**Q4. What is PD_Score and how was the model trained?**
LightGBM with `class_weight='balanced'` (the true default rate is only ~8%, so an unweighted
model would just predict "no default" for everyone). Scores are out-of-fold via
`cross_val_predict`, meaning no client is ever scored by a model that saw their own row during
training — that's what makes the ranking honest rather than in-sample-inflated.

**Q5. Why a matrix/table for the Migration Matrix instead of a chart?**
Because a transition matrix (prior month row → current month column) is the literal artifact a
credit committee reviews — every cell is a real, checkable number, not a visual approximation.
A chart would smooth over exactly the individual-cell detail (e.g., G3→G4: 5,183 loans) that
makes the table decision-useful.

### Medium

**Q6. Tell me about a real bug you found and fixed.**
The one I'd lead with: DAX treats `BLANK()` as `0` in comparisons. My Tab 3 Downgrade Rate
measure was showing a value roughly 16× too high because months with no transitions were being
silently counted as zero-downgrade rather than excluded. I fixed it with explicit
`NOT ISBLANK()` guards. Second one worth mentioning: a `current_debt_group` grain bug where a
hardcoded `-1` month cutoff was defaulting most *closed* loans to Nhóm 1 by omission — fixed by
using each loan's own latest month and excluding `NAME_CONTRACT_STATUS = 'Completed'` loans.

**Q7. Why "% of Total Book" instead of a per-group NPL ratio in Tab 1's matrix?**
Because a per-group NPL ratio is a tautology — Group 3's "NPL ratio" would show 100%, since
every loan in Group 3 is by definition NPL. That's not a finding, it's a definition repeating
itself. `% of Total Book` (e.g., G1 = 98.77%, G5 = 0.46%) actually tells you something: how
exposure is distributed across risk tiers.

**Q8. Is PD_Score a real probability of default?**
No, and I'm careful never to say "X% chance of default" anywhere in this project. Because the
model uses `class_weight='balanced'`, the average PD_Score sits around 0.47 while the true base
rate is ~8% — the score is a valid *ranking* (Decile 10 clients are meaningfully riskier than
Decile 1), but it's not a calibrated probability. If I needed real probabilities I'd add a
calibration step (Platt scaling or isotonic regression) on top of the ranking model.

**Q9. Walk me through the 15%→100% rescale — why does that matter?**
I built the MVP on a 15% sample first. Rescaling to the full 307,511 clients wasn't just "more
rows" — it surfaced real bugs: the MySQL GUI export hung on the full `vw_loan_monthly_status`
view (~13.8M rows, window functions recomputed live on every query), which I fixed by
materializing the view with `CREATE TABLE ... AS SELECT` then exporting via
`SELECT ... INTO OUTFILE`. It also *strengthened* two findings — the income-bracket NPL trend
went from noisy/non-monotonic at 15% to cleanly monotonic (Q1 0.63% → Q4 0.44%) at full scale,
and the tenure finding held up at the same ~1.6–1.7× multiplier. That's the kind of thing that
only shows up when you actually rescale rather than assume the sample generalizes.

**Q10. Why did Watchlist Client Count show the wrong number at first?**
It was returning the full Nhóm 1 population (hundreds of thousands) instead of the 30,585-client
EWS subset — the measure wasn't filtering on the flag at all. Fixed with a dedicated DAX measure
that hardcodes `EWS_Flag = 1` rather than relying on an implicit filter context that wasn't
actually being applied on that visual.

### Hard

**Q11. If the Downgrade Rate increased 5–10% next quarter, what would that mean?**
First I'd need you to clarify relative or absolute — that's a 5× difference in outcome. Current
Downgrade Rate is 0.46%. A 5–10% *relative* increase takes it to ~0.48–0.51%, a small move. A
5–10 *percentage-point* absolute increase takes it to 5.46–10.46% — an entirely different,
much more alarming scenario, closer to what Tab 5's stress simulator already models (a 5% shock
to performing exposure pushes NPL Ratio to 5.51%, PCR down 194.23pp). I'd want the precise
definition before answering, and I'd say so out loud rather than guess — that's the exact kind
of ambiguity that caused the BLANK()-comparison bug in the first place.

**Q12. Why headline "PCR collapses 194.23pp" instead of a more standard capital-adequacy metric like CAR?**
Two reasons. First, scope: this project never integrated capital/CAR data — only NPL,
provisioning, and EWS (explicitly, no NIM/CASA/LDR/macro time series were built in). Second,
PCR erosion is the sharpest, most legible way to show *why* migration shocks matter without
needing that extra data: it's a ratio with total provisioning in the numerator and NPL exposure
in the denominator, and at low baseline NPL (0.54%), even a small absolute increase in NPL
exposure produces a disproportionately large percentage-point swing in PCR — that's the
mechanical reason 235.24% collapses to 41.01% from a shock that only moves NPL Ratio by 4.97pp.
It's the most dramatic, honestly-earned number the data actually supports.

**Q13. Tab 2 says 7+yr tenure is riskiest; Tab 4's top individual PD scores skew to 1–3yr tenure. Which is right?**
Both — they're answering different questions. Tab 2 is a historical, *aggregate* view: among
clients who are 7+yr tenure, what share of that group's book realized NPL? That's 0.68%,
highest of the four bands. Tab 4 is a forward-looking, *individual* ranking: of all clients,
who does the model currently think is highest-risk *today*? Those two lenses can legitimately
disagree — a segment can have a higher historical realization rate while the sharpest
individually-scored risks currently sit somewhere else, e.g. because 1–3yr-tenure clients are
younger in their loan lifecycle and their risk signals (early missed payments, behavioral
volatility) are more acute in this data. I wouldn't conflate "riskiest segment on average"
with "highest individual risk scores" — they're genuinely different questions.

**Q14. Tab 3's downgrade rate says POS_CASH is riskier; the rolling severity trend shows credit cards with higher raw DPD for most of the history. Reconcile that.**
This is a real open item I haven't fully resolved, and I'd rather say that than paper over it.
Downgrade Rate (0.53% POS_CASH vs. 0.29% credit card) measures *how often* a loan moves to a
worse group — it's about transition frequency. Rolling 6-Month Severity measures *how deep* the
delinquency runs on average — it's about magnitude, and credit cards show chronic, persistent
low-level DPD for most of the observed history, only converging with POS_CASH near the most
recent month. My honest read: POS_CASH degrades in sharper, more frequent jumps; credit cards
carry a longer tail of milder, persistent delinquency. Those aren't contradictory findings —
they're two different risk shapes — but I was careful to stop describing them on Tab 6 as
"two signals that agree," because they don't measure the same thing.

**Q15. Given several distinct customer types (by tenure, income, product), what specific analytical action would you take per type?**
I'd split it by what each segment's problem actually is, not apply one policy everywhere:
- **7+yr tenure, currently performing:** highest realized NPL rate (0.68%) but not flagged as
  individually top-risk by the PD model — I'd re-examine whether the model is under-weighting a
  tenure-related feature (e.g., debt-capacity saturation) that the aggregate data suggests
  matters more than the model currently reflects.
- **Q1 income tier (<112.5K), 22.98% of book:** highest NPL by income (0.63%) — I'd prioritize
  this tier for the EWS watchlist review cadence, since income is the cleanest monotonic signal
  in the whole segmentation (Q1 0.63% → Q4 0.44%).
- **POS_CASH borrowers:** steepest downgrade rate (0.53%, 1.8× credit cards) — early, frequent
  intervention triggers (Priority Action 3's DPD 15–30 threshold).
- **Credit card, chronic low-DPD:** not a downgrade-speed problem but a balance-management one
  — automated limit reduction rather than hard collections outreach.
- **EWS watchlist, Group 2 (501 clients, closer to Group 3 than the 30,084 Group-1 majority):**
  first priority within the watchlist itself, since they have the least runway before a
  regulatory reclassification.

---

## Part 2 — Head of Division (business judgment, prioritization)

### Easy

**Q16. In one minute, what is this project and why does it matter?**
CreditPulse is a 6-tab credit-risk analytics dashboard built on 307,511 real consumer-lending
clients (Home Credit/Kaggle), mapped onto Vietnam's actual SBV debt-classification and
provisioning rules (Circular 31/2024, Decree 86/2024). It answers six questions a Vietnamese
retail credit-risk division actually needs answered: is the portfolio healthy, where does risk
concentrate, how does it evolve over time, can we flag it before it becomes NPL, how resilient
is our provisioning under stress, and what should leadership do about it. The reason it matters:
it's not a generic "here's a chart" project — every visual is built to answer one of those six
questions directly, using the same regulatory language and provisioning math a bank like BIDV
runs on.

**Q17. What's the single most important finding in the whole dashboard?**
The stress test on Tab 5: a mere 5% migration shock to currently-performing exposure collapses
Provision Coverage Ratio by 194.23 percentage points (235.24% → 41.01%), while NPL Ratio only
moves 4.97pp (0.54% → 5.51%). The headline number people expect to move (NPL Ratio) barely
budges; the number that actually signals fragility (coverage) falls off a cliff. That
disconnect is the project's strongest, least-obvious insight.

**Q18. Why is retail lending relevant to BIDV specifically?**
Retail makes up 47.4% of BIDV's total loan book as of end-2025 (BIDV's own April 2026 AGM
disclosure), and BIDV is actively growing and digitizing that segment — it launched BIDV Home
and MyShop Pro (a platform for household businesses/micro-merchants) publicly in August 2026.
Retail isn't a side business for BIDV; it's a stated strategic growth priority, which is exactly
the segment this project's dataset and methodology map onto.

**Q19. What would you tell a branch manager about the EWS Watchlist?**
30,585 clients — currently performing (30,084 in Group 1, 501 already in Group 2) — carry
top-decile predicted default risk, representing VND 13.72bn (7.45% of total exposure). I'd tell
them: these are your best candidates for proactive contact *before* anything shows up as a
missed payment on a report, prioritized by PD score, with the 501 Group-2 clients first since
they're closest to a Group 3 reclassification.

**Q20. What's the practical use of the Migration Matrix?**
It's the literal transition-probability table a collections/credit committee reviews: of loans
that were Group 1 last month, how many stayed Group 1 (12,518,269), how many slipped to Group 2
(43,038), and so on down to Group 5. It replaces "our NPL ratio is X%" — a static snapshot —
with "here's exactly how loans are actually moving between risk tiers month over month," which
is what actually predicts where NPL is headed, not just where it currently sits.

### Medium

**Q21. If Downgrade Rate rose 5–10% next month, what would you actually do, in priority order?**
First I'd pin down whether that's relative (0.46%→~0.48–0.51%, likely noise) or absolute
(0.46%→5.46–10.46%pp, a real event) — that distinction changes everything about urgency. Assuming
it's a genuine, sustained increase: (1) check the Migration Matrix and Product Type Migration
Summary immediately to see if it's concentrated in one product (POS_CASH already runs hotter,
0.53% vs. 0.29%) or broad-based; (2) cross-check the EWS Watchlist — did more Group-1/2 clients
newly enter top-decile PD, or is this coming from clients the model didn't flag; (3) if
concentrated and EWS-visible, escalate outreach interception rate (Tab 6's illustrative table
shows 25%→686M avoided up to 100%→2.74bn); (4) if broad-based and not EWS-visible, that's a
model-drift signal, not just a collections problem, and needs the DA team re-checking model
performance before throwing more outreach capacity at it.

**Q22. If you had to pick ONE segment to focus monitoring resources on, which and why?**
7+ years tenure — it's the strongest, most stable finding in the whole segmentation (1.64×
higher NPL than the safest 1–3yr band, and it *held up*, even strengthened, across the
15%→100% rescale, which rules out sample noise). It's also the most actionable
counter-intuitive one: standard underwriting logic assumes longer tenure = lower risk, so this
finding directly challenges a policy assumption rather than confirming one everyone already
believed. Income tier is a close second (cleanly monotonic, Q1 0.63% down to Q4 0.44%), but
tenure is the one worth leading with in a resourcing conversation because it's the one that
changes what people currently believe.

**Q23. Given multiple customer types (tenure × income × product), what specific action per type?**
- **7+yr tenure, any income:** underwriting scorecard review — audit whether tenure is being
  weighted as protective when the data says it isn't.
- **Q1 income (<112.5K):** highest-priority EWS monitoring tier — 22.98% of book, highest NPL
  by income bracket.
- **POS_CASH, any tenure:** early hard-collections trigger (DPD 15–30) given the 1.8× steeper
  downgrade rate vs. credit cards.
- **Credit card, chronic low-DPD:** automated balance/limit management rather than collections
  calls — different intervention for a different failure pattern.
- **EWS Watchlist, Group 2 subset (501 of 30,585):** immediate outreach priority — closest to a
  Group 3 reclassification and its accompanying 20% specific-provision requirement.

**Q24. Why frame Priority Actions as "Quick Win" vs. "Strategy Bet"?**
Because leadership time and budget are finite, and not every good idea deserves the same urgency.
EWS outreach and the tenure scorecard review are Quick Wins — low implementation cost, uses data
we already have, fast to test. Product-differentiated monitoring (different treatment for
POS_CASH vs. credit cards) is a Strategy Bet — it requires actually rebuilding collections
workflows by product line, higher effort, but the payoff (targeting each product's real
degradation pattern instead of a one-size-fits-all policy) is larger. I'm upfront that this
Impact-vs-Effort placement is a manual judgment call, not a DAX measure — fabricating a formula
for "effort" would be worse than admitting it's a judgment call informed by the data.

**Q25. How would you convince a skeptical branch head the EWS outreach spend is worth it, given it's "illustrative, not measured"?**
I wouldn't oversell it — I'd say exactly what it is: we know *who* to call (30,585 flagged
clients) and *what's at stake* (up to 2.74bn in avoidable provisioning if we fully intercept
migration), but we don't yet have real intervention-effectiveness data, because outreach hasn't
been run and measured yet. My pitch would be to treat it as a pilot: start with the highest-risk
slice (the 501 clients already in Group 2), track actual outcomes, and use that to replace the
illustrative interception table with a measured one. That's a much stronger, more honest case
than presenting an unproven number as if it were a guaranteed return.

### Hard

**Q26. If leadership wants to maximize profit, not just minimize NPL, what should be the focus?**
I'd flag upfront that this project's scope is risk/provisioning, not pricing or margin — I don't
have NIM or fee-income data, so I can't give a full profit answer, only a risk-informed input to
one. Within that boundary: the data suggests you don't need to shrink the book to cut risk — you
need to differentiate *within* it. POS_CASH's downgrade rate is nearly double credit cards',
which argues for either tighter POS_CASH underwriting/collections or pricing that reflects that
higher risk, rather than a blanket policy. Similarly, the 7+yr tenure finding suggests current
underwriting may be under-pricing risk for a segment assumed to be safe — correcting that isn't
about lending less, it's about pricing/monitoring more accurately for the same volume. I'd hand
that off to whoever owns pricing as a risk input, not present it as a pricing recommendation
myself.

**Q27. Pitch deploying this EWS approach to BIDV's Head of Retail Risk. What's the ROI case, given effectiveness is unproven?**
The pitch isn't "this will definitely work," it's "here's a live, real-money version of the exact
problem this framework is built to catch." BIDV's own H1 2026 disclosures show Group 3
(substandard) debt grew over 168% in six months (VND 4.47bn→12.00bn) while Group 5 grew only
2.3% — meaning the pressure is concentrated in *newly migrating* debt, which is precisely the
population an EWS model is designed to catch while it's still performing, before it hits the
20%+ specific-provision cliff under Decree 86. The ROI case is a pilot, not a bank-wide rollout:
apply the same PD-ranking approach to a slice of BIDV's actual portfolio, track real outcomes
against a control group, and let measured results — not my illustrative interception table —
justify wider deployment. I'd be explicit that my numbers (2.74bn avoidable) are simulated on
Home Credit data, not a promise about BIDV's book.

**Q28. If you had to cut one of the six tabs for a time-constrained executive review, which, and why keep the rest?**
I'd cut Tab 2 (Risk Segmentation) from a *live* walkthrough — not because it's weak, but because
its two headline findings (tenure and income risk) are already summarized as one card each on
Tab 6's Recommendations. I'd keep Tab 1 (baseline health, needed for context), Tab 3 (migration
— the thing that actually predicts forward risk, not just current snapshot), Tab 4 (the
actionable worklist), Tab 5 (the strongest single finding, PCR collapse), and Tab 6
(the "so what"). If someone in the room wants the segmentation detail, Tab 2 is one click away —
but the six-tab structure survives with Tab 2 as a reference rather than a required stop.

**Q29. What's the risk of over-relying on the EWS Watchlist for resource allocation?**
Two real risks. First, false confidence: PD_Score is a ranking tool, not a calibrated
probability — treating "top decile" as "will definitely default" would misallocate collections
capacity against clients who may never actually migrate. Second, the scatter plot on Tab 4
shows flagged clients cluster at *lower* individual exposure than the broader population's
high-exposure outliers — if collections capacity gets pulled entirely toward the watchlist,
large-exposure clients outside the top decile (who could do more capital damage per default)
might get comparatively less attention. I'd want the watchlist used as a prioritization layer
on top of exposure-weighted review, not a full replacement for it.

**Q30. Should BIDV change loan-approval criteria based on the tenure finding? What caution would you attach?**
I wouldn't recommend an outright policy change from this project alone — I'd recommend an
*investigation*. The finding (7+yr tenure = 1.64× the NPL rate of the safest cohort, stable
across a 5×-scale rescale) is real and reproducible in this dataset, but Home Credit's borrower
population and BIDV's aren't the same book, and I don't have the underlying cause isolated —
plausible explanations range from debt-capacity saturation to cross-indebtedness that this
dataset can't directly confirm. The right next step is a scorecard *audit*, not a scorecard
*rewrite*: check whether tenure is currently weighted as protective, cross-check against income
first to rule out a confound, and only then consider adjusting weights — with a controlled
test, not a blanket policy change.

---

## Part 3 — CFO (capital, provisioning, regulatory compliance)

### Easy

**Q31. What's the provisioning framework and how does this project apply it?**
Decree 86/2024/NĐ-CP: specific provisioning at 0% (Group 1), 5% (Group 2), 20% (Group 3), 50%
(Group 4), 100% (Group 5), plus a 0.75% general buffer across Groups 1–4. This project's Python
pipeline computes `Specific_Provision`, `General_Provision`, and `Total_Provision` per client
using exactly that schedule, applied to the SBV Circular 31/2024 debt-group classification, so
Total Provisioning (VND 2,331,042,851.78 at baseline) is a direct, auditable mechanical
application of the regulation — not an estimate.

**Q32. What is PCR and why does it matter to you as CFO?**
Provision Coverage Ratio — Total Provisioning divided by NPL Exposure — is 235.24% at baseline.
It tells you how much of your bad-debt exposure is already cushioned by reserves. It matters
because it's the single number that shows how much capacity you have to absorb further
deterioration before it hits earnings or capital directly — and it's the number that moves
fastest and hardest under stress, as Tab 5 shows.

**Q33. What are the current NPL Ratio and PCR, and how do they compare to benchmark?**
NPL Ratio: 0.54%, PCR: 235.24%, against the 2–5% NPL benchmark range shown on Tab 1. I'd flag
immediately that this is a curated retail micro-loan dataset, not a live diversified bank book —
so "beating benchmark" here reflects the dataset's composition as much as portfolio quality; I
wouldn't present it as proof this book is safer than BIDV's actual portfolio.

**Q34. What's the total exposure and total provisioning in this book?**
Total Exposure: VND 184,207,084,195.50 across 307,511 clients. Total Provisioning: VND
2,331,042,851.78. NPL Exposure specifically (Groups 3–5) is VND 990,936,526.50.

**Q35. What's the difference between specific and general provisioning under Decree 86?**
Specific provisioning is tied to an individual loan's own debt-group classification (0/5/20/50/
100% by group). General provisioning is a flat 0.75% buffer applied across all Groups 1–4
exposure regardless of individual classification — a systemic cushion, not a per-loan risk
charge. Both feed into Total Provisioning; the stress simulator on Tab 5 only re-runs the
specific-provision math on shocked exposure, which is one reason the incremental provisioning
number (+1.83bn at 5% shock) understates a true full recalculation slightly.

### Medium

**Q36. If NPL Ratio rose 5–10%, what's the provisioning capital impact?**
This is exactly where I'd stop and ask you to define the move, because the two readings imply
wildly different capital scenarios. A 5–10% *relative* rise (0.54%→~0.57–0.59%) is immaterial —
provisioning moves by tens of millions of VND, well within normal quarterly noise. A 5–10
*percentage-point* absolute rise is essentially what Tab 5 already models at the 5% shock level:
NPL Ratio to 5.51%, Total Provisioning up VND 1.83bn to 4.16bn, and — the number that actually
matters most for capital planning — PCR collapsing 194.23 percentage points, from 235.24% to
41.01%. I'd walk you through that exact simulator rather than eyeball a new estimate, since it's
already built and slicer-adjustable.

**Q37. Why a flat 20% migration assumption instead of a distribution? What are the limits for capital planning?**
Simplicity and auditability — a flat rate keyed to Group 3's specific-provision requirement
(20%) makes the simulation transparent and easy to sanity-check by hand. The real limitation:
it's explicitly a *portfolio-composition* stress test, not a macro-driven forecast — it doesn't
model which specific clients would migrate, what economic driver would cause it, or the timing.
It answers "if X% of performing exposure migrated, what would that do to our buffers," not
"will X% migrate, or when." I'd present its output as a directional capital-planning input for
scenario discussion, never as a point prediction you'd size a capital raise against directly.

**Q38. BIDV's real PCR fell from roughly ~100% to 76% in six months (H1 2026). What would a CFO consider?**
That's outside this project's actual scope — I didn't model BIDV's balance sheet, only Home
Credit's. What I can say is that the *mechanism* is the same one Tab 5 demonstrates: rapid
migration into Group 3 (BIDV's own disclosures show +168.3% growth there) outpaces provisioning
additions, and coverage erodes disproportionately faster than the underlying NPL ratio moves.
That's a useful diagnostic lens, not a capital-planning recommendation — decisions like
additional capital raises or dividend policy sit with BIDV's actual finance/ALCO function, using
BIDV's real numbers, not a simulation built on a different dataset. I'd stay in my lane there.

**Q39. Why does "portfolio-composition, not macro-driven" matter to your decision-making?**
Because it defines exactly what question you can and can't ask this tool. You can ask "if X% of
our currently-performing book migrated to Group 3, what happens to our coverage buffer" — that's
answerable and auditable. You cannot ask "will a recession cause 5% migration" or "when will
this happen" — there's no interest-rate, GDP, or macro time series behind this model at all
(explicitly out of scope for this project). If I presented this as a macro forecast, I'd be
overstating what the data supports — I'd rather you know the boundary than assume more capability
than exists.

**Q40. How would you translate the ~2.74bn "addressable buffer protection" figure into a capital-planning input?**
I'd present it as a bounded scenario, not a forecast: if the entire 30,585-client EWS Watchlist
(VND 13.72bn exposure) migrated to Group 3 and was fully intercepted before that happened, up to
VND 2.74bn in specific provisioning is avoidable — with the caveat that the interception-rate
table (25%→686M, 50%→1.37bn, 75%→2.06bn, 100%→2.74bn) is illustrative arithmetic applied to a
verified exposure figure, not a measured success rate. I'd frame it as "here's the size of the
opportunity if outreach works," and recommend tracking real pilot outcomes before it's used as
an input to an actual provisioning budget line.

### Hard

**Q41. If the goal is risk-adjusted profit, not just minimizing NPL, what should capital focus on?**
Again, I'd flag the scope boundary first — no margin/NIM data here, so this is a risk input, not
a profit recommendation. Within that: the data argues against uniform treatment. POS_CASH
carries a downgrade rate 1.8× credit cards' — capital held against that product line is
arguably under-differentiated if it's priced/reserved the same as credit cards today. The 7+yr
tenure segment is both a large share of volume and under-priced-for-risk relative to what the
data shows — that's exactly the kind of segment where better risk pricing (not less lending)
protects margin without shrinking the book. I'd hand off "which segments to reprice" as a
finance/pricing decision informed by this risk data, not something I'd size myself.

**Q42. Walk through the full capital chain from EWS flag to provisioning need — and be explicit about what you're NOT claiming.**
EWS flags 30,585 currently-performing clients (VND 13.72bn exposure, 7.45% of total book) as
top-decile predicted risk. If 100% of that exposure migrated to Group 3, Decree 86's 20%
specific-provision rate implies up to VND 2.74bn in additional provisioning — matching the
per-group breakdown (2.69bn on the Group-1 subset, ~54M on the Group-2 subset). What I'm
explicitly *not* claiming: that this migration will actually happen, what fraction realistically
would, or how this maps to a bank-wide Capital Adequacy Ratio — I never built or integrated CAR,
risk-weighted assets, or Tier 1 capital data into this project. The chain stops at "provisioning
requirement under a full-migration scenario"; connecting that to CAR would be a separate,
larger piece of work I haven't done.

**Q43. Peer PCR: Vietcombank ~279%, VietinBank ~134%, BIDV ~76% (per recent disclosures). What would a CFO conclude, and what caution applies?**
On the numbers alone, BIDV's coverage buffer looks materially thinner than both peers right now
— less cushion per unit of NPL exposure if deterioration continues. The caution: coverage ratio
alone doesn't tell you asset quality *composition* — BIDV's Group 3 growing 168% while Group 5
grew only 2.3% suggests the pressure is concentrated in earlier-stage, potentially more
recoverable debt, not legacy write-off candidates; a bank with a lower PCR but faster-forming,
earlier-stage NPL isn't automatically worse-positioned than a bank with a higher PCR sitting on
older, harder-to-recover debt. I'd want the vintage/stage breakdown behind each peer's number
before ranking them, not just the headline ratio — and I'd note plainly that I'm reading these
figures from press disclosures, not verified audited statements, so I'd confirm exact figures
before using them in a formal capital discussion.

**Q44. Should we allocate capital to build this EWS system bank-wide? What's the cost-benefit framing?**
I wouldn't recommend a bank-wide build from this project alone — the honest cost-benefit framing
is "pilot first, scale on measured results." The known side of the ledger: a defined, rankable
population (30,585 clients / 13.72bn), a bounded upside if outreach works (up to 2.74bn
avoidable provisioning), and a real, current problem it maps onto (BIDV's own Group 3 growth).
The unknown side: actual intervention effectiveness is completely unmeasured — this project's
interception table is explicitly illustrative arithmetic, not a tested success rate, and I have
no data on outreach cost, model-serving infrastructure cost, or false-positive operational load
at bank scale. I'd propose funding a small, measured pilot (e.g., the 501 Group-2 watchlist
clients, easiest to track) before committing to a bank-wide build.

**Q45. Reconcile: why does a 5% migration shock collapse PCR by 194pp, when NPL Ratio only moves 4.97pp? What does that imply about PCR as an early-warning signal?**
It's a denominator effect. NPL Ratio's denominator is Total Exposure (VND 184.2bn) — huge and
barely moved by shocking a slice of performing exposure, so the ratio itself only creeps up
(0.54%→5.51%). PCR's denominator is NPL Exposure specifically — which is tiny at baseline
(VND 990.9M) and grows roughly 10× under the shock (to ~VND 10.2bn per the Baseline vs. Stressed
chart), while the numerator (Total Provisioning) only grows modestly (2.33bn→4.16bn) because
newly-migrated Group 3 exposure only requires 20% specific provisioning, not full coverage.
Small denominator + large relative growth = the ratio craters. The implication for capital
planning: NPL Ratio is a slow, reassuring-looking signal precisely because its denominator is
huge and stable — it will be one of the *last* things to visibly move in a real deterioration
event. PCR, because it's denominated in the much smaller NPL base, is a much more sensitive
early-warning read on the same underlying event. If I only watched NPL Ratio, I'd be watching
the wrong gauge.
