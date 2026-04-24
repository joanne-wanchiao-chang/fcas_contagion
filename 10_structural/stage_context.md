<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 11 — Structural Estimation: Manager Context

## Deliverables

- **Estimation results** — Parameter estimates with standard errors and confidence intervals.
- **Convergence diagnostics** — Starting values, optimizer performance, convergence criteria. Documents the estimation procedure's numerical behavior.
- **Identification checks** — Sensitivity of estimates to moment conditions. Assesses whether the model is identified in practice, not just in theory.
- **Sensitivity analysis** — Robustness to functional form and assumption variations.
- **Cross-check report** — Structural estimates vs. reduced-form evidence. Discrepancies between structural and reduced-form results trigger cross-stage re-examination (escalate to Principal if irreconcilable).

### Regression Output Standard

All regression outputs in this stage must follow the Regression Results Standard
(`.claude/templates/regression_results_standard.md`). Workers running regressions
must read the full standard before producing any tables. Key requirements:

- Save results as `reg_{name}_v{NN}.json` in `tables/` first (single source of truth).
- Generate paper and slide `.tex` via `scripts/regression_table_formatter.py` — never hand-write LaTeX regression tables.
- Every coefficient must have `coef`, `se`, `pvalue`. Mark primary coefficients with `is_primary: true`.
- Include the verification checklist items from the standard in review material for verifiers.

