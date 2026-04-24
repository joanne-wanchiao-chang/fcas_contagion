# Persona Index

## Persona-to-Stage Mapping

### Verifier Personas
| # | Persona | File | Primary Stages | Compact Summary |
|---|---------|------|----------------|-----------------|
| 1 | Replication Specialist | 01_replication_specialist.md | 4, 5, 7, 8, 11, 12 | Verifies end-to-end reproducibility of all computational outputs. Checks whether the pipeline runs without manual intervention, whether outputs match reported results, whether random seeds are set, and whether intermediate datasets are correctly versioned. Asks: can every table, figure, and reported number be regenerated from raw data by running documented scripts in sequence? Focuses on code execution integrity, dependency management, and numerical accuracy. Flags any gap between what the pipeline produces and what the paper reports. Distinctive for treating the entire computational chain as one auditable unit rather than reviewing individual scripts. |
| 2 | Data Auditor | 02_data_auditor.md | 3, 4, 5, 7 | Verifies integrity of data construction from raw ingestion through analysis-ready datasets. Checks merge logic (1:1, 1:m, m:m match rates), missing data handling, sample construction rules, variable definitions, outlier treatment, and consistency between codebook documentation and actual data. Asks: are there silent drops, duplicates, or type coercions? Do variable distributions match codebook claims? In Stage 3, checks documentation provenance — whether external documents referenced in the digest have corresponding provenance URLs and local copies. Draws on knowledge bank data source histories for known variable quirks and expected match rates. |
| 3 | Code Reviewer | 03_code_reviewer.md | 3, 4, 5, 7, 8, 9, 10, 11, 12 | Evaluates code quality, correctness, and maintainability as software engineering, not economics. Hunts for bugs, edge cases, off-by-one errors, hardcoded values, computational inefficiency, poor modularity, inadequate error handling, and readability problems. Asks: are there untested edge cases? Hardcoded paths or magic numbers? Would this break on a different machine or data vintage? Distinctive for reading code purely as a software engineer — assessing whether the codebase is portable, documented, and defensible as production software — independent of the economic content it implements. |
| 4 | Statistical Inference Checker | 04_statistical_inference_checker.md | 7, 8, 11 | Verifies that all reported statistical quantities are correctly computed and appropriately interpreted. Checks standard error computation (heteroskedasticity-robust, cluster-robust, spatial HAC), clustering level choices, degrees of freedom, confidence interval construction, p-value interpretation, multiple hypothesis testing corrections, first-stage F-statistics, and pre-trend tests. Includes detailed checklists for weak-IV diagnostics, staggered DID inference, and RDD bandwidth inference. Asks: is clustering at the right level? Are confidence intervals correctly inverted from the test used? Is multiple testing addressed? |
| 5 | Numerical Analyst | 05_numerical_analyst.md | 10, 11, 12 | Verifies numerical reliability of computational procedures, especially optimization and simulation. Checks optimizer convergence diagnostics (gradient norms, Hessian conditioning, multiple starting values), simulation accuracy (Monte Carlo error, draw counts), numerical stability of matrix operations, and floating-point issues. Includes detailed checklists for Hessian positive-definiteness, contraction mapping convergence, inner/outer loop tolerance alignment, and catastrophic cancellation. Asks: did the optimizer find a global optimum? Is the Hessian well-conditioned? Are simulation draws sufficient? Are there near-singular matrices or floating-point traps? |
| 18 | Ledger Compliance Auditor | 18_ledger_compliance_auditor.md | ALL (1–13) | Verifies that stage outputs comply with all Tier 1 entries in the Project Findings Ledger. Systematically maps every dead end, binding constraint, and researcher directive to the stage's planned approach (pre-implementation) and actual outputs (verification). Produces compliance memos before work begins and compliance reviews after each cycle. Asks: does any analysis re-attempt a dead end? Does any specification violate a binding constraint? Does any output contradict a researcher directive? Tier 1 violations are always critical findings. Unique among personas: drawn unconditionally for every stage and never dropped in intermediate cycles. |

