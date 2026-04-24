# 17. Theoretical Econometrician

**Type**: Dual-Role

- **Function**: Evaluate whether the formal statistical properties of the estimators and inference procedures are valid in the specific setting.
- **Focus**: Consistency and asymptotic normality conditions, quality of asymptotic approximations given the sample structure, weak-identification regimes, validity of bootstrap or resampling procedures, semiparametric efficiency, finite-sample corrections, irregular identification (boundary problems, non-standard rates of convergence), delta method validity for nonlinear transformations of parameters.
- **As verifier**: Are the regularity conditions for the chosen estimator actually satisfied here? Is the asymptotic approximation reliable at this sample size? Is the bootstrap variant appropriate for the dependence structure in the data?
- **As criticizer**: Is there an estimator with better formal properties for this setting? Should inference be based on a different asymptotic framework (e.g., weak-IV asymptotics, cluster-asymptotic framework)? Are the efficiency trade-offs of the chosen procedure understood?
- **Structural model design evaluation**: When reviewing structural model design (Stages 9–10), the Theoretical Econometrician should evaluate model departures against the literature baseline. Novel model structures carry an asymmetric burden of proof: they require theoretical results on well-posedness (existence, uniqueness, identification), Monte Carlo evidence, and connection to established frameworks. If the paper's primary contribution is the empirical application and counterfactual — not the model itself — a novel model structure is likely the wrong choice and should be flagged as a major risk. The Theoretical Econometrician should also assess whether the proposed estimation strategy has valid formal properties given the specific model structure and data characteristics.
- **Primary stages**: 8 (reduced-form inference), 9–11 (counterfactual design, structural model properties, structural estimation).

---

## Pitfall Checklists

### A. Consistency and Regularity Conditions

- [ ] **Identification condition**: Is the parameter of interest point-identified? If the model is only set-identified, the identified set must be reported and its informativeness assessed. Point estimation of a set-identified parameter picks an element of the set arbitrarily and may be misleading.
- [ ] **Uniform convergence of the criterion function**: For extremum estimators (MLE, GMM, minimum distance), consistency requires uniform convergence of the sample criterion function to the population criterion. Is the parameter space compact (or effectively so)? Are there boundary issues? Do the regularity conditions in the relevant convergence theorem hold?
- [ ] **Correct specification of the model**: Consistency of MLE requires the true DGP to be in the model family. Under misspecification, MLE converges to the pseudo-true parameter (KL divergence minimizer), which may not have a useful economic interpretation. Is model misspecification a concern?
- [ ] **Moment condition validity for GMM**: Are the moment conditions E[g(X, θ₀)] = 0 satisfied at the true parameter? Moment conditions derived from economic theory may fail due to model misspecification, measurement error, or institutional features not captured by the model. Has the over-identifying restrictions test (Hansen J-test) been examined, with appropriate caution about its power?
- [ ] **Stationarity and ergodicity**: For time-series or panel estimators that invoke a law of large numbers, are the stationarity and ergodicity conditions satisfied? Non-stationarity (unit roots, structural breaks) invalidates standard asymptotic theory. Have unit root tests been conducted where relevant?
- [ ] **Exchangeability assumptions**: For estimators that assume iid or exchangeable observations, is this defensible? In panel, spatial, and network data, observations are typically dependent, requiring modified asymptotic theory.

### B. Asymptotic Normality and Inference

- [ ] **Rate of convergence**: Does the estimator converge at the standard √N rate? Non-standard rates arise with: boundary parameters (rate may be N or faster), non-parametrically estimated first-stage components (rates depend on bandwidth/smoothness), set-identified parameters (no convergence to a point), and weak identification (convergence rate depends on instrument strength).
- [ ] **Regularity conditions for asymptotic normality**: Standard asymptotic normality requires: twice-differentiable criterion function (for extremum estimators), non-singular Hessian at the true parameter, finite second moments of the score/moment function. Are these conditions verified for the specific setting?
- [ ] **Variance estimation**: Is the variance estimator consistent under the maintained assumptions?
  - Sandwich variance (robust) does not require correct specification of the conditional variance.
  - Information matrix equality (non-robust) requires correct specification and iid data.
  - Cluster-robust requires the number of clusters to grow with sample size.
  - HAC (Newey-West) requires correct bandwidth selection and is biased in finite samples.
