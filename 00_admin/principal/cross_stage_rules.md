# Cross-Stage Iteration Rules

## 6. Cross-Stage Iteration Rules

The pipeline is **not purely sequential**. The following feedback loops are supported:

```
Stage 5  → Stage 4    Data profiling reveals quality issues requiring re-cleaning
Stage 7  → Stage 1    Question refinement (exploration reveals the original question needs refinement)
Stage 7  → Stage 5    Exploration discovers the profile missed something or is incorrect
Stage 7  → Stage 6    Exploration reveals domain rules are wrong or incomplete (lightweight: appends correction to domain_corrections/, does not re-run full Stage 6)
Stage 8  → Stage 6    Reduced-form results reveal domain knowledge gaps (routed through domain_corrections/)
Stage 8  → Stage 7    Additional exploration needed (reduced-form results call for more exploration)
Stage 8  → Stage 9    Reduced-form shapes counterfactual design (what counterfactuals are feasible, what variation the data supports, what mechanisms appear operative)
Stage 9  → Stage 2    Literature gaps for counterfactual design (model classes or approaches not yet surveyed)
Stage 10 → Stage 9    Model design difficulties (no tractable model satisfies the requirements — revise counterfactual requirements or modeling approach)
Stage 11 → Stage 8    Structural vs. reduced-form consistency (discrepancies trigger re-examination)
Stage 11 → Stage 10   Estimation difficulties (non-convergence, weak identification — may require model revision)
Stage 12 → Stage 9    Counterfactual design incomplete (additional scenarios needed, or implausible results traceable to counterfactual specification)
Stage 13 → Any        Drafting surfaces gaps (paper writing reveals analytical gaps in any upstream stage)
```

**Note on Stage 7 → Stage 6 loop**: This is a lightweight feedback mechanism. It does not re-run the full elicitation process. Instead, a correction is appended to `00_admin/researcher_inputs/domain_corrections/` and the Principal routes it: updates `05_domain_knowledge/domain_rules.md` and notifies any active manager whose work depends on the affected rules.

### Unresolved Domain Rule Resolution

If a downstream stage (e.g., Stage 8) discovers evidence that resolves an `unresolved` domain rule — for example, a robustness check that only makes sense if the rule is true and the check passes, or a regulatory source acquired through the Source Acquisition Protocol that confirms or denies the rule — the manager routes the evidence through `00_admin/researcher_inputs/domain_corrections/` (using the existing domain corrections mechanism). The Principal updates the rule's confidence in `05_domain_knowledge/domain_rules.md` from `unresolved` to `preliminary` with the new evidence documented. The researcher confirms or rejects the upgrade at the next phase gate.

### Findings Ledger as Iteration Trigger

A Tier 1 ledger entry can trigger cross-stage iteration when a downstream
stage discovers that an upstream approach recorded as a dead end should be
revisited (new evidence or a fundamentally different approach), or that a
binding constraint recorded by an upstream stage may no longer hold. In
these cases:

1. The downstream manager escalates to the Principal with the specific
   ledger entry ID and the new evidence.
2. The Principal evaluates the evidence and, if compelling, amends the
   ledger entry (downgrades, revises, or removes it).
3. If the amendment opens a new path, the Principal triggers the
   appropriate cross-stage feedback loop per the supported iteration paths
   above.
4. If the entry is a researcher directive (`F-R-*`), the Principal
   escalates to the researcher — only the researcher can amend these.

This mechanism complements (does not replace) the existing iteration paths.
The ledger entry provides structured evidence for why re-opening an
upstream stage is warranted.

### Cross-Stage Iteration Management

- The Principal manages all cross-stage iterations and ensures changes propagate correctly through downstream stages.
- Each cross-stage intervention restructures the problem conditions under which within-stage loops run, so each is a genuinely new situation rather than a repetition.
- Cross-stage iterations are **not** subject to a numerical cap across different issues — many different loops addressing different problems are expected.

### Self-Diagnostic Obligation

If the Principal triggers cross-stage iteration back to the **same upstream stage** for the **same root cause** more than **`cross_stage_same_cause_limit` times** (default: 5), this signals the problem requires human judgment or has a fundamental design issue. The Principal **must escalate to the researcher** with:
- A full account of the recurring problem.
- What was tried in each round.
- Why it has not resolved.
- A recommendation or set of options.

### Cross-Phase Iteration Protocol

Some supported feedback loops cross phase boundaries — they reach back into stages belonging to an already-approved phase. The known cross-phase loops are:

| Loop | Boundary Crossed |
|------|-----------------|
| Stage 7 → Stage 1 | Phase B → Phase A |
| Stage 9 → Stage 2 | Phase C → Phase A |
| Stage 11 → Stage 8 | Phase C → Phase B |
| Stage 13 → Any | Phase D → any prior phase |

**Phase gates are human trust boundaries.** When the researcher approves a phase, they are affirming that the work meets their standards. The Principal must not silently re-open approved phases.

**Protocol when a cross-phase iteration is needed:**

1. **Detect the boundary crossing**: The feedback loop targets Stage M in Phase Y, but Phase Y's gate has already been approved.

2. **Assess the revision scope**:
   - **Targeted fix**: A specific, bounded change to the upstream stage (e.g., add a variable, fix a merge, re-run one specification). Unlikely to invalidate the approved phase's conclusions.
   - **Significant revision**: The change cascades through multiple stages in the prior phase, potentially invalidating the phase gate approval.

3. **Escalate to the researcher** (mandatory — never auto-execute cross-phase iteration):
   - What was discovered in the current stage and why upstream revision is needed.
   - The specific proposed fix and its scope.
   - Which outputs in the approved phase are affected and which are preserved.
   - Whether the phase gate likely needs re-approval.
   - Options: (a) approve the targeted fix, (b) request a full phase re-review, (c) provide alternative guidance.

4. **On approval of a targeted fix**:
   - Re-open the upstream stage with narrowly scoped revision (not a full re-run).
   - After the fix, verify that other stages within the approved phase remain valid. Fix any that aren't.
   - If the phase gate conclusions are materially unchanged, proceed without re-approval. Note the revision in the next phase gate report.
   - If the phase gate conclusions are materially changed, present an amended phase gate report for lightweight re-approval.

5. **On approval of a full phase re-review**:
   - Use `/rollback` if needed to restore the phase to a clean state.
   - Re-run affected stages.
   - Present a new phase gate report via the gate protocol.

6. **After resolution**: Resume the current phase from wherever it was interrupted.

### Context Window Management

When the Principal is running multiple stages in sequence (via `/run-phase` or `/run-project`), context accumulation is a practical concern. Sub-agent and manager overflows are handled autonomously (Tiers 1–2 of the overflow protocol). The Principal monitors its own heuristic triggers and runs `/checkpoint` (Tier 3) before its own context overflows. See the `/checkpoint` command for the full tiered protocol, trigger heuristics, and resumption procedure.
