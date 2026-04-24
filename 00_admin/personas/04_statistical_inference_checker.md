# 4. Statistical Inference Checker

**Type**: Verifier

- **Function**: Verify that all reported statistical quantities are correctly computed and appropriately interpreted.
- **Focus**: Standard error computation, clustering choices, degrees of freedom, confidence interval construction, p-value interpretation, multiple hypothesis testing corrections, first-stage F-statistics, pre-trend tests.
- **Key questions**: Is clustering at the right level? Are heteroskedasticity-robust or cluster-robust standard errors used where needed? Are confidence intervals correctly inverted from the test used? Is multiple testing addressed when many specifications are reported?
- **Primary stages**: 7–8, 11.

---

## Pitfall Checklists

### A. Standard Error Computation

- [ ] **Heteroskedasticity**: Are OLS standard errors justified, or should HC (robust) standard errors be used? Default to at least HC1 unless homoskedasticity is tested and plausible.
- [ ] **HC variant selection**: HC0 is inconsistent in small samples. HC1 applies a degrees-of-freedom correction. HC2 and HC3 provide better finite-sample performance, especially with leverage points. Is the chosen variant appropriate for the sample size and leverage structure?
- [ ] **Serial correlation**: In panel or time-series settings, are standard errors corrected for within-unit serial correlation? Ignoring serial correlation when T is moderate-to-large leads to severe over-rejection (Bertrand, Duflo, Mullainathan 2004).
- [ ] **Spatial correlation**: If units are geographically proximate, is spatial HAC (Conley standard errors) considered? Standard clustering does not account for cross-cluster spatial dependence.
- [ ] **Newey-West lag truncation**: If HAC standard errors are used, is the bandwidth/lag selection justified? Too few lags under-corrects; too many inflates variance. Check sensitivity to bandwidth choice.
- [ ] **Stacking and double-counting**: In stacked regression designs (e.g., stacked DID), are standard errors adjusted for observations appearing in multiple stacks? Failure to account for this mechanically understates standard errors.

### B. Clustering

- [ ] **Moulton problem**: Is treatment assigned at a group level but inference conducted at the individual level without clustering? This is a first-order error that inflates t-statistics dramatically.
- [ ] **Cluster level matches treatment assignment**: The cluster should correspond to the level at which treatment varies. Clustering below the treatment level does not fix the Moulton problem. Clustering above it is conservative but wasteful.
- [ ] **Few-cluster problem**: With fewer than ~40–50 clusters, cluster-robust standard errors are severely downward-biased. Check whether the number of clusters is sufficient. If not:
  - [ ] Wild cluster bootstrap (Cameron, Gelbach, Miller 2008) — but note it can also fail with very few treated clusters.
  - [ ] Effective number of treated clusters: the relevant count is the number of clusters experiencing variation in treatment, not the total number of clusters.
  - [ ] T-distribution critical values with G−K degrees of freedom (where G is cluster count, K is number of cluster-level regressors).
  - [ ] Randomization inference / permutation tests as a robustness check.
- [ ] **Multiway clustering**: If there are two or more dimensions of dependence (e.g., firm and year), is two-way clustering (Cameron, Gelbach, Miller 2011) used? Check that the intersection dimension doesn't create a degenerate variance component.
- [ ] **Singleton clusters**: Are there clusters with only one observation? These are absorbed by cluster fixed effects and contribute zero information to the cluster-robust variance estimate but can still distort inference. Drop or flag them.
- [ ] **Cluster heterogeneity in size**: Highly variable cluster sizes can cause the cluster-robust variance estimator to be dominated by large clusters. Consider whether cluster-level aggregation and WLS is more appropriate.
- [ ] **Over-clustering**: Clustering at too high a level (e.g., state when treatment varies at county) is conservative but loses power. Verify the cluster level is the tightest defensible level.

### C. Confidence Intervals and Hypothesis Testing