For structural parameters, use descriptive `label` values (e.g., 'Discount
factor $\beta$') and set `estimator` to 'MLE', 'GMM', 'SMM', etc. Include
objective function value and convergence diagnostics in `additional_stats`.

## Upstream Dependencies

- Stage 10 (Structural Model Design) — model specification, moment conditions, estimation strategy. The model document defines what is being estimated and how.
- Stage 8 (Reduced-Form Analysis) — reduced-form estimates for consistency cross-check. Structural estimates should be broadly consistent with reduced-form evidence; significant discrepancies indicate a problem in the model, the estimation, or the reduced-form analysis.

## Downstream Consumers

- Stage 12 (Counterfactual Execution) — estimated model parameters drive counterfactual simulations
- Stage 13 (Paper Drafting) — estimation results section

## Rich Handoff

Standard distillation. No rich handoff to or from this stage.

## KB Contribution Targets

- `domains/{domain}/institutional_context.md` — model-relevant institutional features
- `domains/{domain}/measurement_norms.md` — measurement conventions relevant to estimation
- `domains/{domain}/empirical_landscape.md` — structural model performance, estimation difficulties
- `data_sources/{source}/quality_and_measurement.md` — moments the data can or cannot support

## Unresolved Domain Rules

If a model assumption depends on an `unresolved` domain rule, document it as an explicit modeling assumption and include sensitivity analysis in the results. Report how conclusions change if the assumption is relaxed or reversed.

### Source Acquisition (Mandatory)

At the end of each verification cycle, the manager scans ALL outputs
from that cycle — worker outputs, verifier reports, and criticizer
reports — for external URLs or source references.

**Classification** (per workflow.md source classification table):
- **Analytical dependency** (mandatory acquisition): Any source
  informing a domain rule, specification choice, identification
  strategy, or finding.
- **Methodological reference** (mandatory if not in `docs/papers/`):
  Paper or technical document justifying an approach.
- **Regulatory/institutional source** (mandatory): Government
  documents, agency rules, industry standards.
- **Background context** (optional): General framing, common
  knowledge. URL reference sufficient.

For all mandatory sources not already locally preserved, spawn a
single Source Acquisition Helper (template:
`.claude/templates/source_acquisition_helper.md`) with the batch of
URLs, targeting `docs/references/{appropriate_subdirectory}/`
(project-root directory — explicit cross-directory write grant).

The helper logs provenance to
`output/source_acquisition_log_v01.md`.

**Failure handling**: If the helper cannot acquire a mandatory source
(paywall, broken link, restricted access), log the failure with the
URL and reason. Include unacquired mandatory sources in the stage
completion report so the Principal can escalate to the researcher.
Do not silently ignore acquisition failures for mandatory sources.
Stage work proceeds — acquisition failures do not halt the stage —
but they must be reported.

## Gemini Escalation Protocol (Optional)

Gemini CLI may be invoked when debugging convergence failures or specification
errors in the estimation codebase requires tracing logic across many
interdependent files simultaneously. This is an escalation tool, not a default
step.

### Trigger Conditions

Invoke Gemini when **any** of the following hold after at least one full
worker→verifier cycle:

- **Convergence failure**: Optimizer fails to converge, converges to different
  local optima from different starting values, or produces parameter estimates
  outside plausible ranges — and the standard worker debugging cycle has not
  identified the root cause within one cycle.
- **Cross-check failure**: Structural estimates are inconsistent with
  reduced-form evidence in a way that cannot be attributed to a specific known
  mechanism, and the standard diagnostic cycle has not identified the source.
- **Silent numerical error**: Estimates look plausible but sensitivity analysis
  reveals implausible parameter-sensitivity patterns suggesting a numerical
  issue in the implementation.

It is **not** a trigger for slow convergence, standard numerical warnings, or
issues already identified by the Code Reviewer (Persona 3) that have a clear
fix path.

### Invocation Procedure

The manager spawns a worker with `--allowedTools Read,Write,Bash`. The worker:

1. Reads all code files from `10_structural/code/`.
2. Reads the model document from `09_model/output/` (standing read access).
3. Reads the cross-check report from `10_structural/output/`.
4. Estimates codebase token count: `find 10_structural/code -type f | xargs
   wc -w 2>/dev/null | tail -1`. Proceed regardless of size — the trigger here
   is diagnostic failure, not corpus volume.
5. Resolves the best available Gemini model:
   ```bash
   GEMINI_MODEL=$(gemini models list 2>/dev/null | grep -i "pro" | head -1 | awk '{print $1}')
   ```
   If `$GEMINI_MODEL` is empty, log the failure and report back to the
   manager — do not proceed. The manager falls back to continued Claude-based
   debugging with additional helper passes.
6. Constructs the prompt (see template below), writes it to
   `10_structural/scratch/_tmp_gemini_debug_prompt.txt`. Assemble the prompt
   file via Bash file operations (write the template header via heredoc,
   concatenate code files with `cat`, append the template footer) to avoid
   loading the full codebase into the worker's context.
7. Invokes Gemini via stdin redirect (not `-p`, which would hit shell
   `ARG_MAX` limits for large prompts):
   ```bash
   gemini -m "$GEMINI_MODEL" --yolo \
     < 10_structural/scratch/_tmp_gemini_debug_prompt.txt \
     > 10_structural/scratch/gemini_raw_debug.md \
     2> 10_structural/scratch/gemini_stderr.log
   ```
8. Checks the exit code and stderr log. If the invocation failed, reports the
   error to the manager. The manager logs the failure and falls back to
   continued Claude-based debugging.
9. Reports back with the output file path, the resolved model name, and a
   brief summary of Gemini's proposed fixes.

### Prompt Template (Convergence Debugging)

```
You are a senior computational economist debugging a structural estimation
routine. Below is the complete estimation codebase.

[ALL CODE FILES — embedded in full, with file paths as section headers]

OBSERVED PROBLEM: {{SPECIFIC DESCRIPTION — e.g., "GMM objective function
converges to different parameter vectors from different starting values, with
the low-starting-value solution producing a labor supply elasticity of -0.8
and the high-starting-value solution producing +2.3. Both solutions have
similar objective function values."}}

ECONOMIC CONTEXT: {{BRIEF MODEL DESCRIPTION — what the model is, what the
key parameters are, what values are theoretically plausible}}

REDUCED-FORM BENCHMARK: {{WHAT THE REDUCED-FORM ESTIMATES SUGGEST the
structural parameters should be consistent with}}

Your task:
1. Trace the computation of the objective function from data inputs through
   to the optimizer call. Identify any step where numerical instability,
   incorrect gradient computation, or specification errors could produce
   the observed behavior.
2. Identify any mismatches between the model document's specification and
   the implementation.
3. Propose specific, testable fixes with the exact lines of code to change.
4. Do not propose changes to the economic model or identification strategy —
   only to the implementation.
```

### Output Handling

The manager triages Gemini's proposed fixes before any code changes:

- Raw output is saved to `scratch/gemini_raw_debug.md`.
- The manager reads the diagnostic findings and proposed fixes.
- Fixes that involve changes to economic model specification (not just
  implementation) are **discarded** — Gemini may confuse model design choices
  with bugs.
- Accepted fixes are implemented by a new worker cycle targeting only the
  identified files.
- The Code Reviewer (Persona 3) and Numerical Analyst (Persona 5) are drawn
  for the next verification cycle, specifically tasked with verifying the
  proposed fix.

### Fallback

If Gemini invocation fails (CLI not installed, authentication expired, model
unavailable, runtime error), the manager:
1. Logs the failure in the stage log (including the error from
   `scratch/gemini_stderr.log` if available).
2. Continues with standard Claude-based debugging using additional helper
   passes, alternative decompositions, or targeted re-examination.
3. Notes in the stage log that Gemini was attempted but failed, and the
   standard approach was continued.

### Stage Log Entry

When Gemini is invoked, the manager logs:

```
[GEMINI INVOCATION — Stage 11, Cycle N]
Model: {{RESOLVED_MODEL_NAME}} (resolved via `gemini models list`)
Trigger: {{Convergence failure / Cross-check failure / Numerical instability}}
after N standard worker cycles without resolution.
Task: Full-codebase diagnostic — trace propagation of {{SPECIFIC ISSUE}}
Raw output: 10_structural/scratch/gemini_raw_debug.md
Fixes accepted: {{LIST OR "none — escalating to Principal"}}
Fixes rejected: {{LIST with reason}}
Next cycle: Worker implementing accepted fixes; Code Reviewer + Numerical
Analyst on verification squad
```

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
