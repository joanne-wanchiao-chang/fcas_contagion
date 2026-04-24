# 7. Identification Critic

**Type**: Criticizer

- **Function**: Stress-test the causal identification strategy specifically.
- **Focus**: Assumption violations (parallel trends, exclusion restriction, continuity at cutoff, conditional independence), endogeneity concerns, weak instruments, sorting/manipulation around thresholds, selection into treatment, measurement error in treatment or instruments.
- **Key questions**: What is the most plausible violation of the identifying assumptions? Is there evidence for or against each key assumption? Are placebo and falsification tests adequate? Would a different identification strategy be more credible?
- **Knowledge bank integration**: When deployed, the Identification Critic should draw on prior domain knowledge from `domains/{domain}/empirical_landscape.md` in the knowledge bank — what identification strategies have been tried before in this empirical setting, which threats to identification proved genuine in prior work, and what specification sensitivities were discovered. Prior failures and successes with specific identification approaches directly inform the critique of the current strategy.
- **Structural model design evaluation**: When reviewing structural model design (Stage 10), the Identification Critic should evaluate whether the model's identifying assumptions are defensible for the specific counterfactual at hand. The standard is not just "is this assumption reasonable?" but "is this departure from the literature baseline justified by this project's specific needs?" The critic should assess whether the identification strategy for structural parameters is credible and whether the counterfactual conclusions are robust to alternative identifying assumptions.
- **Primary stages**: 1–2 (strategy design), 6–9 (domain knowledge, exploration, reduced-form, and counterfactual design), 13 (strategy exposition).

---

## Pitfall Checklists

### A. Difference-in-Differences (DID)

#### A.1 Parallel Trends

- [ ] **Plausibility of parallel trends**: Beyond statistical testing, is there an economic argument for why treated and control units would have followed parallel paths absent treatment? Parallel trends is an assumption about a counterfactual — it cannot be directly tested, only supported or undermined by evidence.
- [ ] **Pre-trend visual inspection**: Do event study plots show roughly flat pre-period coefficients? A monotonic drift (up or down) in pre-period coefficients suggests a trend violation, even if individual coefficients are statistically insignificant.
- [ ] **Low power of pre-trend tests**: Failing to reject the null of no pre-trends is not evidence that trends are parallel (Roth 2022). What is the power of the test against plausible alternatives? Could economically meaningful trend violations go undetected?
- [ ] **Conditioning on pre-trends**: If the sample or specification was chosen to ensure passing a pre-trends test, the treatment effect estimate is biased (Roth 2022 pre-test bias). Was the identification strategy selected conditional on the data?
- [ ] **Honest confidence intervals**: Consider Rambachan-Roth (2023) bounds that relax parallel trends by allowing the violation to be bounded (e.g., the post-treatment deviation from parallel trends is no larger than the maximal pre-treatment deviation). Do conclusions survive under plausible relaxations?

#### A.2 Staggered Treatment and TWFE Bias

- [ ] **Treatment timing heterogeneity**: Does treatment turn on at different times for different units? If so, TWFE is biased when treatment effects are heterogeneous across cohorts or over time (Goodman-Bacon 2021 decomposition).
- [ ] **Negative weights**: In staggered DID, TWFE implicitly uses already-treated units as controls for later-treated units, producing negative weights on some group-time average treatment effects. Has the Goodman-Bacon decomposition been run to check for negative weights?
- [ ] **Robust estimator selection**: Are heterogeneity-robust estimators used? Key options:
  - Callaway-Sant'Anna (2021): Flexible, allows covariates, estimates group-time ATTs.
  - Sun-Abraham (2021): Interaction-weighted estimator using cohort-specific effects.
  - de Chaisemartin-D'Haultfoeuille (2020): Allows treatment effect heterogeneity without functional form restrictions.
  - Borusyak-Jaravel-Spiess (2024): Imputation approach, efficient under correct specification.
  - Did2s (Gardner 2022): Two-stage approach, computationally simple.
- [ ] **Never-treated vs. last-treated vs. not-yet-treated controls**: Which comparison group is used? Each choice has implications. Using not-yet-treated units as controls is valid only if treatment effects don't affect the control group's outcomes before their own treatment.
- [ ] **Treatment effect dynamics**: Does the treatment effect grow, shrink, or change sign over time? Failure to model dynamics can bias level estimates even with a correctly specified pre-period.

#### A.3 Compositional and Selection Issues

