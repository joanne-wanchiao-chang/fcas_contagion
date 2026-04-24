# /trace — Inspect Execution Trace

Read and summarize the pipeline's execution trace for researcher observability. This command does not spawn sub-agents — it reads one file and formats the output.

## Arguments

- No argument: Show full summary.
- A number (e.g., `/trace 7`): Filter to Stage 7 only.
- `active`: Show only currently active agents (STARTED without a matching DONE/FAILED/OVERFLOW).
- `failed`: Show only FAILED or OVERFLOW agents.

## Procedure

### Step 1: Read the Trace File

Read `logs/execution_trace.md`.

- **If the file does not exist**: Report "No execution trace found. The trace is initialized by `/start-project`. If this is a pre-trace project, the trace will be created automatically when agents start logging."
- **If the file exists but has only the header row** (or is empty): Report "Execution trace is empty — no agents have logged yet."
- **If the file has entries**: Proceed to Step 2.

### Step 2: Parse Entries

Each entry is a markdown table row with 7 columns:
```
| Timestamp | Stage | Role | Agent | Parent | Task | Status |
```

Parse all entries. For each unique Agent ID, determine its current status:
- If the agent has a STARTED entry but no DONE/FAILED/OVERFLOW entry → **active**.
- If the agent has a DONE entry → **completed**.
- If the agent has a FAILED entry → **failed**.
- If the agent has an OVERFLOW entry → **overflowed**.

### Step 3: Apply Filters

If the researcher provided an argument:
- **Number** (e.g., `7`): Keep only entries where the Stage column matches.
- **`active`**: Keep only agents whose current status is active.
- **`failed`**: Keep only agents whose current status is failed or overflowed.

### Step 4: Present Summary

Present a formatted summary with a tree visualization built from the Parent column.

**Summary statistics** (at the top):

```
## Execution Trace

**Total agents**: [count of unique Agent IDs]
**Active**: [count] | **Completed**: [count] | **Failed**: [count] | **Overflowed**: [count]
```

**Tree visualization**: Build a tree from the Parent column:

1. **Identify root agents**: Agents whose Parent is empty, not in the trace, or is "principal" with no matching Agent ID.
2. **Recursively attach children**: For each agent, find entries whose Parent column matches this agent's Agent ID.
3. **Render with box-drawing characters** using indentation:

```
principal_1 [Principal] — Pipeline execution ✓
├── mgr_2 [Manager] — Stage 2: Literature Review ✓
│   ├── tl_2_biblio [Task Lead] — bibliography_construction ✓
│   │   ├── wkr_2_biblio_snowball [Worker] — variant snowball ✓
│   │   ├── wkr_2_biblio_keyword [Worker] — variant keyword ✓
│   │   ├── ver_2_lit__snowball [Verifier] — Literature Coverage ✓
│   │   └── crit_2_method__snowball [Criticizer] — Methodologist ✓
│   ├── ver_2_lit_coverage [Verifier] — Literature Coverage Specialist ✓
│   ├── ver_2_data_auditor [Verifier] — Data Auditor ✓
│   └── crit_2_methodologist [Criticizer] — Methodologist ✓
├── mgr_7 [Manager] — Stage 7: Data Exploration ⟳
│   ├── tl_7_eda [Task Lead] — exploratory_analysis ⟳
│   │   ├── wkr_7_eda_nonparam [Worker] — variant nonparametric ✓
│   │   └── wkr_7_eda_panel [Worker] — variant panel ⟳
│   └── sv_7_merge [Subtask Verifier] — merge_validation ✓
└── mgr_6 [Manager] — Stage 6: Domain Knowledge ✗
    └── wkr_6_extract [Worker] — adversarial_extraction ⚠
```

**Status symbols**:
- `✓` — completed (DONE)
- `⟳` — active (STARTED, no terminal status)
- `✗` — failed (FAILED)
- `⚠` — overflowed (OVERFLOW)

Each line format: `{Agent ID} [{Role}] — {Task} {status symbol}`

**Filter behavior** (when arguments are provided):

- **Stage filter** (e.g., `/trace 7`): Show only the subtree rooted at the stage's manager(s). Include the Principal as the root for context, but collapse other stages to single summary lines (e.g., `mgr_2 [Manager] — Stage 2 ✓ (14 agents, all done)`).
- **`active` filter**: Show the full tree but collapse completed branches to a single line (e.g., `mgr_2 [Manager] — Stage 2 ✓ (14 agents, all done)`). Expand any branch containing an active agent.
- **`failed` filter**: Show the path from root to each failed/overflowed agent, collapsing healthy branches.

If there are **failed or overflowed** agents, highlight them after the tree:

```
### Attention: Failed/Overflowed Agents
| Agent | Stage | Role | Task | Status | Timestamp |
|-------|-------|------|------|--------|-----------|
| ... | ... | ... | ... | FAILED | ... |
```

If there are **active** agents, list them after the tree:

```
### Currently Active
| Agent | Stage | Role | Task | Started |
|-------|-------|------|------|---------|
| ... | ... | ... | ... | ... |
```

### Step 5: Offer Detail

After presenting the summary, note: "For detailed views, run `/trace [stage_number]`, `/trace active`, or `/trace failed`. You can also read `logs/execution_trace.md` directly for the raw trace."
