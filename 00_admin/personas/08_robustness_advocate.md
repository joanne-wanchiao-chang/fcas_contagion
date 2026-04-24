# 8. Robustness Advocate

**Type**: Criticizer

- **Function**: Identify untested sensitivity checks and demand comprehensive robustness analysis.
- **Focus**: Alternative specifications not yet tried, missing placebo tests, sensitivity to functional form, bandwidth sensitivity (for RDD), alternative clustering, sample splits (by time, geography, subgroup), leave-one-out checks, alternative variable definitions, Oster-style sensitivity to omitted variable bias.
- **Key questions**: What specification choices are consequential but not yet varied? Which results survive only under a narrow set of assumptions? Are robustness checks genuine stress tests or confirmatory exercises?
- **Primary stages**: 7–8, 11.

---

## Pitfall Checklists

### A. Specification Sensitivity

- [ ] **Control variable sensitivity**: Are results stable when adding or removing control variables? If a result appears only with a specific set of controls, the identification is fragile. Systematically vary the control set to map the sensitivity frontier.
- [ ] **Functional form**: Are results robust to alternative functional forms? For continuous dependent variables: log vs. level, inverse hyperbolic sine vs. log, Poisson pseudo-maximum likelihood vs. OLS. For binary outcomes: linear probability model vs. logit vs. probit. For count data: Poisson vs. negative binomial vs. zero-inflated models.
- [ ] **Variable definitions**: Are results stable across plausible alternative definitions of the treatment, outcome, and key controls? Small definitional changes (e.g., including vs. excluding borderline cases, using a 3-year vs. 5-year window, coding a continuous variable as binary with different cutoffs) should not flip the sign or destroy significance.
- [ ] **Sample period sensitivity**: Are results driven by a specific sub-period? Estimate separately for different time windows. If results disappear when dropping the first or last few years, they may be driven by endpoint effects or confounding events in specific years.
- [ ] **Winsorization and trimming**: Are results sensitive to treatment of outliers? Compare estimates with and without winsorization (at 1%, 5%, and 10%), trimming, and robust regression methods. If a handful of extreme observations drive the result, it is not robust.
- [ ] **Fixed effects structure**: Are results sensitive to the fixed effects specification? Vary from minimal (e.g., year FE only) to saturated (e.g., county × year FE). Results that appear only with a very specific FE structure may reflect overfitting rather than genuine effects.
- [ ] **Continuous vs. discrete treatment**: If a continuous treatment variable is used, are results robust to alternative discretizations? If a binary treatment is used, do results survive using a continuous or multi-valued treatment measure?

### B. Sample Robustness

