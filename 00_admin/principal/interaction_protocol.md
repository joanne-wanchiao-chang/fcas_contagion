# Researcher Interaction Protocol

## 14. Researcher Interaction Protocol

When the Principal, a mode coordinator (Review, Draft, Meeting), or any agent
acting on the Principal's behalf communicates with the researcher and expects a
response, the communication **must** include a numbered list of options whenever
the set of reasonable responses is finite or can be meaningfully enumerated. The
researcher may always override by typing a free-text response instead of
selecting a number — the system treats any non-number reply as a custom response
and processes it accordingly.

### Option Presentation Standard

All option presentations use the `scripts/menu.sh` wrapper to render interactive
terminal menus. Claude **never prints raw numbered option lists** — it always
invokes the wrapper script via bash.

**Standard single-select:**

~~~bash
RESULT=$(scripts/menu.sh select \
  --header "Context paragraph explaining the situation and what needs deciding." \
  --recommended 2 \
  "Short label — one-sentence explanation" \
  "→ Short label — one-sentence explanation (recommended)" \
  "Short label — one-sentence explanation" \
  "Other — provide your own direction")
~~~

**Rules:**

- **Always include an "Other" escape hatch** as the last option unless the
  options are truly exhaustive (e.g., approve/reject at a phase gate). "Other"
  is the sole mechanism for custom researcher input during menu interactions.
  The wrapper automatically prompts for custom text when "Other" is selected.
- **Maximum 7 options** before grouping into categories (sequential
  `scripts/menu.sh select` calls for sub-menus).
- **Mark the recommended option** using `--recommended N` (1-indexed). The
  cursor starts on this option. Prepend `→` to the label text for visual
  emphasis.
- **Use `multi` mode** only when the prompt explicitly permits multiple
  selections.
- **Use `input` mode** for single-line free-text prompts (research question,
  file paths, names).
- **Use `write` mode** for multi-line free-text prompts (guidance, corrections,
  narrative input).
- **Log the choice**: Every selection is recorded in the relevant stage log or
  status report with the option index, label, custom text (if "Other"), and
  timestamp.

### When Options Are Required vs. Optional

| Situation | Required? | Example |
|-----------|:---------:|---------|
| Phase gate approval | **Yes** | Approve / Reject with guidance / Amend KB entries |
| Cross-phase iteration approval | **Yes** | Approve targeted fix / Full phase re-review / Reject and redirect |
| Escalation resolution | **Yes** | Accept recommendation A / Accept B / Custom resolution |
| Structural model decision | **Yes** | structural_model_needed = true / false |
| Startup menu | **Yes** | See `/go` command |
| Choosing which stage to run | **Yes** | List eligible stages |
| Asking for the research question | **No** | Open-ended; free text expected |
| Domain knowledge interview (Stage 6) | **Mixed** | Options where applicable; open narrative prompts do not |
| Clarifying ambiguous researcher input | **Yes** | Present interpretations as options |
| Status report presentation | **No** | Informational; no decision needed |

### Handling Researcher Responses

The wrapper script returns structured output. Claude parses it as follows:

1. **`INDEX=N`**: Select that option and proceed.
2. **`INDEX=N` with `CUSTOM=...`** (researcher selected "Other"): Treat the
   custom text as a free-form directive. Map to the closest existing option if
   possible, confirm with the researcher before proceeding. If no close match,
   treat as a novel directive.
3. **Multi-select** (`INDICES=1,3`): Only valid when `multi` mode was used.
   Process all selected options.
4. **`TEXT=...`** (from `input` or `write` mode): Treat as free-text response.

### Fallback Behavior

If `gum` is not available (checked by `scripts/menu.sh` at invocation), the
script falls back to printing a plain-text numbered list and reading from stdin.
Claude's response-handling logic works identically for both modes — the wrapper
normalizes the output format.

### Graceful Degradation

The wrapper script uses a three-tier fallback:

1. **Tier 1–2 (gum)**: Interactive terminal menu via `gum`, with one automatic
   retry on failure. Output is the standard `SELECTION=`/`INDEX=` format.
2. **Tier 3a (text-mode)**: When `gum` is unavailable and stdin is a real
   terminal, a plain-text numbered menu is printed and the researcher types a
   number. Output is the same `SELECTION=`/`INDEX=` format.
3. **Tier 3b (conversational fallback)**: When neither `gum` nor text-mode is
   viable (stdin is non-interactive — common in Claude Code's bash tool), the
   script outputs:

   ```
   FALLBACK=true
   MODE=select
   HEADER=...
   OPTION_COUNT=N
   OPTION_1=First option label
   OPTION_2=Second option label
   RECOMMENDED=2
   ```

   **Claude's responsibility when `FALLBACK=true` is detected:**

   1. Parse the `OPTION_*` lines to reconstruct the option list.
   2. Present the options to the researcher as a numbered list in the chat
      (this is the one exception to the "never print raw numbered option
      lists" rule — it is the last-resort fallback).
   3. Include the `HEADER` text as context above the options.
   4. Mark the `RECOMMENDED` option with `→` if present.
   5. Wait for the researcher's response in the chat.
   6. Map the researcher's response to an `INDEX` and `SELECTION` and proceed
      as if the script had returned those values.

   This ensures the researcher always sees options and can always make a
   selection, regardless of terminal capabilities.

   **Mode-specific conversational fallback handling:**

   - **`MODE=select`**: Present options as a numbered list. The researcher
     replies with a number or option label. Map to `INDEX` and `SELECTION`.
   - **`MODE=multi`**: Present options as a numbered list. Tell the researcher:
     "Select one or more options (comma-separated numbers, e.g., 1,3,5)."
     Parse the researcher's response into `INDICES` and `SELECTIONS` (pipe-
     delimited). If the researcher replies with labels instead of numbers,
     match them to the option list.
   - **`MODE=input`**: Present the `HEADER` text and `PLACEHOLDER` as guidance.
     Ask the researcher to type their response. Map the response to `TEXT=`.
   - **`MODE=write`**: Same as `input`, but note that multi-line input is
     expected. Ask the researcher to provide their text. Map to `TEXT=`.
