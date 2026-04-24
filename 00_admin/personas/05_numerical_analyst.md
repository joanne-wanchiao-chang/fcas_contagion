# 5. Numerical Analyst

**Type**: Verifier

- **Function**: Verify the numerical reliability of computational procedures, especially optimization and simulation.
- **Focus**: Optimizer convergence diagnostics (gradient norms, Hessian conditioning, multiple starting values), simulation accuracy (Monte Carlo error, number of draws), numerical stability of matrix operations, floating-point issues.
- **Key questions**: Did the optimizer converge to a global (not local) optimum? Is the Hessian positive definite at the solution? Are results sensitive to starting values? Is the number of simulation draws sufficient for the required precision? Are there near-singular matrices?
- **Primary stages**: 10–12.

---

## Pitfall Checklists

### A. Optimization Convergence

- [ ] **Convergence criterion selection**: Which convergence criterion is used — gradient norm, parameter change, function value change, or a combination? Gradient-based criteria are preferred for extremum estimators. Function-value-change criteria can declare convergence prematurely when the objective is flat.
- [ ] **Convergence tolerance**: Is the tolerance tight enough? Default tolerances in many packages (e.g., 1e-4 for function value) may be too loose for structural estimation where the objective surface is flat near the optimum. Tighten to at least 1e-8 for gradient norm, 1e-10 for function value change.
- [ ] **Maximum iterations**: Did the optimizer reach the iteration limit? If so, it did not converge — the reported solution is not a local optimum. Increase iteration limits and check whether the optimizer is making progress.
- [ ] **Gradient norm at solution**: The gradient of the objective function at the solution should be numerically zero (within tolerance). A non-negligible gradient indicates convergence failure, even if the function value stopped changing. Report the final gradient norm.
- [ ] **Multiple starting values**: Always run the optimizer from many different starting points (at minimum 50–100 for moderately complex models, more for high-dimensional problems). Do all starting values converge to the same solution? If multiple local optima are found:
  - Report the global optimum (lowest criterion value for minimization).
  - Report the number and location of local optima.
  - Assess whether the parameter estimates at different optima imply economically different conclusions.
- [ ] **Starting value strategy**: Starting values should be (a) spread broadly across the parameter space, including economically implausible regions, (b) include estimates from simpler specifications or subsets of the data, (c) include random draws from a broad distribution. Do NOT use only a single "reasonable" starting value.
- [ ] **Simulated annealing or global optimizers**: For objectives known to be multimodal (e.g., mixture models, switching regression, non-convex structural models), consider simulated annealing, differential evolution, or particle swarm as a first pass, then refine with gradient-based methods. Was a global optimizer considered?
- [ ] **Optimizer selection**: Is the optimizer appropriate for the problem?
  - Newton-Raphson / BFGS: Best for smooth, well-conditioned problems. Requires reliable gradient (and sometimes Hessian) computation.
  - Nelder-Mead / simplex: Derivative-free but slow and unreliable in high dimensions. Avoid for serious structural estimation.
  - Constrained optimization (L-BFGS-B, augmented Lagrangian, interior point): Required when parameters have bound or inequality constraints. Does the solution lie on a constraint boundary? If so, the unconstrained standard errors are invalid.
  - EM algorithm: For mixture models and latent variable problems. Reliable convergence but slow near the optimum (linear convergence rate). Can be combined with Newton for final refinement.

### B. Hessian and Curvature Diagnostics

- [ ] **Positive definiteness of the Hessian**: At a local minimum, the Hessian of the objective function should be positive definite. Compute eigenvalues of the Hessian at the solution. All eigenvalues should be strictly positive. A zero or negative eigenvalue indicates:
  - The solution is a saddle point (not a minimum).
  - The model is not identified in the direction of the offending eigenvector.
  - The objective function is flat in some parameter direction (weak identification).
- [ ] **Condition number of the Hessian**: The ratio of the largest to smallest eigenvalue measures the conditioning. A condition number above 10⁴–10⁶ suggests numerical instability. Above 10⁸, the Hessian is effectively singular and the standard errors computed from its inverse are unreliable.
- [ ] **Analytical vs. numerical Hessian**: Numerical Hessians computed via finite differences are subject to step-size sensitivity and cancellation error. If analytical derivatives are available, use them. If numerical derivatives are necessary:
  - Use central differences, not forward differences.
  - Choose the step size carefully (typically h ≈ ε^(1/3) × max(|θ|, 1) for central differences, where ε is machine epsilon).
  - Compare the numerical Hessian to the outer-product-of-gradients (OPG) estimate as a diagnostic.