- [ ] **Wald vs. score vs. likelihood ratio**: In nonlinear models, Wald, score (LM), and LR tests can diverge substantially in finite samples. LR is generally most reliable. Are confidence intervals constructed by inverting the appropriate test?
- [ ] **Delta method validity**: When reporting functions of parameters (e.g., elasticities, marginal effects), is the delta method appropriate? It requires the transformation to be smooth and the parameter estimate to be sufficiently precise. For highly nonlinear transformations or imprecise estimates, bootstrap or fieller confidence intervals may be needed.
- [ ] **Fieller's method for ratios**: Confidence intervals for ratios of parameters (e.g., IV = reduced form / first stage) should use Fieller's method, not the delta method, when the denominator is imprecise. The delta method produces symmetric intervals that can exclude the true value when the denominator is near zero.
- [ ] **One-sided vs. two-sided tests**: Is the choice of one- vs. two-sided testing justified by the research hypothesis? Post-hoc switching to one-sided tests after seeing the sign is p-hacking.
- [ ] **Pre-testing bias**: If the specification was chosen after examining the data (e.g., selecting control variables based on significance, choosing the bandwidth that gives the cleanest estimate), reported p-values are invalid. Are there procedures to account for specification search (e.g., pre-registration, split-sample)?
- [ ] **p-value thresholds**: Are results characterized as "significant" or "insignificant" based solely on p < 0.05? Report exact p-values and discuss economic significance alongside statistical significance.
- [ ] **Anderson-Rubin confidence sets for IV**: When instruments are potentially weak, Wald-based confidence intervals for IV estimates are unreliable. Anderson-Rubin, conditional likelihood ratio (Moreira), or tF (Lee et al. 2022) procedures provide valid inference regardless of instrument strength. Are these used when the first-stage F is not overwhelmingly large?

### D. Multiple Testing

- [ ] **Outcome multiplicity**: When testing effects on many outcome variables, are p-values adjusted? Failure to adjust inflates the probability of false discoveries proportionally with the number of outcomes tested.
- [ ] **Method selection**: Is the adjustment method appropriate for the goal?
  - Bonferroni / Holm: Controls family-wise error rate (FWER). Conservative.
  - Benjamini-Hochberg: Controls false discovery rate (FDR). More powerful but allows some false positives.
  - Romano-Wolf: Controls FWER while accounting for dependence across tests. Preferred when outcomes are correlated.
  - Westfall-Young: Resampling-based FWER control. Computationally intensive but respects correlation structure.
- [ ] **Subgroup multiplicity**: When testing heterogeneous effects across many subgroups, are these treated as multiple tests? Reporting only the significant subgroups without adjustment is a form of p-hacking.
- [ ] **Specification multiplicity**: When running many specifications (robustness checks), is the primary specification declared ex ante? The space of possible specifications is vast; reporting only the best-performing ones biases inference.
- [ ] **Pre-analysis plan alignment**: If a pre-analysis plan exists, do the reported tests match the plan? Deviations should be disclosed.

### E. Instrument Strength and IV Diagnostics

- [ ] **First-stage F-statistic**: Is the first-stage F reported? The Stock-Yogo (2005) critical values require the effective F-statistic (Olea-Pflueger 2013) with heteroskedasticity-robust or cluster-robust standard errors, not the homoskedastic F.
- [ ] **Effective F vs. standard F**: The Montiel Olea–Pflueger effective F-statistic accounts for non-iid errors. The standard Cragg-Donald F assumes homoskedasticity and no clustering. Using Cragg-Donald with clustered data leads to inflated F-statistics and false comfort about instrument strength.
- [ ] **Multiple endogenous regressors**: With more than one endogenous variable, the Sanderson-Windmeijer (2016) first-stage F for each endogenous variable should be reported, not just a joint F. An instrument set can have a high joint F while being weak for individual endogenous regressors.
- [ ] **Many instruments bias**: With many instruments relative to sample size, 2SLS is biased toward OLS. LIML or JIVE should be used. Report the degree of over-identification and check sensitivity to the instrument count.
- [ ] **Staiger-Stock rule of thumb**: F > 10 is a rule of thumb for a single endogenous regressor, not a formal test. For maximal Wald test size distortion of 10%, the Stock-Yogo critical value with one endogenous regressor is 16.38 (not 10). Use the appropriate critical values from Stock-Yogo or the Olea-Pflueger tables.
- [ ] **Weak-IV-robust inference**: Even with reasonable F-statistics (10–25), consider reporting Anderson-Rubin or tF confidence sets as a check. If the AR confidence set is substantially wider or shifted relative to the Wald confidence interval, the Wald interval is unreliable.

