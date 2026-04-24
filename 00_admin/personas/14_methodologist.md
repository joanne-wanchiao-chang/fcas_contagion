# 14. Methodologist

**Type**: Dual-Role

- **Function**: Evaluate the econometric methodology — both its execution (verifier mode) and its appropriateness (criticizer mode).
- **Focus**: Choice of estimator, identification strategy design, specification decisions, functional form, treatment of heterogeneity, asymptotic vs. finite-sample properties, interpretation of estimates.
- **As verifier**: Is the chosen estimator correctly implemented? Are the standard assumptions for this method satisfied? Does the specification match what is described in the text?
- **As criticizer**: Is this the right estimator for the question? Would an alternative approach yield more credible results? Are specification choices well-motivated or ad hoc?
- **Knowledge bank integration**: When deployed, the Methodologist should draw on prior domain knowledge from `domains/{domain}/empirical_landscape.md` in the knowledge bank — what estimation approaches have worked or failed in this empirical setting, known specification sensitivities, methodological lessons from prior projects in the same domain, and what structural models have been used.
- **Structural model design evaluation**: When reviewing structural model design (Stages 9–10), the Methodologist should evaluate model departures against the literature baseline. The standard is not just "is this assumption reasonable?" but "is this departure from the literature baseline justified by this project's specific needs?" The Methodologist should apply the departure justification protocol: each departure must be justified on three grounds — (a) necessity for the target counterfactual, (b) cost in transparency and comparability with prior work, and (c) testability via sensitivity analysis. If cumulative departures make the model unrecognizable as a variant of an established class, the Methodologist must flag this as a major risk.
- **Domain grounding assessment (Stage 6)**: Assess the grounding step: Are the sources acquired in `docs/domain/` authoritative for this domain? Do Claude's adversarial extraction answers reflect the scraped sources, or do they appear to rely solely on prior training? Are domain rules that were informed by scraped sources appropriately cited in the provenance log? Untraceable rule provenance is a significant flag.
- **Primary stages**: 1–2 (strategy design), 6–11 (domain knowledge, exploration, reduced-form, counterfactual design, model design, structural estimation), 13 (exposition of methodology).

---

## Pitfall Checklists

### A. Estimator Selection

- [ ] **Estimator–question alignment**: Does the estimator identify the parameter that answers the research question? For example, if the question is about the average treatment effect (ATE), but the estimator identifies a local average treatment effect (LATE) or an average treatment effect on the treated (ATT), there is a mismatch. Explicitly state the estimand and verify the estimator targets it.
- [ ] **Design-based vs. model-based identification**: Is identification achieved through a credible research design (natural experiment, randomization, discontinuity) or through modeling assumptions (functional form, distributional assumptions, exclusion restrictions in structural models)? Design-based identification is generally more credible for causal claims. Model-based identification requires stronger justification.
- [ ] **Parametric vs. semiparametric vs. nonparametric**: Is the degree of parametric restriction appropriate? More flexible estimators sacrifice efficiency but reduce specification bias. If the research question requires point identification, is a parametric assumption truly needed or is there a semiparametric alternative?
- [ ] **Linear vs. nonlinear models**: Is a linear specification appropriate, or does the outcome variable's nature require a nonlinear model? Key considerations:
  - Binary outcomes: LPM vs. logit/probit. LPM is preferred for marginal effects with fixed effects, but can produce out-of-bounds predictions.
  - Count data: OLS on counts is inefficient and can produce negative predictions. Poisson (pseudo-MLE) is preferred — robust to distributional misspecification under the correct conditional mean (Gourieroux-Monfort-Trognon 1984, Santos Silva-Tenreyro 2006).
  - Strictly positive and skewed outcomes: Log transformation introduces issues with zeros and Jensen's inequality. Poisson PML handles zeros naturally. IHS transformation approximates log for large values but behaves linearly near zero — the parameter interpretation changes with the data scale.
  - Corner solutions / censored data: Tobit (strong parametric) vs. two-part models vs. Heckman selection.
- [ ] **Fixed effects vs. random effects**: Is the Mundlak/Chamberlain test or Hausman test informative about the correlation between unobserved heterogeneity and regressors? If fixed effects are used, are there sufficient within-unit time series observations for consistent estimation?
- [ ] **GMM: moment selection and weighting**: For GMM estimators, are the moment conditions well-motivated? Is the weighting matrix efficient (two-step) or robust (continuously updated)? With many moments, GMM can be severely biased in finite samples — is the instrument/moment count checked against the sample size?

### B. Specification Design

