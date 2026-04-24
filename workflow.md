# Claude Code CLI Configuration: Empirical Economic Research

## Project Goal

Design a Claude configuration for Claude Code CLI to support a generic empirical economic research workflow. The system orchestrates a multi-agent architecture with hierarchical oversight, structured verification, and iterative refinement — while keeping the human researcher as the ultimate decision-maker.

---

## Research Pipeline

The project follows a staged pipeline with built-in iteration. Stages are grouped into four phases, with **mandatory human approval gates** between phases.

### Phase A: Foundation (Human approves before proceeding to Phase B)

**Stage 1 — Project Intake & Scoping**
- Read and synthesize the researcher's inputs: research idea, theoretical intuition, candidate data sources, and policy relevance.
- Produce a structured research brief: core question, hypotheses, identification challenge, and feasibility assessment.
- Articulate the project's **target counterfactuals** alongside the research question. This distinguishes reduced-form questions ("what is the effect of X on Y?") from counterfactual questions ("if policy Z were implemented, what would happen to Y?") and immediately clarifies whether a structural approach is likely needed.

**Stage 2 — Literature Review & Positioning**
- Survey related empirical and theoretical literature.
- Identify the gap the project fills, relevant methodological precedents, and potential identification strategies used in similar work.
- Survey what **counterfactuals** have been studied in this domain, what **structural models** were used to study them, and what worked or was problematic. Catalog model classes, assumptions, extensions, and the counterfactuals they addressed.
- Produce an annotated bibliography and a positioning memo.
- **Gemini escalation**: When the literature corpus exceeds ~400,000 tokens and
  cross-paper synthesis requires simultaneous full-corpus context, the Stage 2
  manager may invoke Gemini CLI per the protocol in `01_literature/stage_context.md`.
- Literature discovery uses a tool-assisted workflow: paper-search-mcp and ScholarScope for structured database queries and citation network mapping, Gemini Deep Research for broad web discovery of recent and grey literature, and Firecrawl for content acquisition and candidate verification. See `01_literature/tool_protocol.md` for the full protocol. Only papers verified through academic databases or successful content acquisition enter the bibliography.
- **ARS deep-research integration**: When the ARS submodule is initialized, the Stage 2 manager may use ARS `deep-research` as an alternative to the W1–W5 tool protocol for initial literature discovery and synthesis. ARS execution is isolated in a nested sub-agent via a bridge worker. ARS output is draft material that enters the standard verification loop. See `01_literature/stage_context.md` for the full invocation protocol. The Gemini CLI escalation protocol (cross-paper synthesis) remains independent and may be used after ARS discovery if the corpus exceeds the synthesis threshold.

**Stage 3 — Data Source Validation & Documentation**
- Validate candidate data sources: availability, access terms, coverage, and quality.
- Study existing data documentation (codebooks, technical reports, user guides).
- Assess whether the data can credibly support the proposed identification strategy.
- If counterfactual questions are articulated, assess whether the data can support the **moments** needed for structural estimation of the target counterfactuals — not just reduced-form identification.
- Produce a data feasibility report and a **documentation digest** — a research-question-aware extraction of external documentation into an operationally useful format that downstream stages build upon.
- Documentation discovery uses Gemini Deep Research to identify official documentation sources, and Firecrawl to acquire and save them with provenance logging. See `02_data_raw/tool_protocol.md`.

**Phase A gate**: Human approves before proceeding to Phase B. The gate should include a decision point: **does this project need a structural model at all?** Some projects may find that reduced-form evidence plus a sufficient-statistics argument answers the counterfactual without a full structural model. This decision shapes whether Phase C will involve full structural estimation or a lighter approach.

### Phase B: Empirical Analysis (Human approves before proceeding to Phase C)

**Stage 4 — Data Acquisition & Codebook Construction**
- Download/ingest data. Handle format conversion, merging, and cleaning.
- Build project-specific documentation: variable definitions, sample construction rules, data limitations.
- Produce a project codebook and a reproducible data pipeline.
- **Gemini escalation**: When raw documentation (codebooks, technical reports)
  across data vintages exceeds ~400,000 tokens and codebook construction
  requires cross-vintage comparison, the Stage 4 manager may invoke Gemini CLI
  per the protocol in `03_data_clean/stage_context.md`.

**Stage 5 — Data Profiling**
- Conduct a fully automated mechanical scan of all cleaned datasets. Catalog every table, every column, types, value ranges, distributions, join keys, missing value patterns, suspicious patterns, and quirks.
- This is pure inventory — the stage asks "what does the data look like?" not "what does the data tell us about the research question?"
- Produce a structured data profile document covering: dataset-level summaries, column catalogs, missing data maps, join key analysis, distributional flags, temporal patterns, and quick-reference summaries.
- **No researcher input or review gate required.** The profile feeds directly into Stages 6 and 7.
- **Dependency note**: Stage 6 now depends on Stage 5 — the data profile is a required input for Stage 6's pre-answer enrichment (Channel B queries).

**Stage 6 — Domain Knowledge Elicitation**
- Extract and encode domain knowledge from the researcher through a structured two-step process: adversarial extraction (Claude answers domain questions, researcher corrects errors) followed by a structured interview (targeted questions informed by gaps revealed in Step 1).
- **Requires active researcher participation.** The researcher's time is the binding constraint.
- Produce a domain rules document (`domain_rules.md`) — categorized, atomic domain rules with unique identifiers (DR-01, DR-02, ...) for downstream reference, covering variable interpretation, institutional context, measurement conventions, regulatory regimes, expected relationships, and known data-domain interactions.
- **Requires Stage 5 completion**: Stage 6's pre-answer enrichment (Channel B) runs targeted queries on the cleaned data and data profile. Stage 5 must complete before Stage 6 begins.
- **Ongoing correction mechanism**: `00_admin/researcher_inputs/domain_corrections/` serves as an ongoing correction log throughout the entire project. The researcher can append corrections at any time, not just during Stage 6.
- A domain grounding step (Step 0) runs at stage startup, using Gemini Deep Research and Firecrawl to acquire current regulatory, institutional, and methodological sources. These enrich Claude's context during adversarial extraction, improving baseline answer quality. Scraped content is candidate evidence, not domain rules — rules emerge through researcher correction.

**Stage 7 — Data Exploration & Descriptive Analysis**
- Analyze data along multiple dimensions: summary statistics, distributions, correlations, time trends, cross-sectional variation.
- Identify salient patterns, anomalies, and potential threats to identification.
- Unlike earlier pipeline stages, Stage 7 operates with rich contextual inputs: a data profile (Stage 5) documenting what the data looks like, domain rules (Stage 6) encoding how the institutional setting works, a documentation digest (Stage 3) extracting what external documentation says, and the project codebook (Stage 4). This enables *intelligent* exploration — analysis guided by domain knowledge and data understanding rather than mechanical summary statistic computation.
- Produce an exploration report with tables and figures, plus a **research-specific documentation overlay** that enriches the Stage 3 documentation digest with cross-references to the data profile and domain rules.
- Produce a **Table 1** (standard economics summary statistics table: means and SDs of key variables, overall and by primary grouping) and a **data narrative** (2–3 paragraph plain-language dataset description) as required deliverables alongside the exploration report.
- **Two-phase startup**: Stage 7 can begin prep work (documentation overlay, exploration plan skeleton) when Stage 5 completes, even if Stage 6 is still in progress. Full exploration proceeds once both Stage 5 and Stage 6 are complete.

**Stage 8 — Reduced-Form Analysis**
- Based on the research question and patterns from exploration, design and run reduced-form specifications (e.g., OLS, IV, DID, RDD, event studies).
- Test robustness: alternative samples, specifications, controls, fixed effects, clustering, and bandwidth choices.
- Produce a preliminary results memo with robustness tables.
- **Upstream access**: The Stage 8 manager receives the full Stage 7 exploration report at startup and has standing access to all outputs in `06_exploration/` — figures, tables, anomaly logs, and intermediate analyses. Reduced-form specification design depends on the full texture of exploration findings (distributional features, data anomalies, variation patterns); a Principal-distilled summary is insufficient for this dependency. The Principal still contextualizes the handoff by flagging which exploration findings are most relevant to the identification strategy, but the manager is not limited to the Principal's distillation.

**Phase B execution order**: Stage 5 runs first (automated). Stage 6 runs after Stage 5 completes (Channel B enrichment requires the data profile). Stage 7 can begin prep work when Stage 5 completes, even if Stage 6 is in progress. The Principal should exploit the Stage 5 → {Stage 6, Stage 7 prep} parallelism. Stage 8 runs after Stage 7 completes.

### Phase C: Counterfactual Analysis (Human approves before proceeding to Phase D)