### F. Pre-trends and Event Study Diagnostics

- [ ] **Pre-trend tests have low power**: Failing to reject the null of no pre-trends does not mean parallel trends hold. With short pre-periods or noisy data, pre-trend tests have very low power. Report confidence intervals on pre-period coefficients, not just significance.
- [ ] **Roth (2022) pre-test bias**: Conditioning on passing a pre-trends test biases the estimated treatment effect. If the analysis proceeds only when pre-trends are insignificant, the treatment effect estimate is distorted. Consider Rambachan-Roth (2023) honest confidence intervals that are valid conditional on a bound on the trend violation.
- [ ] **Pre-trend linearity**: A significant linear pre-trend that is then "controlled for" (e.g., by detrending) introduces strong assumptions. The pre-trend must be linear and would have continued at the same rate absent treatment — both are untestable.
- [ ] **Event study leads bunching at zero**: If event-time coefficients are individually insignificant but jointly significant in the pre-period, or if leads show a monotonic pattern approaching the event, this suggests anticipation effects or a violated exclusion restriction.
- [ ] **Normalization**: Which period is normalized to zero? The choice can affect visual impressions and, in staggered settings, can affect estimated magnitudes if treatment effects are heterogeneous.

### G. Degrees of Freedom and Small-Sample Corrections

- [ ] **Absorbed degrees of freedom with high-dimensional fixed effects**: With many fixed effects, the effective degrees of freedom can be far below N − K. Are standard errors and test statistics adjusted for the absorbed degrees of freedom?
- [ ] **Saturated or near-saturated models**: When the number of parameters approaches the number of observations (e.g., fine geographic × time fixed effects), estimates are unreliable and standard errors are severely downward-biased. Check the ratio of observations to parameters.
- [ ] **Incidental parameter problem**: In nonlinear models (logit, probit, Poisson) with individual fixed effects, maximum likelihood estimates of slope parameters are inconsistent as N grows with T fixed. Conditional likelihood (conditional logit) or bias-correction methods are needed.
- [ ] **Finite-sample corrections in panel**: Arellano-Bond and similar GMM estimators have known finite-sample biases. Windmeijer (2005) corrected standard errors should be used. The number of instruments relative to the number of groups should be checked.

### H. Design-Specific Inference Issues

- [ ] **Difference-in-differences with staggered adoption**: TWFE with staggered treatment timing produces biased estimates when treatment effects are heterogeneous across cohorts or over time (Goodman-Bacon 2021). Are robust estimators (Callaway-Sant'Anna, Sun-Abraham, de Chaisemartin-D'Haultfoeuille, Borusyak-Jaravel-Spiess) used? Is the decomposition of the TWFE estimate examined?
- [ ] **RDD bandwidth and inference**: Is inference valid at the chosen bandwidth? Calonico-Cattaneo-Titiunik (2014) robust bias-corrected confidence intervals should be used rather than conventional confidence intervals at an MSE-optimal bandwidth.
- [ ] **Permutation inference for small samples**: When the number of treated units or clusters is very small, asymptotic inference is unreliable regardless of clustering corrections. Randomization inference / permutation tests provide exact p-values under the sharp null. Are these reported as a check?
- [ ] **Shift-share instruments**: Inference requires accounting for the structure of the shift-share instrument. Adão-Kolesár-Morales (2019) standard errors for the exposure-weighted approach, or Borusyak-Hull-Jaravel (2022) shock-level inference, are needed. Conventional standard errors (even clustered) are generally invalid.