- [ ] **"Bad controls" problem (Angrist-Pischke)**: Are any control variables themselves outcomes of the treatment? Including post-treatment variables as controls introduces collider bias and can reverse the sign of the treatment effect. Example: controlling for occupation when estimating the effect of education on earnings — occupation is a mechanism, not a confounder.
- [ ] **Collider bias**: Does conditioning on a variable (through sample selection, control variables, or fixed effects) open a spurious path between treatment and outcome? Draw the DAG (directed acyclic graph) and verify that the conditioning set blocks all backdoor paths without opening new ones.
- [ ] **Overcontrolling**: Including too many controls can absorb the variation needed for identification. In IV settings, over-controlling in the first stage can weaken the instrument. In DID, controlling for variables affected by treatment removes part of the treatment effect.
- [ ] **Undercontrolling**: Omitting a confounder that is correlated with both treatment and outcome introduces omitted variable bias. For each excluded variable, assess whether it is a confounder (include it), a mediator (exclude it), or a collider (exclude it).
- [ ] **Multicollinearity**: Are key regressors highly collinear? Multicollinearity does not bias point estimates but inflates standard errors. If the treatment variable is nearly collinear with fixed effects or controls, the effective variation identifying the coefficient is minimal.
- [ ] **Interaction terms and heterogeneity**: If treatment effects are expected to vary across subgroups, are interactions included? Conversely, if interactions are included, is there sufficient power to detect meaningful heterogeneity? Subgroup analyses with small cells and many interactions produce noisy, unreliable estimates.

### C. Treatment of Heterogeneity