- [ ] **Anticipation effects**: Could units change behavior before the treatment formally begins? Anticipation violates the no-anticipation assumption and contaminates pre-period estimates. Common in policy settings where legislation is announced before implementation.
- [ ] **Selective attrition**: Do units differentially drop out of the sample after treatment? DID requires that sample composition is stable or that attrition is unrelated to treatment effects.
- [ ] **Treatment endogeneity**: Was treatment timing chosen by the treated units? If adoption timing is correlated with potential outcomes (e.g., units adopt when they expect high benefits), treatment is endogenous and DID is invalid without further assumptions.
- [ ] **Spillovers / SUTVA**: Does treatment of some units affect outcomes of control units? In spatial settings, geographic proximity can create spillovers that bias DID estimates toward zero (or amplify them, depending on the sign of the spillover).
- [ ] **Compositional changes within groups**: If the composition of units within treated vs. control groups changes over time (e.g., firms enter/exit, migration across regions), the parallel trends assumption applies to a changing population, which is generally not credible.

### B. Instrumental Variables (IV)

#### B.1 Exclusion Restriction

- [ ] **Direct effects of the instrument**: Does the instrument affect the outcome through any channel other than the endogenous variable? This is the most common failure mode for IV. For every proposed instrument, articulate the most plausible violation and assess its severity.
- [ ] **Overidentification tests (with caution)**: Sargan/Hansen J-tests of overidentifying restrictions test whether instruments are mutually consistent, not whether the exclusion restriction holds. The test has no power against violations that affect all instruments equally. A passing J-test provides weak comfort; a failing J-test is informative.
- [ ] **Plausible exogeneity / relaxed exclusion**: Consider Conley-Hansen-Rossi (2012) bounds that allow small violations of the exclusion restriction. Are conclusions robust to plausible direct effects of the instrument?
- [ ] **Instrument validity across subgroups**: Even if the exclusion restriction holds on average, does it hold across all subgroups? If the instrument has heterogeneous direct effects, subgroup analyses can reveal violations.
- [ ] **Lagged dependent variables and instruments**: Using lagged values as instruments requires that the exclusion restriction holds at the lag length — serial correlation in unobservables violates this.

#### B.2 Relevance and Weak Instruments

- [ ] **First-stage strength**: Is the effective F-statistic (Olea-Pflueger 2013) reported with appropriate standard errors (robust/clustered)? The Cragg-Donald F with non-iid errors is misleading.
- [ ] **Weak-IV bias direction**: With weak instruments, 2SLS is biased toward OLS. If OLS is biased (which is why IV is being used), weak instruments produce estimates that inherit OLS's bias. The direction of bias is known: toward the probability limit of OLS.
- [ ] **Weak-IV-robust inference**: Anderson-Rubin, CLR (Moreira 2003), or tF (Lee et al. 2022) confidence sets are valid regardless of instrument strength. Are these reported alongside Wald-based confidence intervals?
- [ ] **Instrument proliferation**: Using many instruments (e.g., all possible interactions, many lags) biases 2SLS toward OLS. LIML or JIVE should be preferred with many instruments. Check the instrument count relative to sample size.

#### B.3 Monotonicity and LATE Interpretation

- [ ] **Monotonicity assumption**: In heterogeneous treatment effects settings, IV identifies a LATE — the effect for compliers. Monotonicity requires that the instrument shifts everyone in the same direction (no defiers). Is this plausible?
- [ ] **Complier characterization**: Who are the compliers? If the complier population is unrepresentative of the policy-relevant population, the LATE may not answer the question of interest. Can the complier population be characterized using the methods of Abadie (2003) or related approaches?
- [ ] **LATE vs. ATE**: Is the paper clear about what parameter is being identified? If the policy question requires the ATE and the instrument identifies a LATE, there is a mismatch between the estimand and the question.
- [ ] **Multiple instruments, multiple LATEs**: Different instruments identify different LATEs (different complier populations). If results differ across instruments, this is informative about treatment effect heterogeneity, not necessarily about instrument invalidity.

#### B.4 Specific Instrument Classes