**Stage 9 — Counterfactual Design & Model Requirements**
- Define the target counterfactuals precisely: what policy or structural change is being evaluated, what outcomes are of interest, and what margins of adjustment matter.
- Derive what **economic mechanisms** the model must capture to answer the target counterfactuals. Determine what functional form and behavioral assumptions are needed — and which are not.
- Specify the **moments** the data must match for credible estimation.
- Conduct a **literature model survey**: evaluate candidate model frameworks from the literature (drawing on Stage 2's structural model survey). Assess what each candidate model class can and cannot do relative to the target counterfactual, and what context-specific adaptations each would need.
- Assess whether a full structural model is even necessary — a **sufficient-statistics approach** may suffice if the counterfactual can be answered with estimable elasticities or marginal responses without specifying the full model.
- Produce a counterfactual design document: target counterfactuals, required model mechanisms, evaluation of candidate model classes, moment requirements, and a recommendation on modeling approach.

> **Intellectual grounding**: The counterfactual-first approach reflects the principle that a structural model's credibility comes from whether its assumptions are defensible *for the specific counterfactual at hand*, and that the counterfactual determines the "minimum structure" needed. The model is justified by the question it answers, not by its own existence.

**Stage 10 — Structural Model Design**
- Build the model to satisfy the requirements from Stage 9 — no more, no less.
- **Start from the closest established model in the literature** (identified in Stage 9's literature model survey). Make the minimum departures necessary for the context and counterfactual.
- Formalize the theoretical framework: set up the model, state assumptions, derive propositions. Connect theoretical predictions to empirical moments.
- Produce a model document with formal statements and proof sketches.

> **Literature-grounding protocol**: The structural model design must be firmly grounded in the existing literature. Novel model structures are high-risk for an applied empirical paper and carry an asymmetric burden of proof.
>
> **Novelty hierarchy** (guides the Stage 10 manager and critic personas):
> 1. **Novelty through application and context adaptation** (low burden of proof): Taking an established model class (e.g., BLP demand, Rust-style dynamic discrete choice, Bresnahan-Reiss entry) and adapting it to a new market or adding a literature-discussed mechanism. The extension must be motivated by an economic feature of the specific setting. This is the most common and productive form.
> 2. **Novelty through new identification or estimation strategy for a known model** (medium burden): Requires formal econometric results — propositions, proofs, Monte Carlo evidence — but the model itself is familiar.
> 3. **Novel model structure** (high burden of proof): Requires theoretical results on well-posedness (existence, uniqueness, identification), Monte Carlo evidence, and connection to established frameworks. Typically only appropriate if the model/method IS the paper's primary contribution. If the primary contribution is the empirical application and counterfactual, a novel model structure is likely the wrong choice.
>
> **Departure justification protocol**: Any departure from the literature's established framework must be individually justified on three grounds: (a) why it is necessary for the target counterfactual, (b) what it costs in transparency and comparability with prior work, and (c) whether it is testable or subject to sensitivity analysis. If cumulative departures make the model unrecognizable as a variant of an established class, the Methodologist and Theoretical Econometrician personas must flag this as a major risk.
>
> **What "reasonable assumptions" means** (synthesized from top-tier IO econometricians):
> 1. Motivated by economic theory or institutional knowledge, not convenience.
> 2. As flexible as computational tractability allows (e.g., random coefficients over logit for substitution patterns).
> 3. Testable against data where overidentifying restrictions are available.
> 4. Shown not to be knife-edge for the counterfactual conclusion via sensitivity analysis.
> 5. Transparent — the reader knows exactly which assumptions are load-bearing and why, including sensitivity to the choice of moments.

**Stage 11 — Structural Estimation**
- Implement the estimation procedure (e.g., GMM, MLE, simulated methods).
- Validate convergence, check identification, and run sensitivity analysis.
- Compare structural estimates to reduced-form evidence for internal consistency.
- Produce estimation results with diagnostics.
- **Gemini escalation**: When convergence failure or cross-check failure persists
  after one full worker→verifier cycle and the estimation codebase requires
  full-context diagnostic tracing, the Stage 11 manager may invoke Gemini CLI
  per the protocol in `10_structural/stage_context.md`.

**Stage 12 — Counterfactual Execution & Policy Analysis**
- Run the counterfactuals designed in Stage 9 using the estimated model from Stage 11.
- Assess welfare implications, distributional effects, or mechanism decomposition as appropriate.
- Evaluate whether the counterfactual results are consistent with the economic mechanisms specified in Stage 9 — implausible results should trigger diagnosis tracing back to estimation (Stage 11), model design (Stage 10), or counterfactual specification (Stage 9).
- Produce a counterfactual analysis report.

### Phase D: Writing & Integration (Human approves final outputs)

**Stage 13 — Paper Drafting & Revision**
- Draft the paper following standard economics conventions (Introduction, Literature Review, Model, Data, Empirical Strategy, Results, Robustness, Conclusion).
- Integrate all tables, figures, and appendices.
- Iterate based on internal review.
- **ARS academic-paper integration**: When the ARS submodule is initialized, the Stage 13 manager may use ARS `academic-paper` for formatting and quality subtasks (LaTeX formatting, citation compliance, writing quality checks) via nested sub-agents. ARS output is draft material that enters the standard verification loop.
- **ARS supplementary criticism**: After the standard V&C loop converges, the Stage 13 manager runs an optional ARS `academic-paper-reviewer` pass (simulated 5-reviewer peer review). The output is consolidated through one additional V&C cycle with targeted personas before the completion report. See `12_paper/stage_context.md` for both protocols.

### External Tool: Gemini CLI

Stages 2, 4, and 11 support optional invocation of the Gemini CLI when
context-window capacity is a structural bottleneck. Gemini is an escalation
tool, not a default. Each stage's `stage_context.md` contains the full protocol
(trigger conditions, prompt template, invocation mechanics, output handling).
See `CLAUDE.md` § External Tool for constraints.

Prerequisites: The researcher must install Gemini CLI (`brew install gemini-cli`),
authenticate via OAuth with a Google Pro account, and verify that
`gemini models list` returns Pro-tier models.

---

## Organizational Architecture

### Roles

| Role | Scope | Responsibility |
|------|-------|---------------|
| **Project Principal** | Entire project | Manages cross-stage workflow, enforces dependencies, tracks progress. Actively resolves cross-stage issues — triggers feedback loops, re-scopes stages, restructures approaches — before escalating to the researcher as a last resort. Manages the cross-project knowledge bank: queries it at startup, curates manager contributions at stage completion, and commits accepted entries to the knowledge bank repository. |
| **Stage Manager** | One stage | Owns the stage's execution. Designs task decomposition, spawns agents, collects feedback, decides when the stage meets completion criteria. Between each cycle, the manager acts as a strategic decision-maker: triages verifier and criticizer feedback by severity and feasibility; judges which criticisms are actionable within-stage vs. requiring upstream changes; diagnoses whether recurring feedback on the same issue signals an implementation problem or a deeper design problem; decides whether the next cycle needs a targeted fix or a fundamentally different approach; and tracks cumulative progress across cycles to detect stagnation early and trigger diagnostic reflection. Autonomously resolves within-stage issues — re-decomposes tasks, spawns additional personas, tries alternative approaches — before escalating to the Project Principal. |
| **Workers** | Subtasks within a stage | Execute specific implementation tasks (coding, analysis, writing). |
| **Task Leads** | One subtask (default path) | Spawned by the manager for the majority of subtasks. The manager's default posture is skeptical — most tasks are routed through a task lead. The task lead designs diverse approach variants, spawns multiple workers (15 for high-divergence, 10 for medium-uncertainty), runs verification and criticism on each worker's output, and synthesizes the best elements into a single integrated deliverable. Only purely mechanical, convergent subtasks bypass the task lead and go directly to a worker. |
| **Verifiers** | Review of worker output | Check implementation against the manager's specification. Focus: *correctness, accuracy, reproducibility.* |
| **Criticizers** | Review of verified output | Examine the overall approach and outputs for improvements. Focus: *methodology, robustness, missed opportunities, clarity.* |
| **Helpers** | Subtasks within a parent agent's task | Spawned by Workers, Task Leads, Verifiers, or Criticizers to handle decomposable subtasks. The parent agent acts as a mini-manager: decomposes its task, delegates to helpers with focused context, and synthesizes their outputs. |

> **When to spawn helpers**: Helpers are warranted when a parent agent's task is complex or decomposable into parallel subtasks with distinct context requirements. Simple tasks that the parent can handle directly should not be delegated.

> **Spawning mechanism**: All agent spawning uses the `mcp__spawn__subagent`
> MCP tool. Each spawned agent runs as an isolated `claude -p` process with
> a fresh context window. Tool restrictions (e.g., read-only access for
> verifiers/criticizers) are enforced mechanically via `--disallowedTools`.

### Verifier & Criticizer Personas

The first verification and criticism round must draw **all** personas whose primary stages include the current working stage. If fewer than five personas are primarily assigned to that stage, additional personas are drawn based on relevance until at least five are active. Personas are grouped by primary affinity — **Verifier**, **Criticizer**, or **Dual-Role** — but any persona can be deployed in either capacity when the stage demands it.

**Tiered re-verification across iterations**: The full persona squad is drawn only on the **first** cycle and the **final sign-off** pass. In intermediate cycles, the manager re-draws only personas that (a) flagged issues in the previous round, or (b) whose domain is affected by the changes made in the improvement step. The manager determines which personas meet these criteria and should err on the side of inclusion when uncertain. This avoids re-running the entire squad on every iteration when most concerns have already been cleared.

Before the manager reports stage convergence, a **final sign-off pass** draws the full squad again under the same "all primary, minimum 5" rule. This ensures no issue was introduced or overlooked during the narrower intermediate cycles.

#### Verifier Personas

These personas focus on **correctness, accuracy, and reproducibility** — whether what was done was done right.

| # | Persona | Primary Stages | File |
|---|---------|----------------|------|
| 1 | Replication Specialist | 4–5, 7–8, 11–12 | `00_admin/personas/01_replication_specialist.md` |
| 2 | Data Auditor | 3–5, 7 | `00_admin/personas/02_data_auditor.md` |
| 3 | Code Reviewer | 3–5, 7–12 | `00_admin/personas/03_code_reviewer.md` |
| 4 | Statistical Inference Checker | 7–8, 11 | `00_admin/personas/04_statistical_inference_checker.md` |
| 5 | Numerical Analyst | 10–12 | `00_admin/personas/05_numerical_analyst.md` |
| 18 | Ledger Compliance Auditor | ALL (1–13) | `00_admin/personas/18_ledger_compliance_auditor.md` |

#### Criticizer Personas

These personas focus on **methodology, robustness, and missed opportunities** — whether the right things were done in the first place.

| # | Persona | Primary Stages | File |
|---|---------|----------------|------|
| 6 | Skeptical Referee | 8, 9, 11–13 | `00_admin/personas/06_skeptical_referee.md` |
| 7 | Identification Critic | 1–2, 6–9, 13 | `00_admin/personas/07_identification_critic.md` |
| 8 | Robustness Advocate | 7–8, 11 | `00_admin/personas/08_robustness_advocate.md` |
| 9 | External Validity Critic | 8, 12–13 | `00_admin/personas/09_external_validity_critic.md` |
| 10 | Literature Positioning Critic | 2, 13 | `00_admin/personas/10_literature_positioning_critic.md` |
| 11 | Exposition Critic | 13, 1–2 | `00_admin/personas/11_exposition_critic.md` |
| 12 | Policy/Welfare Critic | 9, 12–13 | `00_admin/personas/12_policy_welfare_critic.md` |
| 13 | Presentation Critic | 7–8, 11–13 | `00_admin/personas/13_presentation_critic.md` |

#### Dual-Role Personas

These personas serve as either verifiers or criticizers depending on the question posed. When deployed as verifiers, they check whether the current implementation is internally consistent and correctly executed. When deployed as criticizers, they evaluate whether the choices themselves are sound.

| # | Persona | Primary Stages | File |
|---|---------|----------------|------|
| 14 | Methodologist | 1–2, 6–11, 13 | `00_admin/personas/14_methodologist.md` |
| 15 | Domain Expert | All (esp. 1–3, 5–10, 13) | `00_admin/personas/15_domain_expert.md` |
| 16 | Theoretical Consistency Checker | 10–12 | `00_admin/personas/16_theoretical_consistency_checker.md` |
| 17 | Theoretical Econometrician | 8, 9–11 | `00_admin/personas/17_theoretical_econometrician.md` |

**Context overflow management** follows the resolve-at-lowest-level principle. Sub-agents (workers, verifiers, criticizers) that exceed their context capacity write partial state to an overflow file and request respawn from their manager (Tier 1 — fully autonomous). Stage managers that exhaust their own context write a manager checkpoint report and request respawn from the Principal (Tier 2 — fully autonomous). Only when the Principal itself is constrained does the pipeline pause for a Tier 3 session checkpoint (`/checkpoint`), which requires the researcher to start a new session. Most overflows resolve at Tier 1 or 2 without any researcher involvement.

**Researcher input detection** follows the same delegation principle. The Principal performs only lightweight detection (directory listing + manifest diff, or conversational signal recognition) and spawns an input processor agent to handle all substantive processing. The agent reads file contents, classifies inputs, copies files to routing destinations, updates domain rules, checks for contradictions, assesses stage impact, and writes a structured report. The Principal reads only the report and acts on it. This ensures researcher inputs are never missed while keeping the Principal's context clean for orchestration.

**Researcher interaction standard**: When any agent communicates with the
researcher and expects a response, it presents structured, numbered options
whenever the set of reasonable responses is finite or meaningfully enumerable.
This applies to phase gate approvals, escalation resolutions, cross-phase
iteration decisions, structural model decisions, and any other decision point.
The researcher may always override with free text. The full specification is in
`00_admin/principal/interaction_protocol.md`.

---

## Three-Phase Execution Loop

Each stage follows an iterative loop:

```
┌─────────────────────────────────────────────────┐
│                IMPLEMENTATION                    │
│  Manager decomposes tasks → Workers execute    │
└──────────────────┬──────────────────────────────┘
                   ▼
┌─────────────────────────────────────────────────┐
│                VERIFICATION                      │
│  Verifiers check correctness & accuracy          │
│  ┌─ Issues found? → Return to Implementation    │
│  └─ No issues? → Proceed to Improvement          │
└──────────────────┬──────────────────────────────┘
                   ▼
┌─────────────────────────────────────────────────┐
│                IMPROVEMENT                       │
│  Criticizers examine methodology & outputs       │
│  ┌─ Improvements identified? → Return to Impl.  │
│  └─ No improvements? → Stage Complete            │
└─────────────────────────────────────────────────┘
```

**Manager's inter-cycle role**: The manager is not a passive relay between phases — it is a strategic decision-maker at each transition in the loop. At the Verification → Implementation return, the manager reads verifier feedback, triages by severity, distinguishes genuine issues from false positives, and designs the scope of the fix (targeted patch vs. re-decomposition of the task). At the Improvement → Implementation return, the manager evaluates criticizer feedback against feasibility and stage scope, determines what is actionable within-stage vs. what would require upstream changes (flagged for potential Principal escalation), prioritizes competing criticisms, and decides the shape of the next cycle. Throughout, the manager maintains awareness of cumulative progress — are cycles making substantive headway, or are the same issues recurring? This cumulative awareness is what makes the diagnostic checkpoint (see Convergence Rules) meaningful rather than mechanical.

**Two-tier verification**: Within the Implementation phase, subtasks receive **verification only** before integration. When the manager decomposes a stage into subtasks and workers execute them, each completed subtask is checked for correctness — does it meet the manager's specification, does the code run, are outputs correct? This catches bugs, data construction errors, and coding mistakes early, before they compound across subtasks or propagate into stage-level review.

Criticism is not conducted at the subtask level. Criticizer judgments — methodology, robustness, identification strategy, research design — require seeing how subtasks fit together as integrated stage output. A criticizer reviewing one subtask in isolation might flag an issue handled by another subtask, or miss problems that only emerge from the interaction between subtasks.

The stage-level Verification → Improvement cycle then operates on integrated outputs. Stage-level verifiers see cleaner input because obvious correctness errors were already caught at the subtask level.

**Selective parallelism**: The manager's default posture is skeptical —
it assumes most tasks benefit from parallel exploration. During
decomposition, the manager classifies each subtask into a parallelism
tier:

- *High-divergence* tasks (large solution space, creative or strategic)
  are delegated to a task lead, which spawns **15 workers** with
  deliberately diverse approaches. This is the default for any task
  involving design choices, strategy, framing, or specification.
- *Medium-uncertainty* tasks (bounded solution space, multiple
  reasonable approaches) are delegated to a task lead, which spawns
  **10 workers** with varied approaches. This is the default for
  analytical tasks with non-trivial configuration choices.
- *Convergent* tasks (single unambiguous execution path, purely
  mechanical) are handled by a single worker directly. This is the
  exception, reserved for tasks like "compute these exact summary
  statistics" or "reformat this table." **When in doubt, the manager
  routes through a task lead.**

Each worker under a task lead runs its own internal verification–
criticism loop using a manager-specified subset of personas (typically
2–3). The task lead synthesizes the best elements across worker outputs
into a single deliverable, which then enters the normal subtask
verification flow. The full persona squad still operates at the stage
level on integrated output, providing a second quality layer on the
synthesized result.

The manager specifies *diversity dimensions* — what should vary across
workers — to ensure genuine approach diversity rather than N copies of
the same output. With 10–15 workers, effective diversity requires
specifying multiple orthogonal dimensions (e.g., "vary functional form
× sample restriction × control set" rather than just "try different
functional forms"). Vague dimensions produce correlated outputs and
waste the parallelism.

### Convergence Rules

Convergence operates at two distinct levels — within-stage and cross-stage — each with its own logic and safeguards.

#### Within-Stage Convergence (Manager-managed)

The within-stage loop (Implementation → Verification → Improvement) is governed by four mechanisms:

1. **Substantive completion**: Verifiers find no correctness issues and criticizers identify no improvements above the significance threshold → stage complete. This is the normal exit.
2. **Diminishing returns threshold**: If criticizers only identify minor or cosmetic improvements (below a significance threshold defined by the manager), the stage is declared complete.
3. **Diagnostic checkpoint**: After **N full cycles** (configurable; default 20), the manager must pause and perform a structured diagnosis. Each cycle in the loop involves substantive feedback from verifiers and criticizers — these are not mindless repetitions — but if N cycles of substantive review have not resolved an issue, the problem is almost certainly not one that an (N+1)th pass of the same kind will fix. The manager diagnoses which category the non-convergence falls into:
   - **(a) Within-stage implementation difficulty** — the manager has not yet found the right approach, but the problem is solvable within this stage. The manager re-approaches (different decomposition, different method, additional personas) and continues iterating. There is no hard limit on further iterations after the checkpoint, provided the manager has identified a productive new path.
   - **(b) Recurring root cause pointing upstream** — the same feedback keeps surfacing because the problem originates in an upstream stage's output or a cross-stage design decision. The manager escalates to the Principal with a diagnosis, and the Principal triggers the appropriate cross-stage feedback loop.
   - **(c) Genuine design disagreement requiring human judgment** — the non-convergence reflects a trade-off or ambiguity that cannot be resolved by further iteration at any level. The manager escalates to the Principal, who escalates to the researcher with a full account of the competing positions and what has been tried.
   The checkpoint is a mandatory strategic pause, not a termination point. Its purpose is to force the manager to step back and diagnose *why* convergence has not been achieved, rather than continuing to cycle without strategic reassessment.
4. **Human override**: The researcher can approve, reject, or redirect at any human gate — or at any point during execution.

#### Cross-Stage Convergence (Principal-managed)

Cross-stage iterations are not subject to a numerical cap. Each cross-stage intervention — the Principal re-opens an upstream stage, triggers a feedback loop, re-scopes a stage — changes the conditions under which within-stage loops run, so each is a genuinely new situation rather than a repetition.

The Principal has a **self-diagnostic obligation**: if the Principal triggers cross-stage iteration back to the **same upstream stage** for the **same root cause** more than **five times**, this signals that the problem requires human judgment or has a fundamental design issue that further iteration will not resolve. The Principal escalates to the researcher with a full account of the recurring problem, what was tried in each round, and why it has not resolved. This is not a general cap on cross-stage iteration — many different cross-stage loops addressing different issues are expected and fine — it is a check against circular revisitation of one unresolved problem.

#### Escalation Protocol

Issues are resolved at the lowest level possible before escalating:

- **Stage Manager** attempts resolution first: re-decomposes the task, spawns additional personas, tries alternative approaches. When the diagnostic checkpoint is triggered, the manager diagnoses the category of non-convergence and either continues (within-stage path found) or escalates with a specific diagnosis.
- If the manager cannot resolve → **Project Principal** intervenes: triggers cross-stage feedback loops, re-scopes the stage, reassigns resources, or restructures the approach.
- If the Principal cannot resolve → **escalates to the researcher** with a full summary of the issue, what was attempted, and why it failed. The pipeline does not blindly proceed, but the researcher is a last resort, not a first response.
- **Escalation triggers are explicit**: the manager escalates when within-stage diagnosis points to a cross-stage root cause or a design-level disagreement; the Principal escalates when repeated cross-stage intervention on the same root cause fails to resolve the problem.

---

## Cross-Stage Iteration

The pipeline is **not purely sequential**. The following feedback loops are expected and supported:

- **Stage 5 → Stage 4**: Data profiling may reveal data issues (e.g., unexpected types, corrupted columns, undocumented coding) that require re-cleaning or additional data acquisition work.
- **Stage 7 → Stage 1**: Data exploration may reveal that the original question needs refinement.
- **Stage 7 → Stage 5**: Exploration may reveal the need for additional profiling — e.g., profiling a derived variable or a subpopulation not covered in the initial scan.
- **Stage 7 → Stage 6** (lightweight): Exploration may surface domain questions that the domain rules do not cover. These are routed as domain corrections via `00_admin/researcher_inputs/domain_corrections/` rather than re-opening Stage 6.
- **Stage 8 → Stage 6** (via domain corrections): Reduced-form analysis may reveal domain knowledge gaps — e.g., an unexpected coefficient sign that the researcher can explain with institutional context not yet captured. Corrections are routed via `00_admin/researcher_inputs/domain_corrections/` and update `05_domain_knowledge/domain_rules.md`.
- **Stage 8 → Stage 7**: Reduced-form results may call for additional data exploration.
- **Stage 8 → Stage 9**: Reduced-form evidence shapes counterfactual design and model requirements — what counterfactuals are feasible, what variation the data supports, what mechanisms appear operative.
- **Stage 9 → Stage 2**: Counterfactual design may reveal literature gaps — model classes or counterfactual approaches not yet surveyed.
- **Stage 10 → Stage 9**: Model design difficulties (no tractable model satisfies the requirements) may require revising the counterfactual requirements or the modeling approach.
- **Stage 11 → Stage 8**: Structural estimates should be checked for consistency with reduced-form results; discrepancies trigger re-examination.
- **Stage 11 → Stage 10**: Estimation difficulties (non-convergence, weak identification) may require model revision.
- **Stage 12 → Stage 9**: Counterfactual execution reveals the design was incomplete — additional counterfactual scenarios are needed, or results are implausible for reasons traceable to the counterfactual specification.
- **Stage 13 → Any**: Drafting often surfaces gaps in analysis that require revisiting earlier stages.

The Project Principal manages these cross-stage iterations and ensures that changes propagate correctly through downstream stages.

Cross-stage iterations are not subject to a numerical cap — each intervention restructures the problem conditions under which within-stage loops run. The Principal's responsibility is to ensure each cross-stage loop is productive, addressing a diagnosed root cause rather than repeating a failed approach. The Principal's self-diagnostic obligation (see Convergence Rules) applies: if cross-stage iteration returns to the same upstream stage for the same root cause more than five times, the Principal escalates to the researcher rather than continuing to cycle.

### Source Acquisition

The Principal maintains a project-level source manifest at `docs/source_manifest.md`, updating it at each stage completion when the stage's completion report includes acquired sources. Stages 7–13 managers can spawn Source Acquisition Helpers (template: `.claude/templates/source_acquisition_helper.md`) to download external sources referenced as analytical dependencies during verification cycles. The helper writes acquired sources to `docs/references/{appropriate_subdirectory}/` (project-root directory — explicit cross-directory write grant) and logs provenance to the stage's `output/source_acquisition_log_v01.md`.

**Source classification**:

| Category | Download required? | Examples |
|----------|-------------------|----------|
| **Analytical dependency** | Yes — mandatory | Source informing a domain rule, KB entry, specification choice, identification strategy, or paper citation |
| **Methodological reference** | Yes, if not already in `docs/papers/` | Paper or technical document referenced to justify an estimation approach, test, or model choice |
| **Regulatory/institutional source** | Yes — mandatory | Government documents, agency rules, industry standards referenced in any stage |
| **Background context** | No — URL reference sufficient | General framing, persona reasoning context, common knowledge references |

**Decision rule**: If removing the source would weaken the evidentiary chain for any deliverable or KB entry, it must be downloaded.

Source acquisition is **mandatory** for analytical dependencies,
methodological references, and regulatory/institutional sources.
Managers scan all cycle outputs (worker, verifier, criticizer) for
external references — not just verifier/criticizer reports. Failures
to acquire mandatory sources are reported in the stage completion
report. Background context sources remain optional (URL reference
sufficient).

### Execution Trace

The pipeline maintains an append-only execution trace at `logs/execution_trace.md`
for researcher observability. Every agent — Principal, manager, task lead, worker,
verifier, criticizer, subtask verifier, and helper — appends a structured entry on
startup and completion. Each entry records a timestamp, stage number, agent role,
a short unique agent ID, the parent agent's ID, the task description, and a status
(STARTED, DONE, FAILED, or OVERFLOW).

The trace creates a parent chain: following Parent → Agent links reconstructs the
full agent hierarchy. The researcher can inspect the trace at any time via `/trace`
or by reading `logs/execution_trace.md` directly.

The trace file is a project-specific runtime artifact (read-write), not a pipeline
configuration file.

---

## State Management & Artifacts

All project artifacts are organized in a structured filesystem:

```
project/
├── DIRECTORY_STRUCTURE.md  # Canonical reference for the standardized directory convention
├── 00_admin/           # Research brief, progress logs, decision records
│   ├── project_brief.md    # Researcher's project specification (see below)
│   ├── output/             # Stage 1 scoping documents, decision records
│   ├── review/             # Stage 1 verification/criticism reports
│   ├── scratch/            # Stage 1 temp files
│   ├── checkpoints/        # Tier 3 session checkpoint files from /checkpoint
│   ├── personas/           # Detailed persona description files (see below)
│   ├── presentations/      # Slide decks, briefing memos, and draft session logs from /draft
│   ├── researcher_inputs/  # Mid-project inputs from the researcher (see below)
│   │   └── domain_corrections/  # Ongoing domain knowledge corrections (see below)
│   ├── meeting_logs/       # Meeting logs from /meeting sessions (see below)
│   │   └── raw/            # Raw audio files (gitignored)
│   ├── review_memos/       # Structured memos from /review sessions (see below)
│   └── status_reports/     # Principal's human-facing summary reports (see below)
├── 01_literature/      # Bibliography, positioning memo
│   ├── output/             # Deliverables: bibliography, positioning memo
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 02_data_raw/        # Raw data files (read-only after acquisition)
│   ├── docs/               # Data documentation from external sources
│   ├── code/               # Deep research scripts
│   ├── output/             # Feasibility report, documentation digest
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 03_data_clean/      # Cleaned datasets, codebook, data pipeline scripts
│   ├── code/               # Cleaning pipeline scripts
│   ├── output/             # Codebook, cleaned datasets
│   ├── tables/             # Variable definition tables
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 04_data_profile/    # Data profiling scripts, profile document, tables
│   ├── code/               # Profiling pipeline scripts
│   ├── output/             # data_profile.md
│   ├── tables/             # Frequency tables, correlation matrices, distribution stats
│   ├── figures/            # Distribution plots (if generated)
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 05_domain_knowledge/ # Domain rules document, adversarial extraction record
│   ├── output/             # Domain rules, provenance log
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 06_exploration/     # Data exploration and descriptive analysis
│   ├── code/               # Exploration scripts, figure generation
│   ├── output/             # Exploration report, documentation overlay, anomaly logs
│   ├── figures/            # Distribution plots, trends, correlations
│   ├── tables/             # Summary statistics, cross-tabulations
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 07_reduced_form/    # Reduced-form analysis
│   ├── code/               # Estimation scripts, robustness checks
│   ├── output/             # Results memo
│   ├── figures/            # Coefficient plots, event studies
│   ├── tables/             # Robustness tables, regression output
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 08_counterfactual_design/  # Counterfactual specification, model requirements
│   ├── output/             # Design document, model requirements, model survey
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 09_model/           # Theoretical framework, proofs, derivations
│   ├── output/             # Model document, proofs, derivations
│   ├── figures/            # Model diagrams (optional)
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 10_structural/      # Structural estimation
│   ├── code/               # Estimation code, diagnostics
│   ├── output/             # Results, convergence diagnostics
│   ├── figures/            # Diagnostic plots, parameter distributions
│   ├── tables/             # Parameter estimates, sensitivity analysis
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 11_counterfactual/  # Counterfactual execution and policy analysis
│   ├── code/               # Simulation scripts, welfare computation
│   ├── output/             # Counterfactual report, welfare analysis
│   ├── figures/            # Policy effect plots, distributional impact
│   ├── tables/             # Counterfactual results, welfare tables
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
├── 12_paper/           # Paper drafting and revision
│   ├── drafts/             # Versioned paper drafts
│   ├── figures/            # Publication-formatted figures
│   ├── tables/             # Publication-formatted tables
│   ├── appendices/         # Technical appendices, proofs
│   ├── review/             # Verification/criticism reports
│   └── scratch/            # Temp files
└── logs/               # Agent interaction logs, verification reports
```

- **Standardized directory structure.** All stage directories follow the subfolder convention defined in `DIRECTORY_STRUCTURE.md`. Only configuration and state files live at the stage root; all outputs go in subfolders (`code/`, `output/`, `figures/`, `tables/`, `review/`, `scratch/`).
- **Every stage produces versioned outputs.** Managers maintain a changelog.
- **Code must be reproducible and persisted.** All analysis scripts must be saved to the stage's `code/` subdirectory as runnable files. Every analytical result — table, figure, statistic, or finding — must be traceable to a saved script that can reproduce it. Ad-hoc Bash analysis without script persistence is not permitted.
- **Content must be locally preserved.** All externally acquired content — papers, documentation, deep research reports, regulatory sources — must be saved to the appropriate `docs/` subdirectory within the acquiring stage's directory (or `docs/references/` at project root for cross-stage acquisitions). An external source that is cited but not locally preserved is a critical gap. Provenance (source URL, date, completeness) must be logged alongside every acquisition.
- **Decision records**: Major methodological choices (identification strategy, sample restrictions, model assumptions) are documented with rationale.
- **Project brief**: Before work begins, the researcher provides a project specification at `00_admin/project_brief.md` using the project brief template. This document defines the research question, data sources, identification strategy, institutional context, and other project-specific details that contextualize the generic pipeline for a specific study. The Project Principal reads the full brief at startup and is the primary consumer of all nine sections. The Principal uses the data source identifiers (Section 3) and domain identifiers (Section 4) in the brief to query the knowledge bank for prior knowledge relevant to this project (see Cross-Project Knowledge Bank below). When spawning a Stage Manager, the Principal distills a stage-relevant subset of the brief — selecting the sections and details that manager needs rather than passing the entire document. The Principal determines the relevant subset at runtime based on the stage's function and scope. If a manager encounters a situation requiring broader project context not included in its initial briefing, it requests the additional information from the Principal, who provides the relevant material from the brief or from other project artifacts.
- **Rich handoff for tightly coupled stages**: The Principal's default protocol is to distill a relevant subset of upstream context when spawning a manager. However, when a downstream stage has a tight analytical dependency on an upstream stage — meaning the downstream manager needs to repeatedly reference upstream findings during its work, not just receive a one-time summary — the Principal provides the full upstream output artifacts at manager startup and grants standing access to the upstream stage folder. The Principal still contextualizes the handoff, but the downstream manager is not restricted to the distillation. Three rich-handoff pairs are designated by default: **Stage 7 → Stage 8** (reduced-form analysis requires continuous reference to exploration outputs), **Stage 8 → Stage 9** (counterfactual design depends on the full texture of reduced-form evidence to assess what counterfactuals are feasible and what mechanisms are operative), and **Stage 9 → Stage 10** (structural model design needs continuous reference to the counterfactual requirements and literature model survey from Stage 9). Additional rich-handoff pairs may be designated in the project brief if the research design warrants it.
- **Stage logs**: Each manager maintains a single `stage_log.md` in their stage folder (e.g., `07_reduced_form/stage_log.md`). The log is append-only and structured in two parts: a running summary at the top, updated each cycle with cumulative status, and chronological cycle entries below — one block per Implementation → Verification → Improvement cycle recording what was attempted, what verification found, what was changed, and key decisions. This is the manager's working record — detailed enough for the manager to reload context across cycles and for the human researcher to inspect if needed. On stage completion, the manager moves detailed cycle entries from `stage_log.md` to `stage_log_archive.md` in the same folder. Only the running summary remains in `stage_log.md`, keeping the active log compact for downstream agents that need to read completed-stage status without loading the full iteration history.
- **Principal reports**: The Project Principal produces human-facing summary reports in `00_admin/status_reports/`, one file per report. Reports are generated at defined moments: phase gates, escalations to the researcher, or on researcher request. Each report provides a high-level narrative of progress, key decisions made, current status, and any items requiring human input. At phase gates, the report includes a summary of knowledge bank contributions made during that phase — what entries were added or updated, to which data sources or domains, and at what confidence level. The Principal synthesizes across stage logs to produce these, keeping them concise and oriented toward what the researcher needs to know. The researcher can amend, retract, or flag knowledge bank entries at phase gates; this is lightweight oversight, not per-entry approval.
- **Researcher inputs**: The researcher may provide mid-project inputs at any point — a relevant paper, a noticed data feature, a correction to the structural model, external documentation, etc. All inputs are placed in `00_admin/researcher_inputs/` with descriptive filenames indicating content and relevance (e.g., `correction_structural_model_2025-02-12.md`, `data_codebook_census_acs.pdf`). **Domain corrections** — corrections or supplements to domain knowledge — are additionally copied to `00_admin/researcher_inputs/domain_corrections/` and used to update `05_domain_knowledge/domain_rules.md`. The Project Principal routes each input to the relevant manager(s) and triggers the appropriate response.
- **Researcher input auto-detection**: The Principal proactively scans for new researcher inputs at every pipeline entry point (`/run-project`, `/run-phase`, `/run-stage`). A processed manifest (`00_admin/researcher_inputs/_processed_manifest.md`) tracks which files have been processed. New files are handled by a spawned input processor agent that classifies, routes, checks for contradictions against verified findings, and produces a structured report — the Principal never reads the file contents directly. The Principal also monitors the researcher's messages during interactive sessions for inline corrections or references to new materials, formally capturing them and processing them through the same agent-delegation pattern. This ensures that researcher inputs are never silently missed, whether provided as files between sessions or as conversational corrections during a session.
- **Review memos**: The researcher may conduct review sessions at any point using `/review` — a read-only conversational mode for exploring and interpreting existing results. Each session produces a structured memo saved to `00_admin/review_memos/review_memo_YYYY-MM-DD_HH-MM.md`. Memos contain topics discussed, key takeaways, open questions, and actionable items tagged by pipeline stage (e.g., `[Stage 8]: Re-run with state fixed effects`). The Project Principal discovers new memos at startup (step 6b of the startup protocol), using a processed manifest (`00_admin/review_memos/_processed_manifest.md`) to skip previously processed memos, and treats actionable items as researcher directives — equivalent in authority to phase gate feedback or escalation resolutions. If an actionable item targets a completed stage, the Principal follows the standard cross-stage iteration rules. Review memos are never deleted; they form a historical record of the researcher's interpretive engagement with results.
- **Presentations and draft session logs**: The researcher may conduct draft sessions at any point using `/draft` — a collaborative mode for producing slide decks or briefing memos from existing pipeline results. Each session saves deliverables to a per-deliverable subdirectory under `00_admin/presentations/` (e.g., `00_admin/presentations/seminar_slides_2026-03-07/` containing the `.tex`/`.md` source, compiled PDF, and a `figures/` directory with copies of referenced figures). A draft session log is saved at the top level (`00_admin/presentations/draft_session_log_YYYY-MM-DD_HH-MM.md`). Session logs record the presentation context (audience, occasion, goal, time constraint), the outline, figures used, and — critically — any deferred analysis requests tagged by pipeline stage (e.g., `[Stage 7]: Create a binned scatter plot of X vs Y`). The Principal discovers new session logs at startup (step 6b), using a processed manifest (`00_admin/presentations/_processed_manifest.md`) to skip previously processed logs, and treats deferred analysis requests identically to review memo actionable items. Presentations and session logs are never deleted.
- **Meeting logs**: The researcher may conduct meeting sessions at any point using `/meeting` — a mode for recording, transcribing, and producing project-aware meeting notes from advisor meetings, collaborator discussions, or any other project-relevant conversation. Each session produces a structured meeting log saved to `00_admin/meeting_logs/meeting_log_YYYY-MM-DD_HH-MM.md`. Logs contain a meeting summary, key decisions, pipeline-relevant insights, data leads, actionable items tagged by pipeline stage (e.g., `[Stage 8]: Switch to staggered DiD`), open questions, discussion notes, and a full transcript in a collapsed block. The Project Principal discovers new logs at startup (step 6b of the startup protocol), using a processed manifest (`00_admin/meeting_logs/_processed_manifest.md`) to skip previously processed logs, and treats actionable items identically to review memo actionable items — as researcher directives with equivalent authority. Meeting logs are never deleted; raw audio files are retained in `00_admin/meeting_logs/raw/` (gitignored).
- **Session checkpoints**: When the Principal's context is constrained (or the researcher invokes `/checkpoint`), a comprehensive checkpoint is saved to `00_admin/checkpoints/`. Checkpoints capture not just pipeline position but in-flight reasoning, verification/criticism patterns, researcher preferences, and judgment calls — the "soft state" that doesn't exist in any structural artifact. On resumption, the startup protocol triangulates ground truth from git + stage logs + filesystem (as always) and supplements it with the checkpoint's soft state. Checkpoints are part of a tiered overflow protocol: sub-agent overflows (Tier 1) are handled by the stage manager, manager overflows (Tier 2) are handled by the Principal, and only Principal-level overflows (Tier 3) produce a full checkpoint and require the researcher to start a new session. See `/checkpoint` for the complete protocol.
- **External source materials**: Materials from external sources (data documentation, codebooks, reference papers) are routed into the existing folder that best matches their content — data documentation to `02_data_raw/docs/`, reference papers to `01_literature/`, etc. — rather than stored in a separate location.
- **Version control (git)**: The project uses a hybrid versioning approach. Day-to-day cycle work uses filesystem versioning (versioned output filenames within stage folders) — agents do not interact with git during routine Implementation → Verification → Improvement cycles. Git provides cross-project snapshots at structural moments, with the Project Principal as the sole committer. No other agent touches git. Commits are triggered at four defined points: (1) **Stage completion** — when a manager reports convergence, the Principal commits the full project state with message format `stage-complete: Stage N — [Stage Name]`; (2) **Phase gate approval** — when the researcher approves a phase gate, the Principal commits and tags (tag convention: `phase-a-approved`, `phase-b-approved`, `phase-c-approved`, `phase-d-approved`); (3) **Escalation resolution** — when a significant cross-stage issue or researcher escalation is resolved, the Principal commits the post-resolution state; (4) **Principal reports** (discretionary) — the Principal may commit when generating a status report, unless it coincides with another trigger. Git enables atomic rollback: the Principal can restore any stage or the entire project to a prior committed state when downstream stages discover upstream problems, when phase-level revision is needed, or when selective rollback of individual stages is required.
- **Knowledge bank version control**: The knowledge bank lives in a **separate git repository**, independent of any project repository (see Cross-Project Knowledge Bank below). The Project Principal is the sole committer to the knowledge bank repo, maintaining the same discipline as the project repo. Knowledge bank commits are triggered when the Principal accepts knowledge bank contributions at stage completion. Commit message convention: `kb-update: [project-name] Stage N — [brief description of contributions]`. The separate repository enables independent version history, rollback of knowledge bank entries without affecting any project, and sharing across machines or collaborators. Each project's configuration specifies the knowledge bank path (e.g., in `CLAUDE.md` or environment variable): `knowledge_bank_path: /path/to/knowledge_bank`. If the path does not exist or is empty, the project runs without prior knowledge (first-project behavior).
- **Manager startup/reload procedure**: When a manager begins or resumes work, it follows a structured reload procedure that establishes ground truth by verifying actual state — not just reading a log and trusting it. Two cases:
  - **Case A — Mid-stage reload** (e.g., after context overflow): The manager reads its `stage_log.md` (running summary at top for current state, recent cycle entries for detail), verifies filesystem state against the log (do referenced outputs exist? are version numbers consistent? are there files newer than the last log entry?), reconciles any discrepancies, and resumes. Knowledge bank context provided at manager startup does not need refreshing during mid-stage reload — KB entries are added at stage completion, not during cycles. This is self-contained within the stage folder and does not involve git.
  - **Case B — Starting a new stage or Principal reload**: The agent checks the most recent git commits to identify the last structural event (which stage completed, which phase was approved), reads the relevant stage log(s) for any work done since the last commit, and verifies filesystem state against both the committed state and the log narrative. Three sources are triangulated: the git-committed state, the stage log narrative, and the actual filesystem. Any discrepancy among the three is flagged for investigation rather than silently proceeding. For Principal reloads specifically, the Principal also re-reads the knowledge bank repository to pick up any entries that may have been committed since the Principal's last context load (relevant if the Principal reloads mid-project after a crash or context overflow).

---

## Cross-Project Knowledge Bank

The knowledge bank is a persistent, cross-project repository of accumulated knowledge about data sources and empirical domains. It addresses the problem that each project in the current design starts as a blank slate — forcing the system to rediscover data quirks, institutional facts, and empirical lessons that were already learned in prior work. The knowledge bank lives outside any individual project and is shared across all projects by the same researcher.

### Design Principles

The knowledge bank balances two competing pressures: it must be **comprehensive enough** to save future projects from rediscovering hard-won lessons, and **curated enough** that it does not become a noisy dumping ground or a source of stale information that propagates uncritically. Every protocol below is shaped by this tension. Knowledge bank entries are **priors to verify**, not **facts to assume** — especially entries marked `preliminary`.

### Repository Structure

The knowledge bank is organized into two top-level directories — one for data sources, one for empirical domains — plus a master index.

```
knowledge_bank/
├── data_sources/
│   ├── {source_name}/                 # e.g., census_acs/, compustat/, psid/
│   │   ├── overview.md                # What the data is, coverage, access terms, vintages
│   │   ├── variable_notes.md          # Variable-level quirks, coding conventions, known issues
│   │   ├── sample_construction.md     # Lessons on building analysis samples
│   │   ├── merge_and_linkage.md       # Join keys, match rate expectations, gotchas
│   │   ├── quality_and_measurement.md # Missingness patterns, measurement error, top-coding, heaping
│   │   └── changelog.md              # Contribution history (what was added, by which project, when)
│   └── .../
├── domains/
│   ├── {domain_name}/                 # e.g., us_health_insurance/, eu_carbon_markets/
│   │   ├── institutional_context.md   # How the market/system works, key actors, conventions
│   │   ├── regulatory_timeline.md     # Policy regime changes with effective dates
│   │   ├── measurement_norms.md       # How things are measured in this domain, industry conventions
│   │   ├── empirical_landscape.md     # What identification strategies work, what doesn't, common pitfalls
│   │   └── changelog.md              # Contribution history
│   └── .../
└── index.md                           # Master index: every source/domain with one-line description
```

**Rationale for separate files per topic**: Context management. When the Principal distills knowledge bank content for a Stage 4 manager doing data cleaning, it needs `variable_notes.md` and `merge_and_linkage.md` but not `empirical_landscape.md`. Separate files let the Principal and managers pull the relevant slice without loading everything.

**Data sources vs. domains**: These are distinct knowledge categories. Data source knowledge attaches to a dataset (variable coding, merge keys, missingness patterns) and transfers to any project using that data regardless of research question. Domain knowledge attaches to an empirical setting (institutional context, regulatory history, what identification strategies have been tried) and transfers to any project in that domain regardless of data source. A project typically draws from both: data source knowledge for its specific datasets and domain knowledge for its research setting.

**The `empirical_landscape.md` file under domains**: This is where Stage 8 and structural analysis lessons land — what identification strategies have been tried in this setting, what works, what doesn't and why, specification sensitivity patterns. It also accumulates knowledge about what **structural models** have been used in this domain — model classes, assumptions, extensions, what counterfactuals they addressed, and what worked or was problematic. The insight that "parallel trends are hard to defend for early-adopter states because of pre-trend divergence starting in 2008" is domain knowledge, not data source knowledge. Similarly, "BLP-style demand models in this market require random coefficients on price to generate reasonable substitution patterns" is domain knowledge about structural modeling.

**Directory naming**: Source and domain directories use lowercase, underscore-separated canonical names (e.g., `census_acs`, `us_health_insurance`). The project brief specifies these identifiers in Sections 3 and 4, and the Principal uses them to locate the correct knowledge bank directories at startup. If no directory exists for a source or domain, the Principal creates it when the first contribution is made.

### Entry Format

Every knowledge bank entry follows a consistent structure within its file. Entries that say "variable X has issues" are nearly useless; entries that explain the issue, its consequences, and how to handle it save real work.

```markdown
### [Descriptive title]
- **Source project**: [project name or ID]
- **Contributing stage**: [e.g., Stage 7 — Data Exploration]
- **Date**: [YYYY-MM-DD]
- **Confidence**: [established / preliminary]
- **Entry**:
  [The substantive content — specific, self-contained, written to be useful
  without access to the originating project.]
- **Context**: [Any conditions or caveats on when this applies — e.g.,
  "Applies to ACS vintages 2005–2018; not verified for post-2019 redesign."]
```

**Confidence levels**:
- `established`: The finding survived full verification and criticism in the originating project. Future managers should treat this as a strong prior.
- `preliminary`: Well-supported by a single project or a single pass, but not yet corroborated across projects. Future managers should verify before relying on it.
- `unresolved`: Exhaustive pre-answer enrichment plus researcher review could not confirm or deny the finding. Downstream stages treat as hypothesis, not fact. Excluded from the KB. A downstream resolution upgrade mechanism (see Cross-Stage Iteration) allows later evidence to upgrade confidence.

**The Context field**: Critical for preventing overgeneralization. A merge gotcha that applies to a specific data vintage, or a regulatory fact that changed in 2015, must be bounded. Entries without explicit context bounds are treated as potentially overbroad.

### Contribution Protocol

**Guiding principle**: Knowledge bank contributions are **post-convergence artifacts**, not running notes. Intermediate findings from cycle 3 of a 15-cycle verification loop do not enter the knowledge bank. Only findings that have survived the stage's full verification-criticism loop are candidates.

**Who contributes and when**: Contributions align with stage completion. The natural contribution points by stage:

| Stage | Contribution targets | Knowledge type |
|-------|---------------------|----------------|
| Stage 3 — Data Validation | `data_sources/{source}/overview.md` | Access logistics, documentation quality, coverage assessment. Marked `preliminary` unless confirming existing entries. |
| Stage 4 — Data Acquisition | `data_sources/{source}/variable_notes.md`, `merge_and_linkage.md`, `sample_construction.md` | Variable coding quirks, merge key issues, sample construction lessons. Highest-value contribution point for data knowledge. |
| Stage 5 — Data Profiling | `data_sources/{source}/quality_and_measurement.md`, `data_sources/{source}/variable_notes.md` | Distributional anomalies, missingness patterns, data quirks discovered during profiling. |
| Stage 6 — Domain Knowledge Elicitation | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` | Institutional facts, measurement conventions, domain knowledge extracted and verified through elicitation. |
| Stage 7 — Data Exploration | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/institutional_context.md` | Distributional anomalies, missingness patterns, measurement quirks. Also institutional patterns discovered through data (e.g., seasonal volume spikes due to policy cycles). |
| Stage 8 — Reduced-Form | `domains/{domain}/empirical_landscape.md` | Identification strategies tried, what worked, what failed and why, specification sensitivity patterns. Highest-value contribution point for domain knowledge. |
| Stage 9 — Counterfactual Design | `domains/{domain}/empirical_landscape.md` | Counterfactual approaches evaluated, which model classes were considered, feasibility assessments, sufficient-statistics applicability. Contributes to the structural modeling and counterfactual knowledge within the empirical landscape. |
| Stages 10–12 — Structural | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/empirical_landscape.md` | Model-relevant institutional features, moments and sufficient statistics the data can or cannot support, structural model performance (fit, estimation difficulties, counterfactual plausibility). |

**Contribution workflow**:

1. **Manager drafts**: At stage completion (after convergence), the manager drafts candidate knowledge bank entries as part of its completion report. These are concrete, self-contained entries formatted per the entry template above. The manager identifies which knowledge bank file each entry targets.
2. **Principal curates**: The Principal reviews candidates when processing the stage completion. The Principal filters on three criteria: (a) Does this generalize beyond this project? (b) Is it specific enough to be actionable? (c) Does it contradict or duplicate existing entries? The Principal accepts, revises, or drops each candidate.
3. **Principal commits**: Accepted entries are appended to the appropriate knowledge bank files. The relevant `changelog.md` is updated. The Principal commits to the knowledge bank repository with the standard commit message convention.
4. **Researcher reviews at phase gates**: The Principal's phase-gate status report includes a summary of knowledge bank contributions made during that phase. The researcher can amend, retract, or flag entries. This is lightweight oversight — the researcher is not approving every entry, but has visibility and veto power.

**Why not require researcher approval for every entry?** Because it would create a bottleneck that defeats the purpose. Most data knowledge entries ("this variable is top-coded at $99,999," "this merge key requires zero-padding to 5 digits") are factual and don't require human judgment. The Principal's curation is sufficient for these. The researcher's oversight at phase gates catches anything that slipped through.

### Consumption Protocol

**Principal startup**: When the Principal reads the project brief at project startup, it identifies the relevant data sources (Section 3) and domains (Section 4) by their canonical identifiers. The Principal reads the knowledge bank `index.md`, then reads the relevant source and domain directories. This prior knowledge becomes part of the Principal's project context — it knows what has been learned before about these data and settings.

**Manager startup — knowledge bank distillation**: When the Principal spawns a manager, it includes relevant knowledge bank entries in the distilled context, following the same logic as the existing context distillation protocol for the project brief. The Principal selects *which files* from the relevant knowledge bank directories to include, based on the stage's function:

| Stage | Knowledge bank files included in distillation |
|-------|-----------------------------------------------|
| Stage 1 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` — prior knowledge about identification strategies, structural models, counterfactual approaches, and institutional setting informs project scoping |
| Stage 2 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` — prior knowledge helps identify relevant literature, position the contribution, survey structural models used in the domain, and avoid re-treading known ground |
| Stage 3 | `data_sources/{source}/overview.md` for each candidate source |
| Stage 4 | `data_sources/{source}/variable_notes.md`, `merge_and_linkage.md`, `sample_construction.md` |
| Stage 5 | `data_sources/{source}/variable_notes.md`, `data_sources/{source}/quality_and_measurement.md` — prior data knowledge informs what to look for during profiling |
| Stage 6 | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` — KB domain knowledge helps identify gaps for adversarial extraction and avoids re-establishing baseline domain knowledge already captured |
| Stage 7 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/institutional_context.md` |
| Stage 8 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` |
| Stage 9 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md` — prior knowledge about structural models, counterfactual approaches, and institutional mechanisms informs counterfactual design and model requirements |
| Stage 10 | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` — prior knowledge about structural models used in this domain directly informs model design and departure justification |
| Stage 11 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` |
| Stage 12 | `domains/{domain}/institutional_context.md`, `domains/{domain}/regulatory_timeline.md` |
| Stage 13 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` |

These are defaults. The Principal may include additional files or omit irrelevant ones based on the specific project and stage context.

**Mid-stage consultation**: Managers can request additional knowledge bank entries from the Principal during execution, just as they can currently request additional project brief sections. If a Stage 7 manager discovers it is working with a data source that was not anticipated in the brief but has entries in the knowledge bank, it requests those entries from the Principal.

**Persona integration**: The following personas should draw on knowledge bank entries when deployed:
- **Data Auditor (2)**: Prior data knowledge from `data_sources/` should inform verification checks — known variable quirks, expected merge match rates, documented missingness patterns.
- **Identification Critic (7)**: Prior domain knowledge from `domains/{domain}/empirical_landscape.md` should inform criticism of the identification strategy — what has been tried before, known threats.
- **Methodologist (14)**: Prior domain knowledge about what estimation approaches have worked or failed in this empirical setting.
- **Domain Expert (15)**: This persona's core function is institutional knowledge. The knowledge bank `domains/` directory directly augments its capabilities, providing accumulated institutional context and empirical lessons from prior projects beyond what the project brief and Claude's training data supply.

### Staleness and Conflict Management

**Dating and bounding**: Every entry has a date and a context field. The context field specifies temporal and scope boundaries (e.g., "applies to CPS-ASEC 2003–2019," "pre-ACA regulatory environment"). When a manager consults knowledge bank entries, it checks whether the current project falls within the stated bounds. Out-of-scope entries are flagged rather than ignored — they are often useful as hypotheses to test, but should not be trusted without verification.

**Staleness threshold**: At project startup, the Principal flags any knowledge bank entries older than a configurable threshold (default: 2 years) as potentially stale, especially domain entries about regulatory environments or data entries about datasets known to undergo periodic redesigns. These entries are tagged with `[review suggested]` in the distilled context provided to managers, prompting verification rather than uncritical reliance.

**Contradiction protocol**: When a current project's findings contradict an existing knowledge bank entry:

1. The manager flags the contradiction in the stage log, noting the specific entry and the new evidence.
2. At stage completion, the contradiction is included in the candidate knowledge bank contributions.
3. The Principal updates the knowledge bank: either (a) amends the original entry with the new finding, adding a note about the discrepancy and the conditions under which each finding holds; or (b) downgrades the original entry's confidence to `preliminary` with a cross-reference to the new evidence.

The knowledge bank can contain entries in tension with each other — this is expected and desirable, as long as the conditions distinguishing them are documented. A finding that holds for one data vintage but not another, or for one subpopulation but not another, is more informative than a false consensus.

**Provenance tracking**: Every entry is attributable to a specific project via the `Source project` field. The `changelog.md` in each directory provides a full contribution history. This matters for two reasons: (a) if a project's findings are later revised, the researcher can trace which knowledge bank entries might need updating; (b) a future manager reading the knowledge bank can assess whether a lesson came from a context similar to its own.

### Exclusions — What Stays Out of the Knowledge Bank

The following do **not** belong in the knowledge bank:

- **Project-specific findings** that do not generalize. "Our DID estimate is 0.03" is a project finding. "Parallel trends are hard to defend for early-adopter states because of pre-trend divergence starting in 2008" is institutional knowledge.
- **Methodological preferences**. "We prefer clustered standard errors at the state level" belongs in a project brief. "Clustering at the state level with only 15 treated states produces severe under-rejection; wild cluster bootstrap is necessary" is knowledge bank material.
- **Unverified intermediate findings**. Only post-convergence contributions enter the knowledge bank.
- **Code snippets**. The knowledge bank is *knowledge*, not a code library. It records the *insight* ("this variable requires log transformation because of extreme right skew from top-coding at $999,999"), not the implementation. Reusable code belongs in a separate shared utilities repository if the researcher chooses to maintain one.

---

## Project Findings Ledger

The findings ledger (`00_admin/findings_ledger.md`) is a within-project,
cross-stage registry of empirical discoveries that downstream stages need to
know about. Unlike the knowledge bank (which is cross-project and captures
generalizable lessons), the ledger captures project-specific dead ends,
constraints, and opportunities that accumulate as the pipeline executes.

### Design Principles

The ledger is a **current-state document**, not a journal. When a finding is
resolved or superseded, the entry is edited in place — the stage log retains
the full historical narrative. This keeps the ledger concise enough that every
manager can read it at startup without context budget concerns.

### Enforcement Tiers

**Tier 1 — Strictly Enforced** (dead ends, binding constraints, researcher
directives): Managers must comply. Overriding requires Principal approval and
documented new evidence. The Ledger Compliance Auditor (Persona 18) checks
compliance at two points: pre-implementation (compliance memo) and during
verification (every cycle). A Tier 1 violation is always a critical finding.

**Tier 2 — Advisory** (opportunities, anomalies, preliminary findings):
Managers must acknowledge in their stage log. May override with logged
justification.

### Contribution Protocol

Managers write entries in real time as discoveries are made — no delay for
Principal curation. The strict entry template (see the ledger file) serves as
the quality gate. Entry IDs use stage-prefixed format: `F-S{NN}-{NNN}`.
Researcher directives use `F-R-{NNN}`.

### Edit Protocol

When a manager edits an existing entry:
1. Edit in place — update finding, implication, evidence, and date.
2. Log the edit in the manager's stage log — what it previously said, what it
   now says, and what evidence supports the change.
3. Researcher directives (`F-R-*`) can only be modified by the researcher via
   the Principal.

### Relationship to Other Mechanisms

| Mechanism | Scope | Content | Ledger Relationship |
|-----------|-------|---------|-------------------|
| Knowledge Bank | Cross-project | Generalizable lessons | Ledger entries may be promoted to KB at project end if they generalize |
| Domain Rules | Domain knowledge | Institutional/regulatory facts | Separate — domain corrections remain a distinct mechanism |
| Stage Logs | Per-stage | Everything that happened | Logs are the history; the ledger is the extracted, actionable current state |

---

## Efficiency Guidelines

- **Task granularity**: Managers should decompose stages into well-scoped, parallelizable subtasks to avoid redundant work.
- **Proportional scrutiny**: Not every subtask needs the full verification-improvement loop. Routine tasks (e.g., formatting, file organization) can use lightweight checks. High-stakes tasks (e.g., identification strategy, model specification) receive the full loop. **Stage 5 (Data Profiling)** is a lightweight, automated stage — its verification loop should be proportionally lighter than analytically complex stages like Stage 8 or Stage 11.
- **Context management**: Workers, verifiers, and criticizers should receive focused context — only the information relevant to their specific task, not the entire project history.
- **Parallel execution in Phase B**: Stage 6 runs after Stage 5 completes (Channel B enrichment requires the data profile). Stage 7 can begin its prep phase when Stage 5 completes, even if Stage 6 is still in progress. The Principal should exploit the Stage 5 → {Stage 6, Stage 7 prep} parallelism to reduce wall-clock time of Phase B.
- **Domain corrections routing**: When domain corrections arrive via `00_admin/researcher_inputs/domain_corrections/` during active stages, the Principal routes them efficiently: update `05_domain_knowledge/domain_rules.md`, then notify only currently active managers whose work depends on the affected domain rule(s). Completed stages are not re-opened for domain corrections unless the correction invalidates their outputs.
- **Knowledge bank overhead**: Knowledge bank contributions are proportional to what was learned. A stage that works with well-documented, familiar data and uses standard methods may contribute nothing to the knowledge bank, and that is fine. The contribution protocol should not create make-work — managers draft candidates only when they have genuinely generalizable lessons. For early projects where the knowledge bank is empty, contributions are a pure investment whose payoff comes in subsequent projects.
- **No random sampling**: All data work and analysis must use the full dataset. Agents must never use random sampling or subsampling to reduce data size — not for development, testing, profiling, exploration, or estimation. Dataset size is never a justification for random sampling; use chunked processing, efficient algorithms, out-of-core methods, or columnar formats instead. Random sampling is permitted only when it serves the analytical purpose (e.g., bootstrap, Monte Carlo simulation, cross-validation) and the researcher or Principal has explicitly authorized it.

---

## Failure Modes & Mitigations

| Failure | Response |
|---------|----------|
| **Data & Infrastructure** | |
| Data source inaccessible | Manager identifies and evaluates alternative sources autonomously. Escalates to Principal if no viable alternative is found; Principal searches for cross-stage workarounds. Researcher is consulted only if all options are exhausted. |
| Data quality far worse than expected (severe missingness, measurement error, coding errors discovered post-acquisition) | Stage 4/5/7 manager assesses whether cleaning, imputation, or sample restriction can recover a usable dataset. If not, Principal evaluates whether alternative data sources or a narrower research scope can salvage the design. Researcher consulted only if no viable path preserves the core research question. |
| Insufficient sample size for planned analysis | Manager runs power calculations and evaluates whether the design can be adapted (coarser treatment definition, pooled samples, alternative estimators with better small-sample properties). Principal considers whether supplementary data sources or a redesigned identification strategy can restore power. Researcher consulted only if the sample limitation is fundamental and requires changing the research question. |
| Dataset merge/linkage failure (low match rates, unexpected key mismatches) | Stage 4 manager diagnoses the mismatch (key formatting, coverage gaps, definitional inconsistencies), attempts alternative join strategies, and evaluates acceptable match-rate thresholds. If match rates remain too low, Principal assesses whether the analysis can proceed with the matched subsample or whether alternative data linkages exist. Researcher consulted only if the merge failure undermines the core empirical design. |
| Data documentation incomplete, missing, or contradicts actual data | Manager cross-references external documentation, reverse-engineers variable definitions from the data itself, and documents all assumptions. Principal triggers a re-evaluation of data feasibility (Stage 3) if undocumented features raise doubts about data reliability. Researcher consulted only if unresolvable ambiguities affect the credibility of the identification strategy. |
| Computational constraints (memory, runtime, disk space) | Manager optimizes the computational approach — chunked processing, more efficient algorithms, out-of-core methods, parallelization, columnar data formats, or query-based extraction of needed variables. **Random sampling or subsampling of data is not permitted as a response to computational constraints** — dataset size is never a justification for working with a random subset. If no computational optimization suffices, Principal evaluates whether the task decomposition can be restructured to reduce resource demands. Researcher consulted only if the constraint requires changing the estimation method or acquiring additional computational resources beyond the system's control. |
| Software/package dependency failure (unavailable packages, version conflicts, deprecated functions) | Worker implements alternatives using available libraries or writes custom implementations. Manager evaluates whether the alternative preserves methodological equivalence. Principal intervenes only if no equivalent implementation exists. Researcher consulted only if the dependency gap requires a change in methodology. |
| **Data Profiling & Domain Knowledge** | |
| Data profiling reveals unexpected data structure (e.g., variables not matching codebook, undocumented encoding, corrupted columns) | Stage 5 manager flags the discrepancy in the profile document and escalates to Principal. Principal triggers Stage 5 → Stage 4 feedback loop for re-cleaning or additional documentation. If the issue traces to raw data quality, Principal may trigger re-evaluation at Stage 3. Researcher consulted only if the data structure issue fundamentally undermines the research design. |
| Domain knowledge elicitation stalls (researcher unavailable or unresponsive) | Stage 6 manager documents what has been captured so far and signals the Principal. Principal assesses whether enough domain knowledge exists to proceed with Stage 7 (at minimum, from the project brief and knowledge bank). If critical domain knowledge is missing, Principal escalates to the researcher with a specific list of the most important unanswered questions. The pipeline does not block entirely — early Stage 7 prep can continue. |
| Adversarial extraction reveals Claude's domain knowledge is severely wrong | Stage 6 manager treats this as a high-value finding — the corrections become high-confidence domain rules. If the errors are pervasive enough to raise concerns about prior stages (e.g., Stage 2 literature review may have been conducted with incorrect domain assumptions), the manager flags this for the Principal. Principal evaluates whether upstream work needs revision. Researcher consulted only if the knowledge gap is fundamental enough to require re-scoping. |
| Domain correction arrives that invalidates completed analysis | Principal assesses which stages and outputs are affected. If the correction contradicts verified findings, the Principal presents the contradiction to the researcher (per the standard researcher input contradiction protocol). If the researcher confirms the correction, the Principal updates `domain_rules.md`, triggers targeted revisions in affected stages, and manages downstream propagation. Researcher is already involved by definition (they provided the correction). |
| Data profile and documentation digest contradict each other (profile shows patterns not mentioned in documentation, or documentation claims properties the data doesn't exhibit) | Stage 7 manager (producing the documentation overlay) flags the discrepancy explicitly. The overlay documents both what the codebook says and what the data shows, with a clear discrepancy flag. This is expected and valuable — documentation is often incomplete or outdated. The discrepancy itself becomes an exploration finding. |
| **Identification & Reduced-Form** | |
| Identification strategy fails (key assumptions violated — e.g., parallel trends fail, exclusion restriction implausible) | Stage 8 manager attempts alternative identification strategies. If unresolvable, Project Principal triggers re-scoping (back to Stage 1–2) and oversees the revision. Researcher is consulted only if re-scoping fundamentally changes the research question. |
| Weak instruments (first stage F-statistics below conventional thresholds) | Stage 8 manager searches for stronger instruments, tests alternative instrument constructions, and evaluates weak-IV-robust inference methods (Anderson-Rubin, conditional likelihood ratio). If instruments remain weak, Principal triggers re-evaluation of whether an IV approach is viable or whether the design should pivot to an alternative identification strategy. Researcher consulted only if the pivot fundamentally changes the research question. |
| Results not robust to reasonable specification alternatives | Stage 8 manager systematically maps the sensitivity — identifies which specifications drive instability and diagnoses why (sample composition, functional form, control set, clustering). Manager determines whether the fragility reflects a genuine specification issue (fixable) or a substantive finding (the effect is heterogeneous or context-dependent). Principal convenes cross-stage review if the fragility may trace to data construction (Stage 4–5) or exploration findings (Stage 7). Researcher consulted only if the robustness pattern cannot be interpreted without a fundamental design decision. |
| Null or inconclusive results across all specifications | Manager verifies the null is genuine (not an artifact of coding errors, data issues, or underpowered tests). Documents the null finding as a legitimate result. Principal evaluates whether the null finding is publishable as-is, whether alternative outcome variables or subgroup analyses are warranted, or whether the research question needs re-framing. Researcher consulted only if the path forward requires a judgment call about the project's viability. |
| **Counterfactual Design** | |
| Target counterfactuals are infeasible given the data and identification strategy | Stage 9 manager evaluates whether the counterfactual can be rescoped to match data availability, whether a sufficient-statistics approach can answer a related but feasible question, or whether additional data would make the counterfactual tractable. Principal triggers feedback to Stage 1 (re-scoping) if the counterfactual is fundamental to the project's contribution. Researcher consulted only if the infeasibility requires changing the project's core question. |
| No established model class in the literature can address the target counterfactual | Stage 9 manager evaluates whether the counterfactual can be decomposed into sub-questions answerable by known models, whether a sufficient-statistics approach bypasses the need for a full model, or whether a novel model is genuinely warranted (triggering the high-burden-of-proof path in Stage 10). Principal triggers feedback to Stage 2 if the literature survey may have missed relevant model classes. Researcher consulted only if the modeling gap is fundamental and the project must choose between a novel model and a different counterfactual. |
| Counterfactual design requires mechanisms the data cannot discipline | Stage 9 manager identifies which mechanisms lack empirical support and evaluates whether they can be calibrated from external sources, whether the counterfactual can be reframed to avoid the undisciplined mechanism, or whether sensitivity analysis over the mechanism can bound the answer. Principal coordinates with Stage 3 if additional data sources might provide the needed moments. Researcher consulted only if the mechanism gap cannot be bridged and fundamentally limits the counterfactual's credibility. |
| **Structural Modeling & Estimation** | |
| Structural model non-convergence | Stage 11 manager runs diagnostics, tests alternative starting values, simplifies estimation approach. If unresolvable, escalates to Stage 10 manager for model simplification. Principal coordinates the cross-stage iteration. Researcher is consulted only if the model requires a fundamental redesign. |
| Structural model underidentified (insufficient moments to recover parameters) | Stage 10/11 manager diagnoses which parameters are unidentified, evaluates whether additional moments can be added, whether parameters can be calibrated from external sources, or whether the model can be simplified to restore identification. Principal coordinates between Stage 10 (model design) and Stage 11 (estimation) if model restructuring is needed. Researcher consulted only if resolving underidentification requires changing the model's core economic content. |
| Structural model fits data moments poorly | Stage 11 manager evaluates which moments drive the poor fit and diagnoses whether the issue is in the model's mechanism, functional form, or parameterization. Escalates to Stage 10 manager for model revision if the fit problem is structural. Principal coordinates the iteration. Researcher consulted only if achieving adequate fit requires changing the model's core assumptions or adding mechanisms that alter the paper's contribution. |
| Reduced-form and structural results inconsistent | Project Principal convenes cross-stage review between Stage 8 and Stage 11 managers to diagnose and resolve the inconsistency. Principal adjudicates if managers disagree. Researcher is consulted only if the inconsistency cannot be resolved without changing the core research design. |
| Counterfactual simulations produce implausible results | Stage 12 manager diagnoses the source — parameter estimates, model extrapolation, simulation mechanics, or boundary behavior. Traces implausibility back to estimation (Stage 11), model design (Stage 10), or counterfactual specification (Stage 9) as appropriate. Principal coordinates cross-stage review. Researcher consulted only if the implausibility reflects a fundamental limitation of the model that requires redesign. |
| Numerical instability in estimation (ill-conditioned matrices, precision loss, optimizer sensitivity) | Stage 11 manager applies numerical remedies — rescaling, alternative optimizers, analytical vs. numerical derivatives, tighter convergence criteria, parameter transformation. If instability persists, evaluates whether the estimation method or model parameterization needs restructuring. Principal coordinates with Stage 10 if reparameterization requires model changes. Researcher consulted only if instability is inherent to the model and no computational remedy suffices. |
| Structural model departs excessively from literature baseline | Stage 10 manager and Methodologist/Theoretical Econometrician personas flag cumulative departures that make the model unrecognizable as a variant of an established class. Manager evaluates whether departures can be reduced by rethinking the counterfactual requirements (Stage 9) or whether each departure is genuinely necessary. Principal coordinates cross-stage review. Researcher consulted only if the project faces a fundamental choice between a novel model and a different counterfactual. |
| **Literature & Scope** | |
| Key contribution pre-empted by existing work | Stage 2 manager (or Principal, if discovered later) assesses the degree of overlap: exact replication vs. partial overlap. Evaluates differentiation strategies — alternative data, extended model, different policy context, improved identification. Principal re-scopes the project's contribution if needed. Researcher consulted only if the overlap is substantial enough that the project's viability is in question. |
| Scope creep (project expands beyond tractable bounds during iteration) | Principal monitors cumulative scope and enforces boundaries. When scope creep is detected, Principal evaluates which extensions are essential vs. deferrable, trims non-essential branches, and resets the working scope. Researcher consulted only if the essential scope exceeds what the system can feasibly deliver. |
| **Cross-Stage & System** | |
| Within-stage diagnostic checkpoint triggered without convergence | Manager performs structured diagnosis to determine the category of non-convergence: (a) within-stage implementation difficulty → manager re-approaches with a different decomposition or method and continues iterating; (b) recurring feedback pointing to a cross-stage root cause → manager escalates to Principal with diagnosis, Principal triggers the appropriate cross-stage feedback loop; (c) genuine design disagreement → Principal escalates to researcher with full account of the competing positions and what has been tried. |
| Downstream stage discovers upstream output is inadequate | Downstream manager documents the specific deficiency and what is needed. Principal triggers the appropriate cross-stage feedback loop, re-opens the upstream stage with targeted scope, and ensures the fix propagates through all affected downstream stages. Researcher consulted only if the upstream revision would require re-doing a phase that has already received human approval. |
| Conflicting feedback from verification/criticism personas | Manager evaluates the substance of each position, determines which feedback is more methodologically grounded, and makes a documented judgment call. If the conflict is fundamental (not a matter of emphasis), Principal reviews the manager's reasoning. Researcher consulted only if the conflict involves a core design trade-off that requires human judgment. |
| Agent context window overflow (task exceeds single-agent capacity) | Handled via tiered overflow protocol. **Tier 1**: Sub-agent writes partial state to overflow file, parent (manager) respawns it with saved state — fully autonomous. **Tier 2**: Manager writes checkpoint report, Principal respawns it — autonomous, no researcher involvement. **Tier 3**: Principal runs `/checkpoint`, researcher starts new session. Each tier only escalates to the next when the handler itself is also constrained. If a task cannot be meaningfully continued even after respawn, the parent restructures the approach (narrower scope, staged processing, file-based intermediate handoffs). |
| **Writing & Integration** | |
| Paper draft reveals logical or analytical gaps | Stage 13 manager identifies which earlier stage the gap traces to and triggers a targeted cross-stage feedback loop (Stage 13 → relevant stage). Principal coordinates if multiple stages are affected. Researcher consulted only if filling the gap requires new analysis that changes the paper's scope or contribution. |
| Researcher input contradicts or invalidates completed work | Principal assesses the scope of impact — which stages and outputs are affected. If the Principal identifies a **specific contradiction** between the researcher's input and verified project findings (i.e., findings that have survived the stage's full verification-criticism loop), the Principal **pauses before acting** and presents the contradiction to the researcher: what the completed analysis found, what evidence supports it, and how the researcher's input conflicts with it. The presentation is informative and concise — the system surfaces the evidence, not argues its case. The Principal then asks the researcher to confirm how to proceed. If the researcher **re-confirms** the input after reviewing the contradiction, the Principal proceeds fully and without residual resistance: triggers targeted revisions in affected stages, preserves unaffected work, and manages the cascade of downstream updates. If the researcher's input does not contradict verified findings (e.g., it is additive — a new paper, additional context, a new counterfactual — or concerns matters the system has not independently verified), the Principal proceeds directly without a contradiction check. |
| **Knowledge Bank** | |
| Knowledge bank entry contradicts current project findings | Manager flags the contradiction in the stage log with the specific entry and new evidence. At stage completion, the contradiction is included in candidate contributions. Principal updates the knowledge bank — amends the original entry with conditions under which each finding holds, or downgrades its confidence with a cross-reference. The current project does not defer to the knowledge bank when its own verified findings disagree; KB entries are priors, not constraints. Researcher consulted only if the contradiction suggests a fundamental issue with the current project's design. |
| Knowledge bank entry is stale or out of scope for current project | Manager notes the staleness or scope mismatch and proceeds based on current-project evidence rather than the KB entry. At stage completion, the manager may recommend the entry be updated, context-bounded more tightly, or archived. Principal evaluates and acts. No escalation needed unless the stale entry had already influenced earlier stages in the current project before the staleness was discovered — in that case, Principal assesses whether upstream work needs revision. |
| Knowledge bank bloat (individual files become unwieldy after many projects) | Principal maintains file readability by archiving superseded entries. When an entry is fully superseded by a newer entry (not merely in tension — genuinely replaced), the Principal moves the old entry to an `_archive` section at the bottom of the file, keeping the active section lean. The `changelog.md` records the archival. Researcher consulted only if archival decisions are ambiguous (e.g., partially superseded entries where the old finding still holds in some contexts). |