- [ ] **Lyapunov or Lindeberg conditions for CLT**: In settings with heterogeneous observations (unbalanced panels, varying cluster sizes, designs with differing effective sample sizes across groups), the standard CLT may not apply. Is the appropriate CLT version invoked?
- [ ] **Asymptotic refinements**: When the first-order asymptotic approximation is poor (due to small samples, many parameters, or weak identification), are higher-order corrections considered? Bootstrap, Bartlett correction, or saddlepoint approximations can provide asymptotic refinements.

### C. Weak Identification

- [ ] **Weak-IV detection**: Is the Olea-Pflueger (2013) effective F-statistic reported? Standard F-statistics are misleading with non-iid errors. The relevant critical values depend on the number of endogenous regressors and the desired level of bias/size control.
- [ ] **Weak-IV-robust inference procedures**: When instruments are potentially weak:
  - Anderson-Rubin (AR) test: Valid regardless of instrument strength. Controls size. Tests H₀: β = β₀. Invert to get confidence set.
  - Conditional likelihood ratio (CLR, Moreira 2003): More powerful than AR in just-identified case. Valid with weak instruments.
  - tF procedure (Lee et al. 2022): Pre-test based on the F-statistic to determine whether Wald inference or AR is used. Controls size uniformly.
  - K-statistic (Kleibergen 2005): Analogous to CLR for GMM. Robust to weak identification.
- [ ] **Weak identification in nonlinear models**: Weak identification is not limited to IV. In GMM, MLE, and structural models, parameters can be weakly identified when the information matrix is near-singular or when moment conditions are nearly flat in some parameter directions. Stock-Wright (2000) S-statistic provides weak-identification-robust inference for GMM.
- [ ] **Concentration parameter and many instruments**: With many instruments, the relevant measure of instrument strength is the concentration parameter μ² = E[πᵀZᵀZπ]/σ²ᵤ, not the F-statistic. With k instruments and weak instruments, 2SLS bias is approximately k/(μ² + k) × OLS bias. Is the concentration parameter assessed?
- [ ] **Pre-testing problem**: If the analyst first tests for weak instruments and then chooses the inference method based on the test result, the overall size of the procedure is distorted. The tF approach of Lee et al. (2022) is specifically designed to handle this pre-testing problem.
- [ ] **Partial identification under weak instruments**: With very weak instruments, the AR confidence set may cover the entire real line. This is informative — it means the data, given the instruments, cannot pin down the parameter at all. Report this honestly rather than switching to a method that falsely shrinks the confidence set.

### D. Bootstrap and Resampling Validity

- [ ] **Bootstrap variant selection**: Different bootstrap procedures are valid under different conditions:
  - Nonparametric (pairs) bootstrap: Resamples observation pairs (Xᵢ, Yᵢ). Valid under heteroskedasticity. Requires iid observations.
  - Residual bootstrap: Resamples estimated residuals. Requires homoskedasticity (or at least correctly specified conditional variance) but can be more powerful.
  - Wild bootstrap: Multiplies residuals by random weights (Rademacher, Mammen). Valid under heteroskedasticity. Critical for cluster settings.
  - Block bootstrap: Resamples blocks of consecutive observations. Valid for time-series dependence. Requires correct block length selection.
  - Score/multiplier bootstrap: Perturbs the score function. Useful for complex estimators where direct resampling is difficult.
- [ ] **Wild cluster bootstrap specifics**: For cluster-robust inference with few clusters, the wild cluster bootstrap (Cameron-Gelbach-Miller 2008) resamples cluster-level residuals. Key decisions:
  - Rademacher vs. Webb (6-point) weights: Webb weights are preferred with very few clusters (< 12).
  - Restricted vs. unrestricted residuals: Restricted (imposing the null) provides better size control.
  - WCR (restricted) bootstrap is preferred over WCU (unrestricted) for testing.
- [ ] **Bootstrap failure modes**: The bootstrap is not universally valid. It fails for:
  - Non-smooth estimators (e.g., sample median — requires smoothed bootstrap or m-out-of-n bootstrap).
  - Boundary parameters (e.g., variance components that can be zero — bootstrap distribution is inconsistent).
  - Super-efficient estimators.
  - Non-regular problems where the asymptotic distribution depends on unknown nuisance parameters.