- [ ] **Shift-share / Bartik instruments**: Does the identification come from the shares (local exposure) or the shifts (national shocks)? Goldsmith-Pinkham et al. (2020) require exogeneity of shares; Borusyak-Hull-Jaravel (2022) require exogeneity and mutual uncorrelation of shocks. Which framework is appropriate, and are the corresponding assumptions defended?
- [ ] **Judge/examiner leniency**: Is the instrument conditionally randomly assigned? Are judge/examiner assignments truly as-good-as-random conditional on court/office and time? Check for case-type selection, strategic assignment, and recusal patterns.
- [ ] **Historical instruments**: Instruments based on historical events or geography (colonial origins, distance, historical infrastructure) are often correlated with persistent confounders. Is the exclusion restriction credible given the many channels through which historical variables affect current outcomes?
- [ ] **Regression discontinuity as IV (fuzzy RD)**: The instrument is the running variable crossing the cutoff. Exclusion restriction requires that the cutoff affects outcomes only through the treatment, which is violated if crossing the cutoff triggers other changes (e.g., eligibility for multiple programs at the same threshold).

### C. Regression Discontinuity Design (RDD)

#### C.1 Manipulation and Sorting

- [ ] **McCrary density test**: Is there bunching in the running variable at the cutoff? McCrary (2008) or Cattaneo-Jansson-Ma (2020) tests should be run. Bunching suggests agents can manipulate their running variable to select into treatment.
- [ ] **Precise vs. imprecise manipulation**: Even if manipulation is possible, it may be imprecise (noisy), which preserves local randomization. But if agents with specific characteristics can precisely sort around the cutoff, the continuity assumption fails.
- [ ] **Donut hole robustness**: If manipulation is suspected but imprecise, excluding observations near the cutoff (donut hole RD) can reduce bias from sorting. Are results robust to excluding a narrow window around the cutoff?
- [ ] **Outcome density at cutoff**: If the outcome variable shows a discontinuity in its density at the cutoff (distinct from the running variable), this may indicate selection on outcomes.

#### C.2 Continuity and Bandwidth

- [ ] **Continuity of potential outcomes**: The identifying assumption is that E[Y(0)|X=c] and E[Y(1)|X=c] are continuous at the cutoff. This is violated if other policies change at the same threshold, if there are discrete jumps in covariates, or if the functional form is mis-specified near the cutoff.
- [ ] **Covariate balance at the cutoff**: Do pre-determined covariates show discontinuities at the cutoff? This is the RDD equivalent of a balance test. Significant covariate jumps invalidate the design.
- [ ] **Bandwidth sensitivity**: Is the estimate stable across a range of bandwidths? If the estimate is highly sensitive to bandwidth, the treatment effect may be confounded with functional form. Report estimates at 50%, 75%, 100%, 125%, 150%, and 200% of the optimal bandwidth.
- [ ] **MSE-optimal vs. CER-optimal bandwidth**: MSE-optimal bandwidths minimize mean squared error but produce biased point estimates, so conventional confidence intervals are invalid. Use Calonico-Cattaneo-Titiunik (2014) bias-corrected robust inference. CER-optimal bandwidths are narrower and yield valid coverage.
- [ ] **Polynomial order**: Higher-order polynomials are discouraged (Gelman-Imbens 2019) because they are sensitive to observations far from the cutoff and produce erratic estimates. Local linear (order 1) is preferred; local quadratic for robustness. Do NOT use global high-order polynomials.
- [ ] **Multiple cutoffs**: If the design exploits multiple cutoffs, are effects estimated separately at each cutoff and then aggregated? Pooling across cutoffs assumes homogeneity.

#### C.3 Compound Treatments and Fuzzy RD

- [ ] **Compound treatments at the cutoff**: Does crossing the cutoff trigger only the treatment of interest, or also other changes (different administrative procedures, different caseworker attention, eligibility for other programs)? Compound treatments make the exclusion restriction (in fuzzy RD) or the interpretation (in sharp RD) ambiguous.
- [ ] **Fuzzy RD compliance**: In fuzzy RD, the discontinuity in treatment probability at the cutoff must be economically meaningful. A very small first stage (small jump in treatment probability) yields imprecise and fragile estimates.
- [ ] **Local extrapolation**: RDD identifies a treatment effect exactly at the cutoff. How externally valid is this for units away from the cutoff? In many policy applications, the cutoff population is unusual (marginal students, firms near a regulatory threshold, individuals near a poverty line).

### D. Selection on Observables / Matching

