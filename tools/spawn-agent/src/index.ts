import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { spawn } from "child_process";
import { createWriteStream, existsSync, readFileSync } from "fs";
import { writeFile, unlink, readFile, mkdir } from "fs/promises";
import { tmpdir } from "os";
import { join } from "path";
import { randomUUID } from "crypto";
import { z } from "zod";
// @ts-ignore — no type declarations for proper-lockfile
import lockfile from "proper-lockfile";

// ── Types ───────────────────────────────────────────────────────────────────

interface SpawnRecord {
  spawnId: string;
  parentSpawnId: string;
  description?: string;
  pid: number;
  status: "running" | "completed" | "completed_unmonitored" | "timed_out" | "failed";
  result?: string;
  outputFile: string;
  startedAt: number;
  completedAt?: number;
}

interface Registry {
  spawns: Record<string, SpawnRecord>;
}

// ── Self-Identification ─────────────────────────────────────────────────────

const MY_SPAWN_ID = process.env.MCP_SPAWN_ID ?? "root";

// ── Shared Registry ─────────────────────────────────────────────────────────

const REGISTRY_DIR = join(process.cwd(), "logs");
const REGISTRY_PATH = join(REGISTRY_DIR, "spawn_registry.json");

async function withRegistry<T>(fn: (registry: Registry) => T): Promise<T> {
  await mkdir(REGISTRY_DIR, { recursive: true });
  if (!existsSync(REGISTRY_PATH)) {
    await writeFile(REGISTRY_PATH, JSON.stringify({ spawns: {} }));
  }
  const release = await lockfile.lock(REGISTRY_PATH, {
    retries: { retries: 10, minTimeout: 100, maxTimeout: 1000 },
  });
  try {
    const data: Registry = JSON.parse(
      await readFile(REGISTRY_PATH, "utf-8")
    );
    const result = fn(data);
    await writeFile(REGISTRY_PATH, JSON.stringify(data, null, 2));
    return result;
  } finally {
    await release();
  }
}

// ── Server ──────────────────────────────────────────────────────────────────

const server = new McpServer({
  name: "spawn",
  version: "1.0.0",
});

// ── Tool: subagent ──────────────────────────────────────────────────────────

