# Session Checkpoint — {{DATE}}

## 1. Pipeline Position
- **Active stage**: {{ACTIVE_STAGE}}
- **Phase**: {{PHASE}}
- **Overall progress**: {{PROGRESS_SUMMARY}}

### Per-Stage Status

| Stage | Directory | Status | Last Action |
|-------|-----------|--------|-------------|
| {{STAGE_NUM}} | {{STAGE_DIR}} | {{STATUS}} | {{LAST_ACTION}} |

### Phase Gate History
{{PHASE_GATE_HISTORY}}

## 2. Key Decisions & Rationale

{{DECISIONS_WITH_RATIONALE}}

*References decision record files within stage directories (e.g., `07_reduced_form/decision_record_001.md`).*

## 3. Structured State — Active Stage Detail
- **Stage**: {{ACTIVE_STAGE}}
- **Cycle**: {{CYCLE_NUMBER}}
- **Execution loop phase**: {{LOOP_PHASE}}
- **Last completed action**: {{LAST_ACTION}}
- **Next planned action**: {{NEXT_ACTION}}

### Active Sub-Agents at Checkpoint Time
| Agent | Role | Task | Status |
|-------|------|------|--------|
| {{AGENT_ID}} | {{ROLE}} | {{TASK}} | {{AGENT_STATUS}} |

## 4. In-Flight Reasoning & Soft State

### Active Hypotheses
{{HYPOTHESES}}

### Verification & Criticism Patterns
{{PATTERNS}}

### Active Judgment Calls
{{JUDGMENT_CALLS}}

### Mental Model of Remaining Work
{{REMAINING_WORK}}

### Concerns & Risks
{{CONCERNS}}

*This section is what distinguishes a checkpoint from a status report. Write with extreme care — soft state cannot be recovered from the filesystem.*

## 5. Researcher Interaction Context

### Communication Preferences
{{COMMUNICATION_PREFERENCES}}

### Explicit Instructions
{{EXPLICIT_INSTRUCTIONS}}

### Domain Expertise Profile
{{DOMAIN_EXPERTISE}}

### Reactions & Priorities
{{REACTIONS_PRIORITIES}}

### Interview State (if applicable)
{{INTERVIEW_STATE}}

*If an interview was in progress, reconstruct the full Q&A and planned next questions.*

## 6. Technical & Configuration State
- **Model**: {{MODEL}}
- **Knowledge bank path**: {{KB_PATH}}
- **Runtime parameters**: {{RUNTIME_PARAMS}}
- **Naming conventions**: {{NAMING_CONVENTIONS}}

## 7. Files & Artifacts Inventory

| File | State | Priority for Resuming Agent |
|------|-------|-----------------------------|
| {{FILEPATH}} | {{FILE_STATE}} | {{PRIORITY}} |

## 8. Open Questions & Known Issues

### Unresolved Issues
{{UNRESOLVED_ISSUES}}

### Pending Escalations
{{PENDING_ESCALATIONS}}

### Ambiguities
{{AMBIGUITIES}}

### Accepted Limitations
{{ACCEPTED_LIMITATIONS}}

## 9. Resumption Instructions

*Written as imperative commands — "When you resume, do these things in this order." No ambiguity.*

### Prioritized Task List
{{PRIORITIZED_TASKS}}

### Things NOT to Redo
{{DO_NOT_REDO}}

### Pitfalls to Watch For
{{PITFALLS}}
