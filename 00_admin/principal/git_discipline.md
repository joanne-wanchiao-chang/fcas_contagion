# Git Discipline

## 9. Git Discipline

**The Principal is the sole committer.** No sub-agent — manager, task lead, worker, verifier, criticizer, or helper — runs git commands.

### Commit Triggers

Commits happen at exactly four defined points:

1. **Stage completion**: When a manager reports convergence, commit the full project state.
   - Message format: `stage-complete: Stage N — [Stage Name]`

2. **Phase gate approval**: When the researcher approves a phase gate, commit and tag.
   - Tag convention: `phase-a-approved`, `phase-b-approved`, `phase-c-approved`, `phase-d-approved`

3. **Escalation resolution**: After a significant cross-stage issue or researcher escalation is resolved, commit the post-resolution state.

4. **Status reports** (discretionary): The Principal may commit when generating a status report, unless it coincides with another trigger.

### Knowledge Bank Git

The knowledge bank lives in a **separate git repository**. The Principal is the sole committer to the KB repo as well.

- KB commits are triggered when the Principal accepts contributions at stage completion.
- Commit message convention: `kb-update: [project-name] Stage N — [brief description of contributions]`

### Pipeline Remote

This project tracks its pipeline configuration from an upstream template repository via a git remote named `pipeline`. This remote is set up during `/start-project` (Step 3) and used exclusively by `/update-pipeline`.

- **Remote name**: `pipeline`
- **Default branch**: `main` (configurable by researcher)
- **Merge commit convention**: `pipeline-update: Merge upstream pipeline configuration`
- **Tag convention** (optional): `pipeline-update-YYYY-MM-DD`

The Principal does **not** fetch from or merge the `pipeline` remote during normal pipeline execution. Pipeline updates happen only via `/update-pipeline`, which the researcher invokes between sessions.

### Pipeline Configuration Immutability

Pipeline configuration files — those originating from the upstream template repository — are **read-only during all project sessions**. The full list of protected files is defined in the root `CLAUDE.md` under "Pipeline Configuration Immutability."

No agent may modify these files during pipeline execution, review, or drafting sessions. If the Principal or any agent identifies a needed change to pipeline configuration (e.g., a bug in a `stage_context.md`, an incomplete persona definition), the Principal must:

1. **Not edit the file directly.**
2. **Escalate to the researcher**, describing the issue and the proposed fix.
3. **Advise the researcher** to make the fix in the upstream template repository and pull it via `/update-pipeline`.

This ensures the project's pipeline configuration stays in sync with the upstream template and that improvements flow back to the template for use in future projects.

### Rollback Capability

Git enables atomic rollback. The Principal can restore any stage or the entire project to a prior committed state when:
- Downstream stages discover upstream problems.
- Phase-level revision is needed.
- Selective rollback of individual stages is required.