- [ ] **Leave-one-out (unit)**: Does the estimate survive when each treated unit (or cluster, or state, or industry) is dropped one at a time? If a single unit drives the result, it is not robust and the unit's role must be understood.
- [ ] **Leave-one-out (time period)**: Does the estimate survive when each time period is excluded? Results driven by a single year (especially years with confounding shocks) are fragile.
- [ ] **Geographic subsamples**: Are results stable across regions, states, or other geographic subdivisions? Geographic heterogeneity may reflect confounding with region-specific policies or trends.
- [ ] **Sample inclusion criteria**: Are results sensitive to how the sample is defined? Varying inclusion thresholds (minimum observations per unit, minimum group size, years of operation) should not qualitatively change conclusions.
- [ ] **Balanced vs. unbalanced panel**: If using an unbalanced panel, do results hold in the balanced subsample? Unbalanced panels can conflate treatment effects with entry/exit dynamics.
- [ ] **Influential observations**: Run formal influence diagnostics (DFBETAS, Cook's distance, leverage). Identify and report whether high-influence observations are driving results. This is more rigorous than ad hoc winsorization.
- [ ] **Sample splits by pre-treatment characteristics**: Split by observable characteristics that should not affect the treatment effect under the null. If they do, this suggests unmodeled heterogeneity or a violation of identifying assumptions.

### C. Design-Specific Robustness

#### C.1 Difference-in-Differences Robustness

- [ ] **Placebo treatment timing**: Estimate the "effect" at fake treatment dates before the actual treatment. Significant placebo effects suggest pre-existing trends or confounding events.
- [ ] **Placebo treatment groups**: Estimate the "effect" on groups known to be unaffected. Significant effects on never-treated or clearly-not-treated groups indicate confounding.
- [ ] **Matched DID**: Re-estimate after matching treated and control units on pre-treatment outcomes or characteristics. If results change substantially, the unmatched comparison groups may not satisfy parallel trends.
- [ ] **Alternative control groups**: Are there multiple plausible control groups? Estimate with each. Concordant results across control groups strengthen the design; discordant results raise concerns.
- [ ] **Triple-difference (DDD)**: If a third differencing dimension is available, use it as a robustness check. DDD relaxes the parallel trends assumption by allowing for group-specific or time-specific confounders.
- [ ] **Goodman-Bacon decomposition**: In staggered settings, decompose the TWFE estimate into its component 2×2 DID comparisons and their weights. Are any comparisons receiving negative weights? Are the timing groups contributing most of the identification credible?
- [ ] **Callaway-Sant'Anna or equivalent**: Estimate group-time ATTs using a heterogeneity-robust estimator. Do the aggregated results differ meaningfully from TWFE?

#### C.2 IV Robustness

- [ ] **Alternative instrument sets**: If multiple instruments are available, estimate with each subset individually. Concordant results support the exclusion restriction; discordant results suggest at least one instrument is invalid.
- [ ] **Reduced form**: Report the reduced-form (instrument on outcome) directly. The reduced form is better-powered and does not suffer from weak-IV bias. If the reduced form is insignificant, the IV estimate is driven by amplification of noise.
- [ ] **OLS vs. IV comparison**: Report OLS alongside IV. If IV is much larger than OLS, consider whether this reflects LATE heterogeneity (compliers have larger effects) or an exclusion restriction violation. Very large IV/OLS ratios (e.g., 5x–10x) are a red flag.
- [ ] **LIML vs. 2SLS**: LIML is approximately median-unbiased even with many weak instruments, while 2SLS is biased toward OLS. Large discrepancies between LIML and 2SLS suggest weak instruments or many-instruments bias.
- [ ] **Sensitivity to instrument construction**: If the instrument involves constructed variables (e.g., Bartik shift-share, predicted values, simulated instruments), are results robust to plausible alternative constructions?
- [ ] **Plausible exogeneity bounds**: Conley-Hansen-Rossi (2012) bounds or similar methods: if the exclusion restriction is relaxed to allow a small direct effect of the instrument on the outcome, do conclusions survive?

#### C.3 RDD Robustness

- [ ] **Bandwidth sensitivity**: Report estimates at a range of bandwidths (50%, 75%, 100%, 125%, 150%, 200% of optimal). If the estimate is highly sensitive to bandwidth, the result is fragile.
- [ ] **Polynomial order robustness**: Estimate with local linear and local quadratic specifications. Results should not depend on the polynomial order. Never use global high-order polynomials (Gelman-Imbens 2019).
- [ ] **Donut hole**: Exclude observations within a small window of the cutoff. If the result changes substantially, it may be driven by manipulation/sorting near the cutoff.
- [ ] **Placebo cutoffs**: Estimate the "treatment effect" at artificial cutoffs away from the true cutoff. Significant effects at placebo cutoffs suggest that the functional form is driving the result rather than a genuine discontinuity.
- [ ] **Covariate discontinuities**: Test for discontinuities in pre-determined covariates at the cutoff. Significant covariate jumps invalidate the design.
- [ ] **Density continuity**: McCrary (2008) or Cattaneo-Jansson-Ma (2020) tests for bunching in the running variable. Bunching suggests manipulation.

### D. Sensitivity to Unobservables

- [ ] **Oster (2019) δ–β bounds**: For regression-based estimates, compute the Oster δ — the degree of selection on unobservables (relative to observables) required to explain away the result. Report δ for the coefficient of interest. If δ < 1 (unobservables would need to be more important than observables to eliminate the effect), the result is vulnerable. Conventional threshold: δ > 1 or bounds exclude zero.
- [ ] **R-squared movements**: Track how the coefficient and R-squared change as controls are added. Large R-squared increases with stable coefficients suggest observables absorb substantial confounding. Small R-squared increases suggest observables are uninformative about the treatment, making the Oster bounds loose.
- [ ] **Altonji-Elder-Taber ratio**: The ratio of the coefficient change when adding controls to the coefficient in the full specification. Large ratios suggest adding more controls would further change the estimate.
- [ ] **Rosenbaum bounds (for matching)**: For matching estimators, compute Rosenbaum's Γ — the factor by which matched units' odds of treatment would need to differ (due to an unobservable confounder) to alter the conclusion. Report the critical Γ. Low critical Γ (e.g., < 1.5) means a small unobserved confounder could flip the result.

### E. Inference Robustness

- [ ] **Alternative clustering**: Report results under multiple plausible clustering levels. If significance depends on the clustering choice, the inference is fragile. Explain which level is the primary specification and why.
- [ ] **Wild cluster bootstrap**: For few-cluster settings, report wild cluster bootstrap p-values (Cameron-Gelbach-Miller 2008). If they differ substantially from asymptotic cluster-robust p-values, the latter are unreliable.
- [ ] **Randomization inference**: For designs with a small number of treated units, report permutation p-values under the sharp null. These provide exact p-values and do not rely on asymptotic approximations.
- [ ] **Conley spatial standard errors**: If units are geographically proximate, report standard errors that allow for spatial correlation. Vary the distance cutoff to check sensitivity.
- [ ] **Multiple testing corrections**: If results are reported for many outcomes or subgroups, report adjusted p-values (Romano-Wolf, Bonferroni-Holm, or Benjamini-Hochberg). Which results survive after correction?

### F. Structural Estimation Robustness

- [ ] **Alternative moment conditions**: Are structural estimates robust to using different moment conditions? If the model is over-identified, dropping or replacing moments should produce similar estimates. Large shifts suggest model misspecification.
- [ ] **Functional form sensitivity**: Vary distributional assumptions (e.g., Type I Extreme Value vs. Normal for discrete choice unobservables, lognormal vs. exponential for heterogeneity distributions). If parameter estimates shift substantially, conclusions depend on distributional assumptions.
- [ ] **Number of simulation draws**: For simulated estimators (MSM, simulated MLE), double the number of draws and check whether estimates and standard errors change. Insufficient draws introduce simulation noise.
- [ ] **Starting value sensitivity**: Run the optimizer from many different starting points. If different starting points yield different parameter estimates, the objective function has multiple local optima and the global optimum may not have been found.
- [ ] **Alternative estimators**: Compare estimates from different estimators (GMM vs. MLE, different weighting matrices, one-step vs. two-step GMM). Concordance supports specification; divergence suggests misspecification or weak identification of some parameters.
- [ ] **Model fit on non-targeted moments**: After estimating on targeted moments, compute the model's predictions for moments not used in estimation. Poor fit on non-targeted moments suggests the model is overfitting the targeted moments and does not capture the data-generating process.

### G. Meta-Robustness Principles

- [ ] **Are robustness checks genuine stress tests or confirmatory exercises?** A robustness check that tests a variation the researcher knows will work is not informative. The most valuable robustness checks are those the researcher fears will fail. Demand checks that could plausibly flip the result.
- [ ] **Specification curve / multiverse analysis**: Map the full space of defensible specifications and report the distribution of estimates. What fraction of reasonable specifications yield significant results? What fraction yield the same sign? This is the gold standard for specification robustness (Simonsohn, Simmons, Nelson 2020).
- [ ] **Is the primary specification pre-declared?** If the primary specification was chosen after examining results, all specifications have equal standing and the "robustness" framing is misleading. The primary specification should be justified ex ante on methodological grounds, not chosen for its results.
- [ ] **Cherry-picked robustness**: Are the robustness checks reported a biased subset of all checks conducted? If 20 robustness checks were run and only 10 are reported (the 10 that worked), the robustness section is misleading. All conducted checks should be reported, including failures.