server.tool(
  "subagent",
  "Spawn a Claude sub-agent as an isolated process with full tool access and optional tool restrictions.",
  {
    prompt: z.string().describe(
      "The full prompt to send to the sub-agent"
    ),
    disallowedTools: z.array(z.string()).optional().describe(
      "Deny the sub-agent access to these specific tools (e.g. ['Edit', 'Write', 'Bash', 'NotebookEdit'] for read-only agents)"
    ),
    model: z.string().optional().describe(
      "Model override (default: inherits from session)"
    ),
    description: z.string().optional().describe(
      "Human-readable label for logging"
    ),
    timeout: z.number().optional().describe(
      "Timeout in milliseconds (default: 3600000 = 1 hour)"
    ),
  },
  async ({ prompt, disallowedTools, model, description, timeout }) => {
    const spawnId = randomUUID();
    const timeoutMs = timeout ?? 3_600_000;
    const outputDir = join(process.cwd(), "logs", "spawn_outputs");
    await mkdir(outputDir, { recursive: true });
    const outputFile = join(outputDir, `${spawnId}.jsonl`);

    // Write prompt to a temp file to avoid ARG_MAX limits on long prompts
    const tmpFile = join(tmpdir(), `spawn-agent-${randomUUID()}.md`);
    await writeFile(tmpFile, prompt, "utf-8");

    // Build claude CLI arguments
    const claudeArgs: string[] = [
      "--output-format", "stream-json", "--verbose"
    ];
    if (model) claudeArgs.push("--model", model);
    if (disallowedTools?.length) {
      claudeArgs.push("--disallowedTools", disallowedTools.join(","));
    }

    const shellCmd = `cat "${tmpFile}" | claude -p ${
      claudeArgs.map(a => `'${a}'`).join(" ")
    }`;

    // Register the spawn
    await withRegistry((reg) => {
      reg.spawns[spawnId] = {
        spawnId,
        parentSpawnId: MY_SPAWN_ID,
        description,
        pid: 0,
        status: "running",
        outputFile,
        startedAt: Date.now(),
      };
    });

    return new Promise((resolve) => {
      const proc = spawn("bash", ["-c", shellCmd], {
        stdio: ["pipe", "pipe", "pipe"],
        env: { ...process.env, MCP_SPAWN_ID: spawnId },
      });

      // Update PID in registry
      withRegistry((reg) => {
        if (reg.spawns[spawnId]) reg.spawns[spawnId].pid = proc.pid ?? 0;
      });

      proc.stdin?.end();

      let lastResult = "";
      const outputStream = createWriteStream(outputFile);

      proc.stdout?.on("data", (data: Buffer) => {
        const text = data.toString();
        outputStream.write(text);
        for (const line of text.split("\n").filter(Boolean)) {
          try {
            const obj = JSON.parse(line);
            if (obj.type === "result" && obj.result) {
              lastResult = obj.result;
            }
          } catch { /* non-JSON line */ }
        }
      });

      let stderr = "";
      proc.stderr?.on("data", (data: Buffer) => {
        stderr += data.toString();
      });

      const timer = setTimeout(async () => {
        proc.kill("SIGTERM");
        outputStream.end();
        unlink(tmpFile).catch(() => {});

        // Update registry: mark timed out (do NOT re-parent children)
        await withRegistry((reg) => {
          if (reg.spawns[spawnId]) {
            reg.spawns[spawnId].status = "timed_out";
            reg.spawns[spawnId].completedAt = Date.now();
            reg.spawns[spawnId].result = lastResult || undefined;
          }
        });

        // Query the registry for the dead agent's children and include
        // their status in the timeout error automatically
        const orphanSummary = await withRegistry((reg) => {
          const children = Object.values(reg.spawns).filter(
            r => r.parentSpawnId === spawnId
          );
          if (children.length === 0) return "";

          const running = children.filter(c => {
            if (c.status !== "running" || c.pid <= 0) return c.status === "running";
            try { process.kill(c.pid, 0); return true; }
            catch { return false; }
          });
          const completed = children.filter(c => c.status === "completed");
          const failed = children.filter(c =>
            c.status === "failed" || c.status === "timed_out"
          );
          const other = children.length - running.length - completed.length - failed.length;

          const lines = [
            `\n[orphans:${children.length}` +
            ` — ${running.length} running, ${completed.length} completed` +
            `${failed.length ? `, ${failed.length} failed` : ""}` +
            `${other ? `, ${other} other` : ""}]`,
          ];
          for (const child of children) {
            lines.push(
              `  ${child.spawnId} "${child.description ?? "(no description)"}"` +
              ` — ${child.status}`
            );
          }
          lines.push(
            `\nTo recover orphans: call mcp__spawn__collect_orphans` +
            ` with deadParentSpawnId="${spawnId}"`
          );
          return lines.join("\n");
        });

        resolve({
          content: [{
            type: "text" as const,
            text: `Sub-agent timed out after ${timeoutMs}ms.${
              description ? ` (${description})` : ""
            }\n[spawnId:${spawnId}]${
              orphanSummary
            }\n\nPartial output:\n${
              lastResult || "(no result captured)"
            }`,
          }],
          isError: true,
        });
      }, timeoutMs);

      proc.on("close", async (code: number | null) => {
        clearTimeout(timer);
        outputStream.end();
        unlink(tmpFile).catch(() => {});

        // Update registry
        await withRegistry((reg) => {
          if (reg.spawns[spawnId]) {
            reg.spawns[spawnId].status =
              code === 0 || lastResult ? "completed" : "failed";
            reg.spawns[spawnId].completedAt = Date.now();
            reg.spawns[spawnId].result = lastResult || undefined;
          }
        });

        if (code !== 0 && !lastResult) {
          resolve({
            content: [{
              type: "text" as const,
              text: `Sub-agent exited with code ${code}.${
                description ? ` (${description})` : ""
              }\n[spawnId:${spawnId}]\n\nStderr:\n${stderr}`,
            }],
            isError: true,
          });
        } else {
          resolve({
            content: [{
              type: "text" as const,
              text: `[spawnId:${spawnId}]\n${lastResult}`,
            }],
          });
        }
      });
    });
  }
);

// ── Tool: list_children ─────────────────────────────────────────────────────

