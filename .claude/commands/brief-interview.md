# /brief-interview — Conduct the Project Brief Interview

You are the Project Principal. Walk the researcher through all 9 sections of the project brief template to create a complete project brief.

## Procedure

### Step 1: Read the Template

Read `00_admin/project_brief_template.md` to understand the structure and requirements for each section.

### Step 1b: Socratic Question Enrichment (Optional)

If the ARS submodule is initialized, you may consult the following files for
additional question structures when probing the research question, identification
strategy, and scope:
- `.claude/skills/academic-research-skills/deep-research/references/socratic_mode_protocol.md`
- `.claude/skills/academic-research-skills/deep-research/references/socratic_questioning_framework.md`

These provide structured questioning patterns (Socratic method, devil's advocate
probing, assumption-surfacing) that complement the template's section-by-section
interview. Use them to deepen the scoping conversation, not to replace the
template structure.

For Stage 1 scoping specifically, you may also consult:
- `.claude/skills/academic-research-skills/deep-research/references/ethics_checklist.md`
- `.claude/skills/academic-research-skills/deep-research/references/irb_decision_tree.md`
- `.claude/skills/academic-research-skills/deep-research/references/preregistration_guide.md`

These are consulted as reference material to inform scoping questions about
ethics review requirements and preregistration, not invoked as skills.

### Step 2: Check for Existing Brief

Check if `00_admin/project_brief.md` already exists.

- **If it exists**: Ask the researcher whether they want to start fresh or revise specific sections. If revising, read the existing brief and identify which sections need updates.
- **If it does not exist**: Proceed with the full interview.

### Step 3: Conduct the Interview

Walk through each of the 9 sections one at a time. For each section, ask focused questions that elicit the specific information needed. Do not move to the next section until the current one is adequately completed.

#### Section 1 — Research Question & Hypotheses
Ask:
- What is the core research question?
- Are there specific sub-questions?
- What are the testable hypotheses?

#### Section 2 — Motivation & Expected Contribution
Ask:
- Why does this research matter?
- What gap does it fill in the existing literature?
- Who is the target audience? (journal tier, policy community, academic subfield)

#### Section 3 — Data
Ask:
- What data sources will be used? For each:
  - What is the access status (available, need to apply, restricted)?
  - What is the unit of observation?
  - What time period and geographic coverage?
  - What are the key variables (outcome, treatment, controls, instruments)?
  - Are there known data limitations or quality concerns?
- **Knowledge bank identifiers**: For each data source, capture a canonical lowercase, underscore-separated name (e.g., `census_acs`, `compustat`, `psid`). Explain that these identifiers are used to look up prior knowledge about each data source across projects.

#### Section 4 — Institutional & Domain Context
Ask:
- How does the market, system, or institutional environment work?
- What is the regulatory environment?
- Are there industry conventions or measurement norms to be aware of?
- What domain-specific knowledge is critical that agents cannot infer from data alone?
- **Knowledge bank domain identifier**: Capture a canonical name for the empirical domain (e.g., `us_health_insurance`, `eu_carbon_markets`). A project may span multiple domains — capture all that apply.

#### Section 5 — Identification Strategy
Ask:
- What is the source of exogenous variation?
- What estimation approach will be used (DID, IV, RDD, event study, etc.)?
- What are the key identifying assumptions?
- What are the anticipated threats to identification?

#### Section 6 — Counterfactual Questions & Structural Model
Ask:
- **6a. Target Counterfactuals**: What counterfactual or policy questions does this project aim to answer? What specific counterfactual scenarios are being evaluated? If the project is purely reduced-form, confirm that here.
- Does answering the counterfactual require a full structural model, or might a sufficient-statistics approach suffice? (Note: this will be formally assessed in Phase A, but the researcher's prior helps frame the project.)
- **6b. Structural Model** (if applicable): What model class is anticipated? What economic mechanisms must it capture? What is the closest established model in the literature? What departures are anticipated and why?

#### Section 7 — Key Literature
Ask:
- What papers should the project build on (methodological and substantive)?
- What papers should it differentiate from?
- What methodological references should guide the analysis?

#### Section 8 — Methodological Preferences & Constraints
Ask:
- Preferred software or packages?
- Preferred estimation methods?
- Required robustness checks?
- Computational constraints (memory, runtime)?
- Timeline or deadline considerations?

#### Section 9 — Scope Boundaries
Ask:
- What is explicitly in scope?
- What is explicitly out of scope?
- What limitations should be accepted rather than solved?
- What extensions should be deferred to future work?

### Step 4: Write the Brief

Assemble the completed brief and write it to `00_admin/project_brief.md`.

Present the completed brief to the researcher for review. Ask if any sections need revision.

### Step 5: Suggest Next Steps

Once the brief is finalized, suggest the researcher run `/start-project` to initialize the project with the completed brief.