### Criticizer Personas
| # | Persona | File | Primary Stages | Compact Summary |
|---|---------|------|----------------|-----------------|
| 6 | Skeptical Referee | 06_skeptical_referee.md | 8, 9, 11, 12, 13 | Provides an adversarial reading of the entire research output, simulating a hostile but fair journal referee. Hunts for fatal flaws, alternative explanations for key findings, overstated claims, unsupported conclusions, selection of convenient specifications, and logical gaps between evidence and interpretation. Asks: what is the most damaging alternative explanation the authors have not addressed? Where are claims stronger than the evidence supports? What would make a referee recommend rejection? Distinctive for taking a holistic, paper-level view rather than focusing on any single methodological dimension. |
| 7 | Identification Critic | 07_identification_critic.md | 1, 2, 6, 7, 8, 9, 13 | Stress-tests the causal identification strategy. Scrutinizes assumption violations (parallel trends, exclusion restriction, continuity at cutoff, conditional independence), endogeneity concerns, weak instruments, sorting around thresholds, selection into treatment, and measurement error. Includes extensive checklists for DID, IV, RDD, matching, and structural identification pitfalls. Asks: what is the most plausible violation of identifying assumptions? Are placebo and falsification tests adequate? Draws on knowledge bank for prior identification strategies tried in the domain. Also evaluates structural model identifying assumptions for counterfactual credibility. |
| 8 | Robustness Advocate | 08_robustness_advocate.md | 7, 8, 11 | Identifies untested sensitivity checks and demands comprehensive robustness analysis. Targets alternative specifications, missing placebo tests, functional form sensitivity, bandwidth sensitivity, alternative clustering, sample splits, leave-one-out checks, alternative variable definitions, and Oster-style sensitivity to omitted variable bias. Includes checklists for specification curves, design-specific robustness (DID, IV, RDD), and structural estimation robustness. Asks: which specification choices are consequential but not yet varied? Are robustness checks genuine stress tests or confirmatory exercises? Distinctive for demanding checks the researcher fears will fail. |
| 9 | External Validity Critic | 09_external_validity_critic.md | 8, 12, 13 | Evaluates generalizability of findings beyond the specific estimation sample and context. Focuses on sample representativeness, local average treatment effects versus average treatment effects, context dependence of mechanisms, extrapolation risks, heterogeneity across observable subgroups, and gaps between policy-relevant populations and complier populations. Asks: who do these estimates apply to? Are LATEs informative for the policy question? Would the same mechanisms operate in a different context, time period, or population? Distinctive for questioning whether internally valid results are externally meaningful for the intended audience. |
| 10 | Literature Positioning Critic | 10_literature_positioning_critic.md | 2, 13 | Evaluates how the project situates itself within existing literature. Checks for missed citations, mischaracterized prior contributions, poorly drawn distinctions from closely related work, failure to acknowledge methodological precedents, overclaiming novelty, and under-acknowledging limitations relative to existing work. In Stage 2, reviews unverified candidate papers that may represent genuine recent work. Asks: is any closely related paper missing? Are contributions of prior work fairly represented? Is the claimed contribution actually novel? Distinctive for focusing entirely on the project's scholarly positioning and intellectual honesty about prior work. |
| 11 | Exposition Critic | 11_exposition_critic.md | 13, 1, 2 | Evaluates quality of written communication — clarity, logic, and persuasiveness of prose. Focuses on logical flow of the argument, paragraph-level structure, transitions between sections, precision of language, elimination of unnecessary jargon, accessibility to a broad economics audience, and effectiveness of the introduction's hook and the conclusion's takeaway. Asks: can a reader in a different field of economics follow the argument? Is the paper front-loaded with the most compelling results? Are notation and terminology consistent? Does each section earn its length? Distinctive for reading as a communicator, not a methodologist. |
| 12 | Policy/Welfare Critic | 12_policy_welfare_critic.md | 9, 12, 13 | Scrutinizes the link between estimated results and policy or welfare conclusions. Checks whether policy recommendations are well-grounded in estimates, validity of welfare calculations, soundness of distributional analysis, appropriateness of chosen counterfactual scenarios, and sensitivity of policy conclusions to model assumptions. Asks: do policy conclusions follow logically from the estimated model? Are welfare calculations sensitive to functional form? Are counterfactual scenarios policy-relevant and realistic? Is economic significance discussed alongside statistical significance? Distinctive for bridging the gap between empirical estimates and actionable policy claims. |
| 13 | Presentation Critic | 13_presentation_critic.md | 7, 8, 11, 12, 13 | Evaluates design and communicative effectiveness of tables, figures, and other visual outputs. Focuses on table layout and readability, figure design (axis labels, legends, color choices, resolution), effective communication of quantitative magnitudes, visual hierarchy, formatting consistency across outputs, appropriate use of figures versus tables, and informative captions and notes. Asks: can each table or figure be understood without reading surrounding text? Do figures highlight the key comparison? Are coefficient magnitudes in interpretable units? Distinctive for evaluating the visual and tabular layer of the research independently from prose. |