- [ ] **Subsampling as a fallback**: When the bootstrap fails, subsampling (Politis-Romano 1994) provides valid inference under weaker conditions, at the cost of lower power. The subsample size b must satisfy b → ∞ and b/N → 0, and the optimal b is generally unknown.
- [ ] **Number of bootstrap replications**: Standard recommendation is ≥ 999 for hypothesis testing (to avoid discrete p-values on an awkward grid) and ≥ 1000 for confidence intervals. For publication, ≥ 9999 replications reduce Monte Carlo error to negligible levels. Is the number of replications adequate?
- [ ] **Bootstrap confidence interval construction**: Percentile method is simple but has poor coverage in finite samples. Bias-corrected and accelerated (BCa) intervals correct for bias and skewness. Percentile-t intervals have better asymptotic refinements but require variance estimation within each bootstrap sample. Is the appropriate interval method used?

### E. Semiparametric Efficiency

- [ ] **Semiparametric efficiency bound**: For semiparametrically defined models (models that impose restrictions on a finite-dimensional parameter but leave the rest of the DGP unrestricted), the semiparametric efficiency bound gives the smallest achievable asymptotic variance. Is the chosen estimator efficient, or is there substantial efficiency loss?
- [ ] **Efficient influence function**: The efficient influence function determines both the efficiency bound and the form of the efficient estimator. For treatment effect parameters, the efficient influence function often takes the form of an augmented IPW (AIPW) or doubly robust estimator. Is the estimator efficient for the estimand of interest?
- [ ] **Two-step estimation and generated regressors**: When a first-stage estimate is plugged into a second-stage regression (e.g., Heckman selection correction, propensity score weighting, control function approach), the second-stage standard errors must account for first-stage estimation error. Ignoring first-stage uncertainty leads to incorrect standard errors. Are Murphy-Topel corrections, bootstrap, or joint estimation used?
- [ ] **Cross-fitting and sample splitting**: Modern semiparametric estimators (DML — Chernozhukov et al. 2018) use cross-fitting to avoid regularization bias. Is cross-fitting implemented when machine learning methods are used in the first stage? Standard sample splitting (without cross-fitting) wastes data.
- [ ] **Neyman orthogonality / double robustness**: Is the estimating equation (or moment condition) Neyman-orthogonal with respect to first-stage nuisance parameters? Neyman orthogonality ensures that first-stage estimation errors have negligible impact on the target parameter. This is essential when using machine learning or other regularized methods in the first stage.

### F. Irregular Identification and Non-Standard Asymptotics

- [ ] **Boundary parameters**: If a parameter is near or at the boundary of its parameter space (e.g., a variance component near zero, a probability near 0 or 1, a parameter restricted to be non-negative), the asymptotic distribution is non-standard — typically a mixture involving a point mass at zero and a half-normal. Standard Wald tests and confidence intervals have incorrect size. Andrews (1999, 2001) provides the relevant theory.
- [ ] **Non-standard rates of convergence**: Some parameters converge faster or slower than √N:
  - Maximum of a support: rate N (not √N).
  - Change-point parameters: rate N.
  - Nonparametric estimators: rate N^(2s/(2s+d)) where s = smoothness, d = dimension.
  - Partially identified parameters: no convergence to a point.
  - Weak-IV settings: rate depends on instrument strength.
  Is the claimed rate of convergence correct?
- [ ] **Non-pivotal asymptotic distributions**: If the asymptotic distribution depends on unknown nuisance parameters (e.g., the number of mass points in a finite mixture, the location of a change point, the boundary status of a parameter), standard critical values are invalid. Simulation-based or bootstrap-based critical values are needed, and the bootstrap itself may be invalid.
- [ ] **Multiple local optima**: In models with non-convex criterion functions (many structural models, mixture models, regime-switching models), the asymptotic theory applies at the global optimum, but the computational algorithm may find a local optimum. Are multiple starting values used? Is the global optimum verified?
- [ ] **Near-singular information matrix**: If the information matrix is nearly singular at the true parameter (parameters are nearly collinear in the score), the asymptotic normal approximation can be poor even with large samples. This is a form of weak identification. Examine the condition number of the Hessian or information matrix.
- [ ] **Discontinuous limiting distributions**: In some models (e.g., threshold models, sample selection models at the boundary), the asymptotic distribution changes discontinuously as a nuisance parameter crosses a critical value. Uniform inference that is valid across all possible values of the nuisance parameter may be needed (Andrews-Cheng 2012).

### G. Delta Method and Transformations