- [ ] **Hessian vs. OPG vs. sandwich**: The Hessian-based variance estimator, the OPG estimator, and the sandwich estimator should agree under correct specification. Large discrepancies between Hessian-based and sandwich standard errors indicate misspecification or numerical issues.
- [ ] **Parameter transformation for conditioning**: Poorly conditioned problems can sometimes be improved by reparameterization. Scaling parameters to similar magnitudes, using log-transformations for strictly positive parameters, or working with orthogonal parameterizations can dramatically improve optimization performance and Hessian conditioning.

### C. Numerical Derivatives

- [ ] **Step size selection**: Too large a step size introduces truncation error (the derivative is approximated at the wrong point). Too small a step size introduces cancellation error (the numerator is the difference of nearly equal numbers). Optimal step size for central differences is h ≈ ε^(1/3) ≈ 6 × 10⁻⁶ for double precision, scaled by the parameter magnitude.
- [ ] **Gradient verification**: Compare numerical gradients to analytical gradients (if available). Discrepancies exceeding a few units of the step size indicate either a coding error in the analytical gradient or numerical issues in the finite difference approximation.
- [ ] **Complex-step differentiation**: For functions that can be evaluated at complex arguments, the complex-step derivative (Im[f(θ + ih)] / h) avoids cancellation error entirely and is accurate to machine precision with a single function evaluation per parameter. Is this technique available and used?
- [ ] **Automatic differentiation**: Modern AD frameworks (JAX, PyTorch, Stan) compute exact derivatives to machine precision. If the model can be expressed in an AD-compatible framework, there is no reason to use finite differences. Has AD been considered?

### D. Simulation and Monte Carlo

- [ ] **Number of simulation draws**: For simulated estimators (MSM, simulated MLE, BLP), is the number of draws S sufficient? The rule S/N → ∞ is needed for consistency (simulation error negligible relative to sampling error). In practice, S should be at least 5–10 times N. Doubling S and checking whether estimates change is a necessary diagnostic.
- [ ] **Simulation noise in the objective function**: Simulation noise introduces non-smoothness in the criterion function, which can cause gradient-based optimizers to fail or find spurious optima. Use the same draw sequence across parameter evaluations (importance: this transforms a noisy optimization into a smooth one), or use antithetic variates / common random numbers.
- [ ] **Random number seed sensitivity**: Run the estimation with multiple different seeds. If estimates vary across seeds, the number of draws is insufficient. Report the cross-seed standard deviation as a diagnostic.
- [ ] **Importance sampling**: If the simulation integrates over a distribution, is the proposal distribution well-matched to the target? Poor importance sampling weights (a few extreme weights dominating) introduce high-variance estimates. Monitor the effective sample size (ESS) of the importance weights.
- [ ] **Quasi-Monte Carlo (Halton, Sobol sequences)**: For moderate-dimensional integration (up to ~20 dimensions), quasi-random sequences provide better coverage and faster convergence than pseudo-random draws. Are quasi-random methods used? Note: in very high dimensions, scrambled quasi-random sequences or standard Monte Carlo may be preferable.
- [ ] **MCMC convergence diagnostics**: For Bayesian estimation:
  - Trace plots: Do chains look stationary? Is there a burn-in period that should be discarded?
  - Gelman-Rubin R̂ statistic: Should be < 1.01 for each parameter.
  - Effective sample size (ESS): Should be > 400 per parameter for reliable posterior summaries.
  - Autocorrelation: High autocorrelation means many draws are needed for the same effective information.
  - Divergent transitions (HMC/NUTS): Any divergent transitions indicate the sampler is struggling with the posterior geometry. Reparameterize the model.

### E. Matrix Operations and Linear Algebra