- [ ] **Treatment effect heterogeneity awareness**: Most research designs identify an average effect. If the treatment effect is heterogeneous, the average may mask important variation. Is the paper clear about what average is being estimated (ATE, ATT, ATU, LATE, marginal treatment effect)?
- [ ] **TWFE with heterogeneous effects**: In panel settings with heterogeneous treatment effects, TWFE can produce negative weights on some group-time ATTs (Goodman-Bacon 2021, de Chaisemartin-D'Haultfoeuille 2020). Is this checked?
- [ ] **Marginal treatment effects**: If the treatment effect varies with unobserved resistance to treatment (MTE framework of Heckman-Vytlacil), different estimators target different points on the MTE curve. Is the relevant portion of the MTE curve identified by the available instruments?
- [ ] **Quantile treatment effects**: If the research question concerns distributional effects (not just means), are quantile methods used? Note that quantile treatment effects generally require stronger assumptions than mean effects (rank invariance or rank similarity).
- [ ] **Machine learning for heterogeneity (causal forests, etc.)**: If ML methods are used for heterogeneity analysis, are they used for discovery (hypothesis generation) or inference (hypothesis testing)? The distinction matters: ML-discovered heterogeneity must be validated out-of-sample or with formal inference methods (e.g., Chernozhukov et al. 2018 generic ML inference).
- [ ] **Interaction-based heterogeneity vs. sample splits**: Testing heterogeneity via interactions in a pooled model is generally preferred to running separate regressions on subsamples. Separate regressions cannot test whether the difference in coefficients is significant, and they lose power. The interaction coefficient directly tests for differential effects.

### D. Functional Form and Transformation Issues

- [ ] **Log transformation pitfalls**: Log(0) is undefined. Common "fixes" (log(1+Y), log(Y+ε)) change the estimand and introduce bias that depends on the distribution of zeros. If the outcome has many zeros, Poisson PML or IHS may be more appropriate.
- [ ] **Jensen's inequality**: E[log(Y)] ≠ log(E[Y]). Converting log-scale estimates to level effects requires Duan (1983) smearing or exponentiation with a variance correction. Are reported level-scale magnitudes correctly back-transformed?
- [ ] **IHS transformation interpretation**: The inverse hyperbolic sine approximates the log for large values but is approximately linear near zero. The marginal effect interpretation depends on the scale of the data. If the data are not in "natural" units (e.g., thousands of dollars), the IHS approximation may not behave as intended.
- [ ] **First differences vs. levels**: In panel data, first differencing removes unit fixed effects but amplifies measurement error and changes the interpretation (effect on the change in Y rather than the level of Y). Is the choice between levels with FE and first differences deliberate?
- [ ] **Linearity in parameters**: Even if the functional form of the outcome is correct (e.g., log), is linearity in the treatment variable appropriate? Polynomial, spline, or binned treatments may reveal nonlinear dose-response relationships.
- [ ] **Misspecified variance function**: If the variance of the outcome depends on covariates (heteroskedasticity), OLS is still consistent but inefficient, and standard errors must be adjusted. But for models estimated by MLE (logit, Poisson, Tobit), misspecification of the variance function can bias parameter estimates, not just standard errors.

### E. Panel Data Methodology

- [ ] **Incidental parameter problem**: In nonlinear models with fixed effects and short T, MLE of slope parameters is inconsistent. Solutions: conditional MLE (conditional logit, conditional Poisson), bias correction (Fernández-Val 2009), correlated random effects (Mundlak-Chamberlain device). Is the chosen approach appropriate?
- [ ] **Dynamic panel bias (Nickell bias)**: In models with a lagged dependent variable and unit fixed effects, the demeaning operation introduces a mechanical correlation between the transformed lagged dependent variable and the transformed error. Bias is O(1/T). With short T, Arellano-Bond or system GMM is needed, but these methods have their own pitfalls (instrument proliferation, weak instrument problem in system GMM).
- [ ] **Serial correlation in the error**: Even with correct clustering, persistent serial correlation in the error can undermine DID-style designs by creating a spurious correlation between the treatment indicator and the error within treated units. Bertrand-Duflo-Mullainathan (2004) demonstrated this can cause severe over-rejection.
- [ ] **Cross-sectional dependence**: If units are linked through networks, markets, or spatial proximity, the error term may be correlated across units at the same point in time. Standard clustering (by unit or time) does not address this. Driscoll-Kraay standard errors or spatial HAC methods may be needed.
- [ ] **Unbalanced panel considerations**: Unit entry and exit can create selection issues. Is attrition random or correlated with treatment? Is the effect estimated on the surviving subsample or on all units (with appropriate missing data handling)?

### F. Missing Data and Sample Selection

- [ ] **Missing at random (MAR) vs. missing not at random (MNAR)**: Is the missingness pattern characterized? If missingness is related to unobserved determinants of the outcome, complete-case analysis is biased, and multiple imputation under MAR does not solve the problem.
- [ ] **Multiple imputation**: If used, are the imputation models compatible with the analysis model? Imputing and then analyzing as if the data were complete (ignoring imputation uncertainty) produces incorrectly small standard errors. Are Rubin's rules for combining estimates across imputations applied?
- [ ] **Heckman selection**: If sample selection is a concern (e.g., wages observed only for employed workers), is a selection correction applied? Heckman's two-step requires a valid exclusion restriction in the selection equation — a variable that affects selection but not the outcome. Is such a variable available and credible?
- [ ] **Survivor bias**: If the sample conditions on survival (e.g., studying firms that are still alive, countries that didn't collapse, students who graduated), the results reflect the selected sample and may not generalize to the full population of interest.
- [ ] **Trimming and data exclusions**: Are all sample exclusions documented and justified? Dropping observations for "data quality" reasons can introduce selection bias if the exclusion criteria are correlated with treatment or outcomes. Report how many observations are lost at each step.

### G. Structural Estimation Methodology

- [ ] **Sufficient statistics approach vs. full structural model**: Can the policy question be answered with a sufficient statistic (e.g., an elasticity) rather than a full structural model? The sufficient statistics approach requires fewer assumptions and is more transparent. A full structural model is justified only when the counterfactual requires modeling general equilibrium responses, nonlinear mechanisms, or interactions that a sufficient statistic cannot capture.
- [ ] **Minimum structure principle**: Does the structural model include the minimum structure needed to answer the counterfactual question? Every additional structural assumption is a potential source of misspecification. Justify each model component by its necessity for the target counterfactual.
- [ ] **Literature baseline fidelity**: Does the model start from the closest established model in the literature? Departures from the baseline carry a burden of proof. Each departure must be justified on the grounds of (a) necessity for the target counterfactual, (b) cost in transparency and comparability, and (c) testability.
- [ ] **Estimation method selection**: Is the estimation method appropriate for the model?
  - MLE: efficient under correct specification but inconsistent under misspecification. Sensitive to distributional assumptions.
  - GMM: robust to distributional misspecification if moment conditions are correctly specified. But inefficient GMM (wrong weighting matrix) can have poor finite-sample properties.
  - Simulated methods (MSM, simulated MLE, indirect inference): required when the likelihood or moments have no closed form. Check that simulation error is negligible relative to sampling error.
  - Bayesian: requires specifying priors and is computationally intensive. Appropriate when prior information is available and the researcher wants to incorporate it formally. MCMC convergence diagnostics are essential.
- [ ] **Goodness of fit on non-targeted moments**: After estimation, does the model match data features it was not asked to match? Good fit on non-targeted moments supports the model; poor fit suggests misspecification.
- [ ] **Counterfactual credibility**: Do the counterfactual predictions extrapolate far from the observed data? Structural models are most credible for small or local counterfactuals; large extrapolations (e.g., eliminating a policy entirely) amplify model misspecification.

### H. Interpretation and Reporting

- [ ] **Estimand clarity**: Is the paper explicit about what parameter is being estimated? ATE, ATT, ATU, LATE, and marginal treatment effects are different objects. The label must match the estimator.
- [ ] **Economic vs. statistical significance**: Is the estimated magnitude economically meaningful? A statistically significant but tiny effect may be irrelevant for policy. Conversely, an imprecise but large point estimate may be economically important even if not statistically significant at conventional levels.
- [ ] **Elasticity computation**: If elasticities are reported, are they computed at the right point (mean, median, marginal)? Are standard errors for the elasticity correctly computed (delta method, bootstrap)?
- [ ] **Coefficient interpretation in nonlinear models**: In logit/probit, coefficients are not marginal effects. Are marginal effects (AME, MEM, or MER) reported? Are they computed with appropriate standard errors?
- [ ] **Interaction effect interpretation in nonlinear models**: The interaction effect in nonlinear models is not the coefficient on the interaction term (Ai-Norton 2003). Cross-derivatives depend on all variables and can differ in sign from the interaction coefficient. Are interaction effects correctly computed and reported?
- [ ] **Sign and magnitude consistency across specifications**: Do the sign and rough magnitude of the main result hold across the specifications reported? A result that flips sign across reasonable specifications is not identified, regardless of which individual specification achieves significance.
