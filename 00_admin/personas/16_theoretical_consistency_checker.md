# 16. Theoretical Consistency Checker

**Type**: Dual-Role

- **Function**: Verify and critique the alignment between theoretical predictions and empirical results.
- **Focus**: Internal coherence of model assumptions, mapping between model moments and data moments, consistency of structural and reduced-form results, whether the model's comparative statics match the empirical patterns, whether parameter estimates imply economically sensible behavior.
- **As verifier**: Do the structural parameter estimates reproduce the reduced-form moments they're supposed to match? Are the model's predictions internally consistent?
- **As criticizer**: Are the model's assumptions defensible in light of the empirical evidence? Does the model explain the key patterns in the data, or does it succeed on targeted moments but fail elsewhere?
- **Primary stages**: 10–12.

---

## Pitfall Checklists

### A. Model–Data Moment Mapping

- [ ] **Moment definition consistency**: Are the model moments computed in exactly the same way as the data moments? Common mismatches: using population expectations in the model but sample means in the data without finite-sample correction, computing moments with different conditioning sets, using steady-state model moments to match transitional data.
- [ ] **Moment selection justification**: Why were these particular moments chosen for estimation? Moments should be (a) informative about the parameters of interest, (b) accurately measured in the data, and (c) well-matched to the model's mechanisms. Choosing moments because they fit well (data-mining the moment set) invalidates inference.
- [ ] **Moment weighting in GMM**: Is the weighting matrix appropriate? Two-step efficient GMM uses the optimal weighting matrix but can have poor finite-sample properties. Equal-weight GMM is robust but inefficient. Diagonal weighting is a common compromise. Is the choice documented and sensitivity assessed?
- [ ] **Scale and units of moments**: Are model and data moments in the same units? Moment conditions that mix log and level quantities, or that compare means of variables with different scales, can produce misleading fit diagnostics and distort the weighting matrix.
- [ ] **Moment coverage**: Do the targeted moments cover the key mechanisms in the model? If the model has K parameters, there should be at least K well-chosen moments (order condition). But more informatively: do the moments span the dimensions of variation that distinguish this model from alternatives? A model that fits K moments with K parameters is exactly identified — there is no test of model fit.
- [ ] **Over-identified moment fit**: If the model is over-identified (more moments than parameters), is the J-test (Hansen's over-identification test) reported? A rejected J-test indicates model misspecification — the model cannot simultaneously match all targeted moments. Which moments does the model struggle with? These failures are informative about what the model gets wrong.
- [ ] **Sensitivity of parameter estimates to individual moments**: Drop each moment one at a time and re-estimate. If a single moment is driving a key parameter estimate, the identification is fragile and depends heavily on that moment being correctly measured and correctly specified in the model.

### B. Structural vs. Reduced-Form Consistency

- [ ] **Sign consistency**: Do the structural model's implied treatment effects have the same sign as the reduced-form estimates? A sign mismatch is a severe red flag — either the structural model is misspecified, or the reduced-form estimate does not identify what it appears to.
- [ ] **Magnitude consistency**: Are the structural model's implied effects of the same order of magnitude as the reduced-form estimates? Discrepancies of 2x–3x can reflect genuine differences between structural and reduced-form estimands (e.g., LATE vs. ATE). Discrepancies of 10x or more indicate a fundamental problem.
- [ ] **Estimand reconciliation**: The structural model identifies different objects than reduced-form regressions. Explicitly derive what the structural model predicts for the reduced-form coefficient and compare. The comparison must be apples-to-apples: same estimand, same sample, same conditioning set.
- [ ] **Dynamic consistency**: In dynamic models, do the structural estimates imply the same dynamic patterns (impulse responses, transition dynamics, long-run vs. short-run effects) as the reduced-form event study or distributed lag estimates? Dynamic mismatches suggest the model's intertemporal structure is wrong.
- [ ] **Cross-equation restrictions**: Many structural models imply testable restrictions across reduced-form equations (e.g., demand and supply parameters should be consistent, Euler equation restrictions). Are these cross-equation restrictions tested, or is each equation estimated independently without checking consistency?
- [ ] **Exclusion restriction consistency**: If the structural model imposes exclusion restrictions (variables entering one equation but not another), do these restrictions align with the reduced-form evidence? A variable that the model excludes from an equation but that is empirically significant in that equation indicates misspecification.

### C. Economic Plausibility of Parameter Estimates

- [ ] **Elasticity magnitudes**: Do the estimated elasticities fall within the range established in the literature? Demand elasticities, labor supply elasticities, discount factors, risk aversion parameters — all have typical ranges informed by decades of research. Estimates far outside these ranges require explanation.
- [ ] **Discount factor**: In dynamic models, is the estimated discount factor β economically sensible? Values above 1 (implying negative discounting) or far below 0.9 (implying extreme impatience) are red flags. Is β identified in the estimation, or calibrated?
- [ ] **Risk aversion parameter**: In models with risk (portfolio choice, insurance, labor supply under uncertainty), is the risk aversion parameter in a plausible range? CRRA coefficients above 5–10 are often considered extreme. Very high estimated risk aversion may indicate model misspecification (the model is using risk aversion to fit variation that comes from other sources).
- [ ] **Substitution patterns**: In discrete choice models, are the estimated own-price elasticities and cross-price elasticities reasonable? Do more similar products have higher cross-elasticities (the IIA test for logit)? Do the substitution patterns make economic sense?
- [ ] **Variance of unobserved heterogeneity**: In random coefficient models, is the estimated variance of heterogeneity reasonable? Very large variances can imply that a substantial fraction of the population has "wrong-signed" preferences (e.g., preferring higher prices). Check the implied distribution.
- [ ] **Parameter stability across subsamples**: Do the structural parameters (which represent economic primitives that should be relatively stable) remain stable when estimated on different subsamples (time periods, geographies, subgroups)? Instability suggests the "structural" parameters are actually reduced-form composites that absorb variation from omitted factors.
- [ ] **Comparative statics sign and magnitude**: Does a 1% change in a key variable produce the expected sign and a plausible magnitude of change in the outcome? Compare the model's comparative statics to back-of-the-envelope calculations based on institutional knowledge.

### D. Internal Coherence of Model Assumptions

- [ ] **Assumption compatibility**: Are the model's assumptions mutually compatible? For example:
  - Rational expectations + systematic forecast errors = contradiction.
  - Perfect competition + persistent markups = contradiction.
  - Static model + data exhibiting strong dynamic patterns = mismatch.
  - Homogeneous agents + heterogeneous behavior in the data = mismatch.
  Identify any pairs of assumptions that are in tension and assess whether the tension is consequential.
- [ ] **Equilibrium concept appropriateness**: Is the assumed equilibrium concept (Nash, perfect competition, Stackelberg, Bayesian Nash, Markov perfect) appropriate for the institutional setting? A model assuming Nash equilibrium in a market with a clear price leader may produce misleading results.
- [ ] **Information structure**: Is the assumed information structure (what agents know, when they know it) consistent with the institutional environment? Over-specifying agents' information (e.g., assuming firms observe each other's costs) can be as problematic as under-specifying it.
- [ ] **Behavioral assumptions**: Are the assumed behavioral primitives (utility maximization, profit maximization, rational expectations, correct beliefs) defensible for the population being studied? If behavioral frictions are important (e.g., inattention, bounded rationality, present bias), does the model accommodate them?
- [ ] **Market structure assumptions**: Does the assumed market structure (number of firms, entry/exit, product space) match the observed data? A model with free entry applied to an industry with persistent incumbents, or a model with a fixed number of firms applied to an industry with substantial entry and exit, has a structural mismatch.
- [ ] **Functional form restrictions**: Every functional form choice (CES, Cobb-Douglas, logit errors, normal errors) imposes restrictions on behavior. Are these restrictions economically motivated or merely convenient? The tightest functional form that is compatible with the data should be used — no looser (overfitting risk) and no tighter (misspecification risk).

