# Project Brief Template

> **Usage**: Feed this template to Claude Chat and have it interview you to complete each section. Place the finished brief at `00_admin/project_brief.md` before starting the project. The Project Principal reads this document at startup and distills stage-relevant subsets when spawning each Stage Manager.

---

## 1. Research Question & Hypotheses

*Core research question, sub-questions, and specific testable hypotheses.*

---

## 2. Motivation & Expected Contribution

*Why this research matters, what gap it fills in the literature, and the target audience (e.g., journal tier, policy community, academic subfield).*

---

## 3. Data

*Data sources (with access status), unit of observation, time period and geographic coverage, key variables (outcome, treatment, controls, instruments), and known data limitations or quality concerns.*

*For each data source, include a **knowledge bank identifier** — a lowercase, underscore-separated canonical name (e.g., `census_acs`, `compustat`, `psid`). The Principal uses these identifiers to look up prior knowledge about each data source in the knowledge bank at project startup. If this is the first project using a particular data source, note that; the knowledge bank directory will be created when the first contribution is made.*

---

## 4. Institutional & Domain Context

*How the market, system, or institutional environment works. Regulatory environment, industry conventions, measurement norms, and any domain-specific knowledge that agents cannot infer from the data alone. This section is critical for ensuring the pipeline reasons correctly about the specific setting rather than applying generic econometric logic.*

*Include a **knowledge bank domain identifier** — a lowercase, underscore-separated canonical name for the empirical domain (e.g., `us_health_insurance`, `eu_carbon_markets`, `us_k12_education`). The Principal uses this identifier to look up prior institutional and empirical knowledge in the knowledge bank at project startup. A project may span multiple domains; list all that apply. If this is the first project in a particular domain, note that.*

*Note: This section provides the initial domain context for project setup. During Stage 6 (Domain Knowledge Elicitation), the pipeline will conduct a more thorough extraction of domain knowledge through adversarial questioning and a structured interview. The depth of Stage 6 depends on how much is already captured here and in the knowledge bank.*

---

## 5. Identification Strategy

*Source of exogenous variation, estimation approach (e.g., DID, IV, RDD, event study), key identifying assumptions, and anticipated threats to identification.*

---

## 6. Counterfactual Questions & Structural Model (if applicable)

### 6a. Target Counterfactuals

*What counterfactual or policy questions does this project aim to answer? Describe the specific counterfactual scenarios — what policy or structural change is being evaluated, what outcomes are of interest, and what margins of adjustment matter. If the project is purely reduced-form (estimating a causal effect without counterfactual simulation), state that here and leave Section 6b blank.*

*Consider: Does answering the counterfactual require a full structural model, or might a sufficient-statistics approach (estimable elasticities, marginal responses) suffice? This will be assessed formally in Phase A, but the researcher's prior judgment here helps frame the project.*

### 6b. Structural Model (if applicable)

*If a structural model is anticipated: model class (e.g., BLP demand, dynamic discrete choice, entry model), key economic mechanisms to capture, functional form preferences or constraints, estimation method (e.g., GMM, MLE, simulated methods), and target moments. Identify the closest established model in the literature as a starting point. Note any anticipated departures from that baseline and why they may be necessary for the target counterfactuals. Leave blank if the project does not include a structural component or if the decision will be made during Phase A.*

---

## 7. Key Literature

*Papers to build on (methodological and substantive), papers to differentiate from, and methodological references that should guide the analysis.*

---

## 8. Methodological Preferences & Constraints

*Preferred software/packages, estimation methods, robustness checks to include, computational constraints (memory, runtime), and timeline or deadline considerations.*

---

## 9. Scope Boundaries

*What is explicitly in scope and out of scope for this project. Known limitations to accept rather than solve. Extensions to defer to future work.*
