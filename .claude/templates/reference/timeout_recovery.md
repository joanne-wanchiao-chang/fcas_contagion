# Sub-Agent Timeout Recovery Protocol

When a sub-agent spawn returns a timeout error, the error message
automatically includes: the dead agent's `spawnId`, a summary of its
orphaned children (count, status, descriptions), and the
`collect_orphans` call needed to recover them. You do not need to
discover orphans yourself — the information is pushed to you.

To recover their work:

1. **Read the timeout error**. It contains the `[spawnId:...]` line and
   the `[orphans:...]` summary showing each child's status.

2. **Respawn or collect**:

   - **Respawn first (preferred for long-lived sub-agents)**: Respawn the
     dead agent immediately using the standard respawn procedure. Include
     the dead agent's `spawnId` in the respawn prompt under a
     `## Orphan Recovery` section. The respawned agent calls
     `collect_orphans` itself to adopt the still-running children and
     continue managing them. This avoids blocking you while orphans finish.

   - **Collect directly**: If you need to assess the situation before
     deciding, or if respawning is not appropriate, call
     `mcp__spawn__collect_orphans` yourself:
     ```
     mcp__spawn__collect_orphans tool call:
       deadParentSpawnId: [spawnId from the timeout error]
       waitForRunning: true
       timeout: 86400000
     ```
     This finds the dead agent's children, waits for running ones to
     finish, claims them (re-parents to you), and returns their results.

3. **Assess the results**: Completed orphans' result text is returned. Their
   actual work (code, outputs, reviews) is on disk. Failed or timed-out
   orphans are listed with their error information.

4. **Proceed based on context**:
   - If you have enough completed work to continue (e.g., most workers
     finished): integrate the results and proceed.
   - If the dead agent's work was incomplete but you collected directly:
     respawn it with the collected orphan results as prior state under a
     `## Orphan Sub-Agent Results` section in the respawn prompt.
   - The filesystem and logs are the ground truth — orphan results help
     identify what completed after the parent died.

5. **If `manager_checkpoint.md` exists** in the stage directory (the previous
   manager wrote it before timing out), include it in the respawn prompt as
   well — same as standard Tier 2 respawn.

6. **To peek without claiming**: Use `mcp__spawn__list_children` with the dead
   agent's spawnId to see the status of its children before deciding whether
   to respawn. `list_children` is read-only — it does not re-parent.

Note: `collect_orphans` claims children by re-parenting them to the caller.
This enables cascading recovery: if the respawned manager also times out,
your next `collect_orphans` call finds everything — the re-parented workers
plus the new manager's own spawns — under one ID. Nested orphans (a collected
worker that also timed out) can be recovered with an additional
`collect_orphans` call using that worker's spawnId.