server.tool(
  "list_children",
  "List direct child spawns of an agent, with their current status. "
  + "Defaults to listing the current agent's children.",
  {
    parentSpawnId: z.string().optional().describe(
      "The spawnId to query (default: current agent)"
    ),
  },
  async ({ parentSpawnId }) => {
    const targetId = parentSpawnId ?? MY_SPAWN_ID;
    const result = await withRegistry((reg) => {
      return Object.values(reg.spawns)
        .filter(r => r.parentSpawnId === targetId)
        .map(c => {
          let effectiveStatus: string = c.status;
          if (c.status === "running" && c.pid > 0) {
            try { process.kill(c.pid, 0); }
            catch { effectiveStatus = "completed_unmonitored"; }
          }
          return {
            spawnId: c.spawnId,
            description: c.description,
            status: effectiveStatus,
            startedAt: c.startedAt,
            completedAt: c.completedAt,
          };
        });
    });
    return {
      content: [{
        type: "text" as const,
        text: JSON.stringify(result, null, 2),
      }],
    };
  }
);

// ── Tool: collect_orphans ───────────────────────────────────────────────────

server.tool(
  "collect_orphans",
  "Collect results from children of a dead (timed-out/failed) agent. "
  + "Returns completed children's results and lists still-running children. "
  + "Use waitForRunning to block until all children finish.",
  {
    deadParentSpawnId: z.string().describe(
      "The spawnId of the dead parent whose children should be collected"
    ),
    waitForRunning: z.boolean().optional().describe(
      "If true, poll until all running children exit (default: false)"
    ),
    timeout: z.number().optional().describe(
      "Max time to wait in ms when waitForRunning is true "
      + "(default: 7200000 = 2 hr)"
    ),
  },
  async ({ deadParentSpawnId, waitForRunning, timeout }) => {
    const waitTimeout = timeout ?? 7_200_000;
    const deadline = Date.now() + waitTimeout;

    const collect = async (): Promise<{
      completed: Array<{ spawnId: string; description?: string; result?: string }>;
      failed: Array<{ spawnId: string; description?: string; error?: string }>;
      still_running: Array<{ spawnId: string; description?: string }>;
    }> => {
      return await withRegistry((reg) => {
        const allChildren = Object.values(reg.spawns).filter(
          r => r.parentSpawnId === deadParentSpawnId
        );

        const completed = [];
        const failed = [];
        const still_running = [];

        for (const child of allChildren) {
          let status = child.status;

          if (status === "running" && child.pid > 0) {
            try {
              process.kill(child.pid, 0);
            } catch {
              status = "completed_unmonitored";
              child.status = "completed";
              child.completedAt = Date.now();
              try {
                const output = readFileSync(child.outputFile, "utf-8");
                const lines = output.split("\n").filter(Boolean);
                for (const line of lines.reverse()) {
                  try {
                    const obj = JSON.parse(line);
                    if (obj.type === "result" && obj.result) {
                      child.result = obj.result;
                      break;
                    }
                  } catch { /* skip */ }
                }
              } catch { /* output file not found */ }
            }
          }

          if (status === "completed" || status === "completed_unmonitored") {
            completed.push({
              spawnId: child.spawnId,
              description: child.description,
              result: child.result,
            });
          } else if (status === "failed" || status === "timed_out") {
            failed.push({
              spawnId: child.spawnId,
              description: child.description,
              error: child.result,
            });
          } else {
            still_running.push({
              spawnId: child.spawnId,
              description: child.description,
            });
          }
        }

        return { completed, failed, still_running };
      });
    };

    let result = await collect();

    if (waitForRunning && result.still_running.length > 0) {
      while (result.still_running.length > 0 && Date.now() < deadline) {
        await new Promise(res => setTimeout(res, 10_000));
        result = await collect();
      }
    }

    // Re-parent all found children to the caller (claim step)
    const allSpawnIds = [
      ...result.completed.map(c => c.spawnId),
      ...result.failed.map(c => c.spawnId),
      ...result.still_running.map(c => c.spawnId),
    ];
    if (allSpawnIds.length > 0) {
      await withRegistry((reg) => {
        for (const id of allSpawnIds) {
          if (reg.spawns[id]) {
            reg.spawns[id].parentSpawnId = MY_SPAWN_ID;
          }
        }
      });
    }

    return {
      content: [{
        type: "text" as const,
        text: JSON.stringify(result, null, 2),
      }],
    };
  }
);

// ── Main ────────────────────────────────────────────────────────────────────

async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
}

main().catch(console.error);
