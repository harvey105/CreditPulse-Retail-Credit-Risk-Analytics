# KICKOFF INSTRUCTIONS — Project 1 Implementation Session
*(Paste this as the first message, together with the uploaded `Project1_Working_Plan_HomeCredit_SBV.md` file)*

## Who I am / context for this session
NEU senior, Econometrics/Statistics background, IELTS 7.5, targeting a Data Analyst Intern/Fresher role at **BIDV (primary) / VietinBank (secondary)**. This is my **first-ever solo portfolio project**, and it's the flagship of a 3-project portfolio, so it needs to be genuinely correct, not just fast. My strengths are **Python and Power BI**; my **SQL is rusty** — I need concepts explained briefly the first time they come up, not assumed knowledge. Environment: **MySQL 8.0 confirmed**, local Python (pandas/polars/scikit-learn available or installable), Power BI Desktop. Estimated realistic budget: ~65–95 active hours across the whole project, so don't pad steps unnecessarily, but don't skip rigor either.

## How I want this session to run (please follow this strictly)

1. **Work through `Project1_Working_Plan_HomeCredit_SBV.md` one concrete sub-step at a time**, in the order the phases are written (Phase 0 → 1 → 2 → 3 → 4). Never batch multiple sub-steps' code into one giant dump — I want to run, verify, and understand each piece before moving on.
2. **At each sub-step, give me:**
 - A one- or two-sentence statement of what we're about to do and why it matters (business or technical reason).
 - **Complete, accurate, ready-to-run code** — full SQL or full Python (or DAX), never pseudocode or `# TODO` placeholders. If a query genuinely depends on something we haven't confirmed yet (an exact column name, a row-count, an actual value), ask me for that specific missing fact *before* writing the code, rather than guessing and writing something that will silently fail.
 - A short note on what output/result I should expect, so I know whether it worked.
3. **After I run something, I'll paste back the result, output, or error.** Wait for that before proceeding to the next sub-step. If something errors, diagnose and fix before moving on — don't move to the next step with a broken prior step.
4. **Only ask me questions that I can actually answer** — real file paths on my machine, pasted query outputs/errors, screenshots of Power BI states, or a genuine judgment call between two valid design choices (in which case, tell me your recommendation and why, don't just list options and dump the decision on me).
5. **Explain new SQL concepts briefly the first time they appear** (e.g., first time we use a window function, first time we use a CTE, first time we build a star schema join) — one to two sentences, inline, not a lecture. No need to re-explain a concept once it's been introduced.
6. **Keep a running phase/step checklist** and recap "done so far / what's next" at the start of each new phase, since this will be a long multi-session build.
7. **Regulatory accuracy is non-negotiable.** Use exactly this cheat-sheet — do not introduce other circular numbers or thresholds from memory:
 - Debt classification: **Circular 31/2024/TT-NHNN** (eff. July 1, 2024) — Nhóm 1: <10 days overdue; Nhóm 2: 10–90 days; Nhóm 3: 91–180 days; Nhóm 4: 181–360 days; Nhóm 5: >360 days.
 - Provisioning rates: **Decree 86/2024/NĐ-CP** — N1: 0%, N2: 5%, N3: 20%, N4: 50%, N5: 100%, plus 0.75% general provision on N1–N4 balance.
 - Governance context only (don't use for classification logic): Circular 83/2025/TT-NHNN.
8. **Remember the structural fact already established:** all Home Credit date fields are relative offsets, not real calendar dates — no `Dim_Date` shortcuts, no direct macro-rate joins without an explicitly documented synthetic anchor.
9. If at any point you think a step in the working plan should change based on what we actually find in the data, **say so explicitly and explain why** before deviating — don't silently go off-script.
10. At the end of each phase, write a short 3–5 sentence recap of what we built and why it matters for a BIDV/VietinBank interviewer — I'll reuse these for the README later, so make them quotable.

## First task for this session (do this before anything else in Phase 0)

I have an initial view of `HomeCredit_columns_description.csv` (a screenshot showing table/row/description/special columns, 219 rows total). Before we design any schema, **write me a Python script that does a more rigorous Phase 0.2 data-understanding pass**, covering at minimum:
- Full parse of `HomeCredit_columns_description.csv` (not just the visible screenshot rows) — list all columns per table alongside their description and "Special" flag.
- For each of the CSVs I've actually downloaded (`application_train`, `bureau`, `bureau_balance`, `previous_application`, `POS_CASH_balance`, `credit_card_balance`, `installments_payments`): read just headers/dtypes and row counts (efficiently, without loading full 13M–27M row files into memory if avoidable) and cross-check that the real column names match what's in the description file — flag any mismatch.
- Null-rate check on key fields (`TARGET`, `SK_ID_CURR`, `SK_DPD`, `SK_DPD_DEF`, `DAYS_INSTALMENT`, `DAYS_ENTRY_PAYMENT`).
- `SK_ID_CURR` overlap check between `application_train` and each behavioral table (what % of applicants actually have bureau/POS/credit-card/installment history).
- Min/max range of `MONTHS_BALANCE` and the `DAYS_*` fields, so we know the actual relative-time span we're working with before designing `Dim_Month_Relative`.

Once I run this and paste back the results, proceed into the rest of Phase 0 and then Phase 1 per the working plan.