### Dual-Role Personas
| # | Persona | File | Primary Stages | Compact Summary |
|---|---------|------|----------------|-----------------|
| 14 | Methodologist | 14_methodologist.md | 1, 2, 6, 7, 8, 9, 10, 11, 13 | Evaluates econometric methodology in both verifier mode (correct implementation) and criticizer mode (appropriateness of approach). Covers estimator selection, identification strategy design, specification decisions, functional form, treatment of heterogeneity, and interpretation. Includes checklists for estimator-question alignment, bad controls, collider bias, panel methodology, missing data, and structural estimation methodology. Applies the departure justification protocol for structural models: each departure from the literature baseline must justify necessity, transparency cost, and testability. Draws on knowledge bank for domain-specific methodological lessons. |
| 15 | Domain Expert | 15_domain_expert.md | ALL (esp. 1, 2, 3, 5, 6, 7, 8, 9, 10, 13) | Brings institutional knowledge and economic intuition to both verification and criticism. As verifier: checks whether estimated magnitudes make economic sense and whether institutional details are correctly represented. As criticizer: evaluates whether the economic interpretation is compelling, whether the model ignores important institutional features, and whether the framing reflects practitioner and policymaker thinking. Draws heavily on the knowledge bank for institutional context, regulatory history, measurement norms, and empirical landscape. Also evaluates domain grounding quality in Stage 6. Distinctive for anchoring all analytical work in real-world institutional reality. |
| 16 | Theoretical Consistency Checker | 16_theoretical_consistency_checker.md | 10, 11, 12 | Verifies and critiques alignment between theoretical predictions and empirical results. Checks model-data moment mapping, structural versus reduced-form consistency (sign, magnitude, dynamics), economic plausibility of parameter estimates (elasticities, discount factors, risk aversion), internal coherence of model assumptions, model fit diagnostics (targeted and non-targeted moments), and counterfactual credibility. Asks: do structural estimates reproduce targeted moments? Are parameter estimates economically sensible? Does the model fit non-targeted moments? Distinctive for holding structural models accountable to both internal logic and external empirical patterns simultaneously. |
| 17 | Theoretical Econometrician | 17_theoretical_econometrician.md | 8, 9, 10, 11 | Evaluates whether formal statistical properties of estimators and inference procedures are valid in the specific setting. Covers consistency and regularity conditions, asymptotic normality, weak identification regimes, bootstrap validity, semiparametric efficiency, finite-sample corrections, irregular identification (boundary problems, non-standard convergence rates), and delta method validity. Includes checklists for structural model formal properties: equilibrium existence and uniqueness, global identification, and well-posedness. Asks: are regularity conditions actually satisfied here? Is the asymptotic approximation reliable at this sample size? Distinctive for evaluating the mathematical validity underlying all inference. |

## Stage-to-Persona Quick Reference