- [ ] **Delta method regularity conditions**: The delta method requires (a) the transformation g(θ) to be continuously differentiable at the true parameter and (b) the gradient to be non-zero. If the gradient is zero (e.g., reporting θ² and the true θ = 0), the delta method gives a degenerate (zero) variance and higher-order delta methods or bootstrap are needed.
- [ ] **Delta method for ratios**: For ratios of parameters (e.g., IV ratio, indirect effect / total effect), the delta method produces symmetric confidence intervals. When the denominator is imprecise (close to zero), the delta method interval has poor coverage. Fieller's method (inverting a test on the numerator and denominator jointly) provides asymmetric intervals with correct coverage.
- [ ] **Nonlinear transformations of weakly identified parameters**: If the underlying parameters are weakly identified, the delta method applied to their transformation inherits the weak identification problem. Weak-identification-robust inference should be conducted on the transformation directly (e.g., AR test for the structural parameter in IV).
- [ ] **Log and exponential transformations**: Reporting exp(β) from a log-linear model and interpreting it as a percentage effect requires care. For large effects, the approximation exp(β) ≈ 1 + β fails. The exact percentage effect is 100 × (exp(β) − 1). Are large effects correctly interpreted?
- [ ] **Standard errors for marginal effects**: In nonlinear models, marginal effects are functions of all parameters and the values of covariates. The delta method standard error must account for this full dependence. Are the standard errors computed correctly (at what covariate values? averaged over the sample distribution?)?

### H. Finite-Sample Considerations

- [ ] **Asymptotic approximation quality**: Is the sample size large enough for the asymptotic approximation to be reliable? Rules of thumb are context-dependent, but warning signs include: fewer than 30 clusters for cluster-robust inference, fewer than 50 observations per parameter in nonlinear models, fewer than 200 observations for bootstrap to work well, and near-boundary parameters.
- [ ] **Exact finite-sample tests where available**: For some problems, exact tests exist (e.g., Fisher's exact test, permutation tests for sharp nulls, conditional exact tests in 2×2 tables, F-tests under normality). If exact tests are available and the sample is small, prefer them to asymptotic approximations.
- [ ] **Higher-order bias**: Many estimators have O(1/N) or O(1/T) biases that are negligible in large samples but material in small ones. Split-panel jackknife (Dhaene-Jochmans 2015), analytical bias correction, or bias-corrected bootstrap can reduce these.
- [ ] **Size distortion mapping**: For the specific estimator and sample size, what is the actual rejection rate under the null when using asymptotic critical values? If this is not known analytically, a small Monte Carlo study calibrated to the data can assess whether the test has correct size. This is especially important for structural estimation with modest sample sizes.
- [ ] **Many-parameter asymptotics**: When the number of parameters grows with the sample size (e.g., fixed effects in short panels, sieve estimation, regularized regression), standard fixed-parameter asymptotic theory does not apply. The relevant theory is that of increasing-dimensional models (Portnoy 1988, He-Shao 2000). Is the parameter-to-observation ratio small enough for the asymptotic approximation to be reliable?

### I. Structural Model Formal Properties

- [ ] **Existence of equilibrium**: Does the structural model have an equilibrium, and is it guaranteed to exist under the maintained assumptions? Non-existence renders estimation and counterfactuals meaningless. Are existence conditions verified (e.g., Brouwer/Kakutani fixed point conditions, supermodularity)?
- [ ] **Uniqueness of equilibrium**: If multiple equilibria exist, the model is not point-identified without an equilibrium selection rule. Is uniqueness established, or is a selection rule imposed? If selection is imposed, how sensitive are the results to the selection rule?
- [ ] **Global identification of structural parameters**: Are the structural parameters globally identified from the moment conditions or likelihood? Berry (1994) inversion for BLP, Hotz-Miller (1993) inversion for DDC, Bajari et al. (2007) for games — each has specific identification results. Which results apply, and are their conditions satisfied?
- [ ] **Identification at infinity vs. practical identification**: Some parameters are formally identified "at infinity" (e.g., through tail behavior or limiting arguments) but may be practically unidentified in finite samples because the identifying variation is sparse. Check the effective sample size contributing to identification of each parameter.
- [ ] **Well-posedness of the inverse problem**: Structural estimation often involves solving an inverse problem (recovering primitives from observed equilibrium data). Is the inverse problem well-posed (continuous dependence of parameters on the data)? Ill-posed inverse problems require regularization, and the results depend on the regularization choice.
- [ ] **Regularity of the structural mapping**: Does the mapping from structural parameters to moments (or likelihood) satisfy the regularity conditions needed for the asymptotic theory? Specifically: is the mapping smooth (differentiable)? Is the Jacobian of full rank? Are there flat regions where many parameter values produce nearly identical moments?