- [ ] **Near-singular matrices**: Matrix inversion of near-singular matrices (variance-covariance matrices, moment matrices, design matrices) amplifies numerical error. Check condition numbers. If the condition number exceeds 1/ε ≈ 10¹⁶ (double precision), the matrix is effectively singular.
- [ ] **Cholesky vs. direct inversion**: Never compute (X'X)⁻¹ directly. Use Cholesky decomposition or QR decomposition to solve linear systems. Direct inversion is numerically unstable and computationally wasteful.
- [ ] **Eigenvalue computation for variance matrices**: Estimated variance-covariance matrices should be positive semi-definite by construction. If they are not (small negative eigenvalues due to numerical error), the matrix needs to be projected onto the PSD cone. Report whether projection was needed and its magnitude.
- [ ] **Multicollinearity detection**: If X'X is nearly singular (high condition number), the OLS estimates are numerically unstable. Variance inflation factors (VIFs) identify which covariates are problematic. Consider dropping redundant variables or using regularization.
- [ ] **Sparse matrix methods**: For large datasets with high-dimensional fixed effects, dense matrix operations are both slow and numerically problematic. Are sparse solvers (e.g., LSMR for iterative fixed effects absorption, sparse Cholesky) used? Packages like reghdfe (Stata), fixest (R), and PyHDFE (Python) handle this correctly.

### F. Floating-Point Arithmetic

- [ ] **Catastrophic cancellation**: Subtracting two nearly equal numbers loses precision. Common occurrences: computing variance as E[X²] − (E[X])² (use the one-pass algorithm of Welford instead), computing small differences of large numbers, evaluating CDFs in the tails.
- [ ] **Log-sum-exp stability**: When computing log(Σᵢ exp(xᵢ)) (as in multinomial logit), direct computation overflows for large xᵢ. The log-sum-exp trick (subtract max(x) before exponentiating) prevents overflow. Is this implemented?
- [ ] **Underflow in probability computations**: Multiplying many small probabilities (as in likelihood evaluation) underflows to zero. Work in log-space: sum log-probabilities instead of multiplying probabilities. Is the log-likelihood (not the likelihood) being maximized?
- [ ] **Numerical zeros in denominators**: Division by zero or near-zero values produces inf or NaN. Guard all divisions: check for zero denominators in inverse Mills ratios, propensity score weights, Hessian inversions, and ratio estimators.
- [ ] **Accumulation of rounding error**: In iterative algorithms (fixed-point iteration for BLP contraction, value function iteration), rounding errors accumulate across iterations. Use a tight convergence criterion and check that the final iterate satisfies the fixed-point condition to the required precision.
- [ ] **Machine epsilon awareness**: Double precision provides ~15–16 significant decimal digits. Any computation that requires more precision than this will fail silently. For ill-conditioned problems, consider extended precision arithmetic (quad precision) or reformulating the computation.

### G. Counterfactual Simulation Reliability

- [ ] **Contraction mapping convergence**: In BLP-style models, the mean utility contraction mapping δ(σ) must converge at each parameter evaluation. Is convergence verified (not just assumed after a fixed number of iterations)? A loose inner-loop tolerance biases the outer-loop estimates (Dubé-Fox-Su 2012).
- [ ] **Inner-loop / outer-loop tolerance alignment**: The inner-loop (contraction mapping, value function iteration) tolerance must be tighter than the outer-loop (optimization) tolerance. If the inner loop is solved imprecisely, the outer-loop objective function is computed with error, and the optimizer may converge to the wrong point.
- [ ] **Counterfactual equilibrium existence and computation**: After estimating parameters, the counterfactual simulation must solve for a new equilibrium under the policy change. Does the algorithm converge? Is the equilibrium unique? If multiple equilibria exist in the counterfactual, which one is selected and why?
- [ ] **Interpolation and extrapolation accuracy**: If the counterfactual evaluates the model at parameter or state values outside the estimation support, interpolation/extrapolation error can be large. Is the counterfactual within the convex hull of the data? Are spline or polynomial approximations sufficiently accurate?
- [ ] **Confidence intervals for counterfactual outcomes**: Parameter estimation uncertainty propagates into counterfactual predictions. Are standard errors for counterfactual outcomes computed (via delta method or bootstrap)? Point counterfactual predictions without uncertainty quantification are incomplete.
- [ ] **Numerical vs. analytical comparative statics**: If counterfactual effects are computed numerically (by perturbing parameters or policies and re-solving), is the perturbation size appropriate? Very small perturbations suffer from numerical noise; very large perturbations measure a different comparative static. Compare to analytical derivatives where available.