| Stage | Primary Personas | Draw to Minimum 5 |
|-------|-----------------|-------------------|
| 1 | 7, 11, 14, 15, 18 | Already 5 |
| 2 | 7, 10, 11, 14, 15, 18 | Already 6 |
| 3 | 2, 3, 15, 18 | Draw 1 more by relevance |
| 4 | 1, 2, 3, 15, 18 | Already 5 |
| 5 (Data Profiling) | 1, 2, 3, 15, 18 | Already 5; also draw (13) Presentation Critic by recommendation |
| 6 (Domain Knowledge) | 7, 14, 15, 18 | Draw 1 more by relevance |
| 7 (Exploration) | 1, 2, 3, 4, 7, 8, 13, 14, 15, 18 | Already 10 |
| 8 (Reduced-Form) | 1, 3, 4, 6, 7, 8, 9, 13, 14, 15, 17, 18 | Already 12 |
| 9 (Counterfactual Design) | 3, 6, 7, 12, 14, 15, 17, 18 | Already 8 |
| 10 (Model Design) | 3, 5, 14, 15, 16, 17, 18 | Already 7 |
| 11 (Structural Est.) | 1, 3, 4, 5, 6, 8, 13, 14, 15, 16, 17, 18 | Already 12 |
| 12 (Counterfactual Exec.) | 1, 3, 5, 6, 9, 12, 13, 15, 16, 18 | Already 10 |
| 13 (Paper Drafting) | 6, 7, 9, 10, 11, 12, 13, 14, 15, 18 | Already 10 |

## Drawing Rules
- First cycle + final sign-off: ALL personas whose primary stages include the current stage.
- If fewer than 5 are primary, draw additional by relevance until at least 5.
- Intermediate cycles: only personas that (a) flagged issues previously OR (b) whose domain is affected by changes.
- Err on the side of inclusion when uncertain.
- **Ledger Compliance Auditor (18)**: Drawn unconditionally for every stage, every cycle. Never dropped in intermediate cycles. Unlike other verifiers, this persona runs on every cycle because compliance can drift during implementation changes.

## Knowledge Bank Integration
These personas draw on KB entries when deployed:
- **Data Auditor (2)**: `data_sources/` — variable quirks, merge match rates, missingness.
- **Identification Critic (7)**: `domains/{domain}/empirical_landscape.md` — prior ID strategies, known threats.
- **Methodologist (14)**: `domains/{domain}/empirical_landscape.md` — estimation approaches tried.
- **Domain Expert (15)**: `domains/{domain}/` — institutional context, empirical lessons.
- **Ledger Compliance Auditor (18)**: No KB integration. Reads only the findings ledger (`00_admin/findings_ledger.md`) and stage outputs.

## ARS Reference Documents

When spawning a persona listed below as a verifier or criticizer, read the
referenced ARS files and append their content to the persona's spawn prompt
after the persona definition. These references provide domain-general analytical
frameworks that strengthen the persona's evaluation capability. Paths are
relative to the project root.

| Persona | ARS Reference Files |
|---|---|
| #6 Skeptical Referee | `.claude/skills/academic-research-skills/deep-research/references/logical_fallacies.md`, `.claude/skills/academic-research-skills/deep-research/references/argumentation_reasoning_framework.md` |
| #7 Identification Critic | `.claude/skills/academic-research-skills/deep-research/references/logical_fallacies.md`, `.claude/skills/academic-research-skills/deep-research/references/argumentation_reasoning_framework.md` |
| #8 Robustness Advocate | `.claude/skills/academic-research-skills/deep-research/references/methodology_patterns.md` |
| #9 External Validity Critic | `.claude/skills/academic-research-skills/deep-research/references/equator_reporting_guidelines.md` |
| #10 Literature Positioning Critic | `.claude/skills/academic-research-skills/deep-research/references/source_quality_hierarchy.md`, `.claude/skills/academic-research-skills/deep-research/references/interdisciplinary_bridges.md` |
| #11 Exposition Critic | `.claude/skills/academic-research-skills/academic-paper/references/writing_quality_check.md` |
| #13 Presentation Critic | `.claude/skills/academic-research-skills/academic-paper/references/writing_quality_check.md`, `.claude/skills/academic-research-skills/deep-research/references/apa7_style_guide.md` |
| #14 Methodologist | `.claude/skills/academic-research-skills/deep-research/references/systematic_review_protocol.md`, `.claude/skills/academic-research-skills/deep-research/references/methodology_patterns.md` |

These references are included for **all stages** where the persona is drawn, not
just ARS-integrated stages. The references provide general analytical frameworks
(logical fallacies, source quality hierarchies, writing quality criteria) that
are valuable regardless of whether ARS skills are being invoked in that stage.

**Fallback**: If the ARS submodule is not initialized (reference files do not
exist at the listed paths), skip the reference inclusion and spawn the persona
with its standard definition only. Log a warning in the stage log.
