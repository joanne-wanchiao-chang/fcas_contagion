# Project Findings Ledger

<!-- ledger_version: 1.0 | last_updated: 2026-03-21 -->

This ledger is a **current-state document** — it reflects what is known right
now, not the full history of how it was discovered. When findings are resolved
or superseded, entries are **edited in place**. The historical record lives in
stage logs; the ledger tells every downstream manager what is true today.

**Every stage manager reads this document at startup.** Enforcement tiers
determine how managers must respond to each entry.

---

## Enforcement Tiers

### Tier 1 — Strictly Enforced
Managers **must comply**. Overriding a Tier 1 entry requires Principal approval
and documented new evidence that the original finding no longer holds.

- **Dead Ends**: Approaches tried and ruled out. Do not re-attempt without
  new evidence or a fundamentally different approach not available to the
  stage that ruled it out.
- **Binding Constraints**: Data or design limitations that constrain what is
  feasible. Must be respected in all downstream work.
- **Researcher Directives**: "Must not do" rules imposed by the researcher.
  These carry the highest authority — only the researcher can retract them.

### Tier 2 — Advisory
Managers **must acknowledge** in their stage log (confirm they read and
considered the entry). May override with logged justification.

- **Discovered Opportunities**: Useful variation, promising approaches, or
  patterns worth exploiting.
- **Flagged Anomalies**: Unexplained patterns requiring downstream attention.
- **Preliminary Findings**: Emerging results that haven't hardened into
  constraints but should inform downstream decisions.

---

## Entry Format

```markdown
### [F-S{NN}-{NNN}] {Descriptive title} — {CATEGORY}
- **Tier**: {1 | 2}
- **Contributing stage**: Stage {N} — {Stage Name}
- **Date**: {YYYY-MM-DD} (last edited)
- **Category**: {dead_end | binding_constraint | researcher_directive |
                  opportunity | anomaly | preliminary}
- **Finding**: {Specific, self-contained description. What was discovered,
  tried, or ruled out.}
- **Implication for downstream**: {What downstream stages should do, avoid,
  or account for.}
- **Evidence**: {Reference to specific output, table, script, or stage log
  entry. E.g., "See 07_reduced_form/tables/first_stage_F_stats.csv,
  Stage 8 stage_log.md cycle 4."}
```

**Entry ID convention**: `F-S{stage_number}-{sequential_number}` — e.g.,
`F-S07-001` is the first finding contributed by Stage 7 (Data Exploration).
Researcher directives use `F-R-{NNN}` (e.g., `F-R-001`).

---

## Edit Protocol

When a manager edits an existing entry (because the finding has been resolved,
superseded, or refined):

1. **Edit the entry in place** — update the finding, implication, evidence,
   and date fields to reflect current state.
2. **Log the edit in your stage log** — record: (a) the entry ID, (b) what
   it previously said, (c) what it now says, (d) why it changed, (e) what
   evidence supports the change.
3. **Researcher directives (F-R-*) cannot be edited by managers.** Only the
   researcher (via the Principal) can modify or retract these.

---

## Tier 1 Entries

<!-- Dead ends, binding constraints, and researcher directives go here. -->
<!-- Managers: you MUST comply with every entry in this section. -->

*(No Tier 1 entries yet.)*

---

## Tier 2 Entries

<!-- Opportunities, anomalies, and preliminary findings go here. -->
<!-- Managers: you must acknowledge these in your stage log. -->

*(No Tier 2 entries yet.)*