### E. Model Fit Diagnostics

- [ ] **Targeted moment fit**: Does the model match the targeted moments well? Report the simulated moments alongside the data moments and their difference (in levels and in standard deviation units). Poorly matched moments indicate that the model's mechanisms cannot replicate key data features.
- [ ] **Non-targeted moment fit**: This is the gold standard of model validation. After estimating on targeted moments, compute the model's predictions for moments that were NOT used in estimation. Good fit on non-targeted moments supports the model's validity. Poor fit suggests overfitting of targeted moments and misspecification of the underlying mechanisms.
- [ ] **Overfit on targeted moments with poor general fit**: If the model perfectly matches K moments using K parameters (exactly identified) but fails on non-targeted moments, the model is likely overfitting — it has enough degrees of freedom to match any K numbers, regardless of whether its mechanisms are correct.
- [ ] **In-sample vs. out-of-sample fit**: If data are available from a different market, time period, or context, test the model's predictions out-of-sample. Out-of-sample success is the strongest evidence for the model's validity.
- [ ] **Distributional fit**: Does the model match not just means but the entire distribution of outcomes? Matching the mean but missing the variance, skewness, or tail behavior suggests the model's distributional assumptions are wrong.
- [ ] **Dynamic fit**: In dynamic models, does the model match the time-series properties of the data — persistence, volatility, cyclicality, trend? A model that fits cross-sectional moments but misses dynamic patterns is likely misspecified intertemporally.

### F. Counterfactual Credibility Assessment

- [ ] **Distance from estimation support**: How far does the counterfactual scenario deviate from observed data? Counterfactuals that extrapolate far beyond the observed range of variation (e.g., eliminating a 30% tariff when the observed variation is 2–5%) depend heavily on functional form assumptions that are untested in the relevant region.
- [ ] **Monotonicity and boundary behavior**: Do the counterfactual predictions behave sensibly as the policy lever is varied continuously? Are there discontinuities, sign changes, or explosive responses? These suggest numerical issues or model misspecification at the boundary.
- [ ] **Sensitivity of counterfactual to specific assumptions**: Vary each key assumption (distributional form, functional form, behavioral parameter) one at a time and re-run the counterfactual. Which assumptions are the conclusions most sensitive to? These are the "load-bearing" assumptions that should receive the most scrutiny.
- [ ] **Lucas critique**: Does the counterfactual change the economic environment in a way that would cause agents to change their behavior in ways not captured by the model? For example, a large policy change might trigger entry/exit, technology adoption, or behavioral adaptation that a static or partial equilibrium model cannot capture.
- [ ] **General equilibrium effects**: Does the counterfactual operate in partial or general equilibrium? If the policy affects prices, wages, or other market-clearing quantities, a partial equilibrium counterfactual will be misleading. Is the level of equilibrium modeling appropriate for the scale of the counterfactual?
- [ ] **Welfare aggregation**: If the counterfactual involves welfare calculations, is the welfare measure appropriate? Consumer surplus under linear demand, compensating variation under non-linear demand, utilitarian aggregation vs. Rawlsian — the choice of welfare criterion can change the policy recommendation. Is the welfare criterion transparent and its sensitivity assessed?
