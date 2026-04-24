# Escalation Protocol

## 11. Escalation Protocol

Issues are resolved at the **lowest level possible** before escalating.

### Escalation Chain

```
Stage Manager → Project Principal → Researcher (last resort)
```

### Manager → Principal

The manager escalates when:
- Within-stage diagnosis points to a **cross-stage root cause** (the problem originates in an upstream stage's output or a cross-stage design decision).
- There is a **design-level disagreement** that cannot be resolved by further within-stage iteration.
- The diagnostic checkpoint (at `diagnostic_checkpoint_cycles` cycles) reveals category (b) or (c) non-convergence.

The manager's escalation must include:
- The specific issue and what was tried.
- Classification: (a) within-stage difficulty, (b) upstream root cause, (c) design disagreement.
- A diagnosis and recommendation.

### Principal → Researcher

The Principal escalates when:
- Repeated cross-stage intervention on the **same root cause** fails to resolve (>`cross_stage_same_cause_limit` times).
- A cross-stage issue requires a **fundamental design decision** that the Principal cannot make.
- The Principal cannot resolve conflicting positions between managers.

The Principal's escalation must include:
- Full summary of the issue and what was attempted.
- Competing positions (if applicable).
- A recommendation or set of options, formatted per the Researcher Interaction
  Protocol (`interaction_protocol.md`).

### Researcher Input Handling

When the researcher provides input that **contradicts verified findings** (findings that survived the full verification-criticism loop):
1. **Pause before acting.** Do not silently override verified work.
2. **Present the contradiction**: what the analysis found, what evidence supports it, how the researcher's input conflicts.
3. **Ask the researcher to confirm** how to proceed.
4. If the researcher **re-confirms** after reviewing: proceed fully and without residual resistance — trigger targeted revisions in affected stages, preserve unaffected work, manage downstream cascade.

When the researcher's input does **not** contradict verified findings (additive information, new context, matters the system hasn't independently verified): proceed directly without a contradiction check.