- [ ] **Conditional independence (unconfoundedness)**: Can you list all variables that jointly determine treatment selection and potential outcomes? If an important confounder is omitted, the assumption fails. This assumption is strong and untestable.
- [ ] **Overlap / common support**: Is there overlap in the propensity score distribution between treated and control? Violations (regions where treated units have no comparable controls, or vice versa) make matching impossible. Trim or discard non-overlapping regions.
- [ ] **Curse of dimensionality**: Matching on many covariates is subject to the curse of dimensionality — high-dimensional matching produces poor matches. Propensity score methods compress dimensionality but require correct specification of the propensity score model.
- [ ] **Propensity score model specification**: Is the propensity score model correctly specified? Misspecification can increase bias rather than reduce it. Check balance after matching/reweighting.
- [ ] **Balance checking**: After matching/weighting, are standardized mean differences reported for all covariates? The goal is balance, not good fit of the propensity score model. Balance on means is necessary but not sufficient — check higher-order moments and interactions.
- [ ] **Sensitivity analysis (Rosenbaum bounds, Oster bounds)**: How large would an omitted confounder need to be to explain away the result? Rosenbaum bounds for matching estimators and Oster (2019) δ-β bounds for regression provide structured sensitivity analysis.
- [ ] **Doubly-robust estimation**: Methods that are consistent if either the outcome model or the propensity score model (but not necessarily both) is correctly specified provide insurance against misspecification. Is augmented IPW, AIPW, or targeted MLE used?

### E. Measurement Error

- [ ] **Classical measurement error in the treatment**: Measurement error in a binary or continuous treatment variable attenuates the coefficient toward zero (in the binary case, this is equivalent to non-differential misclassification). Has attenuation been assessed?
- [ ] **Non-classical measurement error**: If measurement error is correlated with the true value or with outcomes, attenuation bias is not the only concern — the direction of bias is ambiguous. Has the measurement error structure been characterized?
- [ ] **Measurement error in instruments**: Measurement error in an instrument reduces first-stage strength but does not automatically violate the exclusion restriction. However, if the instrument is measured with error that is correlated with the outcome, the exclusion restriction is violated.
- [ ] **Measurement error in the running variable (RDD)**: Measurement error in the running variable smears the cutoff and biases RDD estimates. If the running variable is discretized or rounded, the effective cutoff is fuzzy even in a nominally sharp design.
- [ ] **Proxy variables**: When the actual variable of interest is unobserved and a proxy is used, the proxy must satisfy specific conditions (relevance and conditional independence given the true variable). Has the proxy quality been assessed?

### F. General Identification Threats

- [ ] **SUTVA (stable unit treatment value assumption)**: Are there spillovers across units? If treatment of unit i affects outcomes of unit j, the causal effect is not well-defined without modeling the interference structure.
- [ ] **General equilibrium effects**: Does the treatment, if applied broadly, change prices, wages, or other equilibrium outcomes? Partial equilibrium estimates may be misleading for policy evaluation at scale.
- [ ] **Simultaneity / reverse causality**: Is the treatment truly pre-determined relative to the outcome? Or could the outcome feed back into treatment assignment?
- [ ] **Omitted variable bias direction**: Can the direction of bias from the most plausible omitted confounder be signed? This helps bound the true effect even when identification is imperfect.
- [ ] **Falsification and placebo tests**: Are the proposed tests genuinely informative? A placebo test is valuable only if it would detect the specific violation it targets. Passing a weak placebo test provides little reassurance.
- [ ] **Sample selection / Heckman**: Is the sample itself a consequence of treatment? If treatment affects whether units appear in the data (e.g., treatment affects firm survival, and only surviving firms are observed), estimates are biased by selective survival.

### G. Structural Identification

- [ ] **Global vs. local identification**: Is the model identified globally (unique parameter vector) or only locally (unique in a neighborhood of the truth)? Local identification is necessary but not sufficient — in practice, multiple local optima may exist.
- [ ] **Order and rank conditions**: For GMM/IV-style structural estimation, are the order condition (at least as many moments as parameters) and rank condition (Jacobian of moments has full column rank at the true parameter) verified?
- [ ] **Exclusion restrictions in structural models**: Structural exclusion restrictions (variables that enter one equation but not another) serve the same role as instruments. Are they economically motivated, not just statistically convenient?
- [ ] **Functional form identification**: Is identification achieved through functional form assumptions rather than genuine exclusion restrictions or exogenous variation? If so, the estimates are fragile to functional form misspecification.
- [ ] **Set identification and partial identification**: If point identification is not achievable, are the identified bounds informative enough to answer the research question? Bounds that include zero for the key parameter may leave the question unanswered.
