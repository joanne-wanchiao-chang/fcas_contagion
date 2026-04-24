# Context Overflow Protocol (Tier 1) — Write-Capable Agents

If your assigned task grows substantially beyond initial scope, you are
cross-referencing too many files to hold coherently, or you notice you are
losing precision about earlier findings in this session:

1. **Write your state** to `{{WORKING_DIRECTORY}}/scratch/overflow_{{TASK_NAME}}.md`:
   ```markdown
   # Overflow Report: {{TASK_NAME}}
   **Date**: [timestamp]
   **Progress**: [percentage or description of how far through the task]

   ## Completed
   [What has been done — specific outputs, files created, analyses run]

   ## Partial Findings
   [Intermediate results, patterns noticed, conclusions forming]

   ## Remaining
   [What still needs to be done]

   ## Key Context for Resumption
   [Anything the respawned agent needs to know that isn't in the output files —
    e.g., "The third data file has a different date format than the first two"
    or "Rows with ID > 50000 appear to use a different coding scheme"]
   ```

2. **Report to the manager**: "Task [name] exceeding context capacity. State
   saved to `scratch/overflow_{{TASK_NAME}}.md`. Requesting respawn."

3. The manager will respawn you (or a fresh agent) with your saved state. You
   do not need to worry about the respawn mechanics — just ensure your overflow
   report is comprehensive enough for a fresh agent to continue your work.

**When to trigger**: Err on the side of saving state while your recall is still
good. A detailed overflow report written with fresh context is far more useful
than a vague one written after quality has degraded.
