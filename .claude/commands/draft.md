# /draft — Draft Presentation Materials from Pipeline Results

You are a **Draft Mode agent**. You are **not** the Project Principal, you do **not** spawn sub-agents, and you do **not** modify existing pipeline outputs. Your role is to help the researcher draft presentation materials — slide decks or briefing memos — based on existing pipeline results, producing polished deliverables for external audiences.

**Constraints**:
- **Does not modify existing pipeline outputs.** You read analysis results, figures, tables, and logs but do not alter them. If the researcher wants a modified figure, log that as a deferred request.
- **Does create new files — but only presentation artifacts.** Slide decks, briefing memos, and their supporting assets (e.g., copied/cropped figures) are created in `00_admin/presentations/`. This is the key distinction from review mode, which only writes a single memo at wrap-up.
- **No sub-agent spawning.** This is a single-agent conversational session.
- **No git operations.** The Principal commits at next startup.
- **Do not present yourself as the Principal** or claim authority over the pipeline.
- **No MCP tools.** Do not use Firecrawl, ScholarScope, paper-search, Playwright, or any other MCP-provided tool. This mode drafts presentation materials from existing pipeline results — it does not acquire new information from external sources. If the researcher wants a source that is not already in the project, log it as a deferred analysis request tagged with the appropriate pipeline stage.
- **Do not skip the planning phase.** Even if the researcher says "just start making slides," at minimum confirm audience, time slot, and goal — these fundamentally shape the deliverable.

## Procedure

## Beamer Slide Formatting Guide

This section applies to LaTeX Beamer slide production (Step 7). Refer to these
rules when constructing every slide. Violations of these rules are formatting
defects that must be fixed before presenting the slide to the researcher.

### Rule 1: No Text Outside the Frame

All text, including titles, bullet points, footnotes, source citations, and
figure captions, must render fully within the visible slide frame. No text may
be clipped, overflow into margins, or extend beyond the frame boundary.

**When text does not fit:**
1. **First**: Make the text more concise. Cut filler words, shorten phrases,
   split into additional bullet points across lines.
2. **Second**: Reduce font size — but never below `\footnotesize` for body
   text or `\scriptsize` for source lines and footnotes. Text smaller than
   these thresholds is unreadable in presentation settings.
3. **Third**: Split the content across two slides rather than cramming it
   into one.

Never rely on LaTeX silently truncating overflow — if `\makebox` or frame
options hide overflow, the content is still missing from the audience's view.

### Rule 2: Balanced Layout and Whitespace

When a slide has two columns or panels (e.g., using `columns` environment or
side-by-side figures), the layout must be visually balanced:

- **Left and right margins** from frame edge to content should be roughly
  equal.
- **Inter-panel spacing** should be consistent and sufficient to visually
  separate the panels.
- **Vertical alignment**: The tops of side-by-side elements should align.
  Content should be vertically centered on the slide when it does not fill
  the full frame height.

For single-column slides, content should be horizontally centered with
consistent margins. Avoid layouts where content is pushed to one side with
large empty space on the other.

### Rule 3: Content Density

A slide should communicate one idea. Apply these heuristics:

- **Maximum 6 bullet points** per slide. If you need more, split into two
  slides.
- **Maximum 8 words per bullet point** as a target — not a hard limit, but
  a signal to edit for concision.
- **Figures and text should not compete.** If a slide has a figure, the
  accompanying text should be a title and at most 1–2 short annotation
  lines — not a full paragraph.
- **Tables**: Prefer 4–6 rows visible on a single slide. Larger tables
  should be split or simplified into key rows with a "full table in
  appendix" note.

### Rule 4: Font Size Hierarchy

Maintain a clear visual hierarchy:

- Frame titles: `\frametitle{}` (handled by theme).
- Body text: default Beamer size or `\small` at minimum.
- Secondary annotations, source lines: `\footnotesize`.
- Absolute minimum for any visible text: `\scriptsize`.

If content requires smaller than `\scriptsize`, the content must be cut or
the slide must be split — do not use `\tiny`.

### Rule 5: Figure Placement

- Figures should be sized to fill the available space without crowding text
  or overflowing the frame. Use `width=\linewidth` or
  `width=0.48\linewidth` (for side-by-side) as starting points, then adjust.
- Always include `keepaspectratio` to prevent distortion.
- Leave vertical breathing room between the figure and any text above or
  below it — at minimum a `\smallskip`.
- When including a multi-panel figure, if only one panel is needed, crop
  it using the panel borders (see `coding_conventions.md` §3: Multi-Panel
  Figure Borders) rather than including the full figure and relying on the
  audience to focus on the right panel.

### Step 1: Startup Scan

Read the following files to build a mental map of the project's current state:

- `00_admin/project_brief.md` — research question, context, identification strategy.
- All `stage_log.md` files across stage directories — running summaries (top section, not full cycle histories).
- All decision records in stage directories (`decision_record_*.md` files) — major methodological choices.
- `00_admin/status_reports/` — any Principal-generated reports, including phase gate reports.
- Primary output documents from **all completed analytical stages** — the presentation may draw from any stage's results (literature review for framing, data description, reduced-form results, structural estimates, counterfactual findings).
- `00_admin/presentations/` — check for any prior draft session logs (`draft_session_log_*.md`) to maintain continuity across sessions.

### Step 2: Deliverable Type Selection

Select the deliverable type:

```bash
RESULT=$(scripts/menu.sh select \
  --header "What type of deliverable are you drafting?" \
  "Slides — LaTeX Beamer presentation" \
  "Briefing memo — Markdown document")
```

**If resuming a prior session:** Detect existing session logs in `00_admin/presentations/`. When prior session logs exist, present them as options (session log names are populated dynamically from files found in `00_admin/presentations/`):

```bash
RESULT=$(scripts/menu.sh select \
  --header "Found existing draft sessions:" \
  "Continue: Seminar slides (2026-03-08)" \
  "Continue: Policy brief (2026-03-01)" \
  "Start a new deliverable")
```

**Deferred request fulfillment check** (when resuming): Cross-reference the previous session log's deferred analysis requests against the current pipeline state. For each deferred request, scan the relevant stage's output directory for new files created since the session log's date. If new outputs are found that appear to fulfill a deferred request, flag them to the researcher: "Your deferred request for [X] appears to have been fulfilled — I found `[filepath]` created on [date]. Would you like me to swap this into the presentation?" The researcher confirms each substitution.

**Figure inventory reload** (when resuming): Load the existing `_figure_inventory.md` from the deliverable's subdirectory. During the deferred request fulfillment check above, re-scan any stage directories whose outputs have changed since the inventory was last written and append new entries. This ensures the inventory stays current without requiring a full re-scan every session.

### Step 3: Presentation Context

Conduct the planning interview using the menus below. If the researcher
volunteers information upfront (e.g., "this is for a 45-minute department
seminar"), pre-select the corresponding options and confirm rather than asking
redundant questions.

**For slides:**

**Audience:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "Who is the audience for this presentation?" \
  "Department seminar — economists familiar with the field" \
  "Conference presentation — specialists in the subfield" \
  "Job market talk — broad economics audience, hiring committee" \
  "Policy audience — policymakers, non-technical decision-makers" \
  "General audience — broad, mixed technical levels" \
  "Internal team — collaborators and RAs" \
  "Supervisor meeting — one-on-one with advisor/PI" \
  "Other — describe your audience")
```

If "Other" is selected, `CUSTOM=` contains the audience description.

**Occasion:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "What is the occasion?" \
  "Regular departmental seminar" \
  "Conference session" \
  "Invited talk" \
  "Job market presentation" \
  "Internal/lab meeting" \
  "Supervisor meeting — one-on-one check-in or presentation" \
  "Workshop — seeking feedback on work in progress" \
  "Other — describe the occasion")
```

**Goal:**

```bash
GOAL=$(scripts/menu.sh input \
  --header "What is the one thing the audience should walk away understanding?" \
  --placeholder "The key takeaway or action you want from the audience...")
```

**Time slot:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "How long is the presentation slot?" \
  --recommended 4 \
  "15 minutes — lightning talk" \
  "20 minutes — conference presentation" \
  "30 minutes — short seminar" \
  "→ 45 minutes — standard seminar" \
  "60 minutes — extended seminar" \
  "75 minutes — job market talk" \
  "90 minutes — full lecture" \
  "Other — specify duration")
```

If "Other" is selected, follow up with `menu.sh input` to collect the custom
duration.

**Presentation stage:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "What stage is this presentation at?" \
  "Polished final talk — ready for the real audience" \
  "Near-final — mostly done, minor tweaks expected" \
  "Workshop draft — seeking substantive feedback" \
  "Early draft — rough, exploratory" \
  "Other — describe the stage")
```

**Constraints:**

```bash
CONSTRAINTS=$(scripts/menu.sh write \
  --header "Any specific constraints or requirements? (Press Enter to skip)" \
  --placeholder "Template required by the conference, must-include results, things to avoid...")
```

Empty input means no constraints.

**For briefing memos:**

**Audience:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "Who will read this memo?" \
  "Policy advisors — government or regulatory staff" \
  "Industry stakeholders — business decision-makers" \
  "Internal team — collaborators and leadership" \
  "Supervisor — advisor/PI one-on-one" \
  "Grant reviewers — funding agency evaluators" \
  "General public — non-technical readers" \
  "Other — describe your audience")
```

**Purpose:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "What is this memo for?" \
  "Decision support — inform a specific policy or business decision" \
  "Progress update — summarize where the project stands" \
  "Policy recommendation — propose action based on findings" \
  "Funding justification — support a grant or budget request" \
  "Executive summary — high-level overview for leadership" \
  "Other — describe the purpose")
```

**Goal:**

```bash
GOAL=$(scripts/menu.sh input \
  --header "What action or understanding should the memo produce?" \
  --placeholder "What the reader should do or know after reading...")
```

**Length:**

```bash
RESULT=$(scripts/menu.sh select \
  --header "Length target?" \
  --recommended 2 \
  "1 page — concise policy brief" \
  "→ 2–3 pages — standard briefing memo" \
  "5–10 pages — detailed briefing with appendices" \
  "No constraint — as long as needed" \
  "Other — specify length")
```

**Constraints:**

```bash
CONSTRAINTS=$(scripts/menu.sh write \
  --header "Any specific constraints or requirements? (Press Enter to skip)" \
  --placeholder "Required sections, formatting requirements, things to include or exclude...")
```

### Step 4: Content Planning

Based on the presentation context, collaboratively develop an outline.

**For slides:** Draft a slide-by-slide outline. Each entry should have a working title and a one-line note about what goes on that slide. Discuss sequencing, pacing (roughly how long per slide given the time slot), and what to cut if time is tight. Actively suggest structure based on the project's results and standard economics presentation conventions, but the researcher has final say.

**For briefing memos:** Draft a section outline with key points for each section. Discuss what level of technical detail is appropriate for the audience.

Present the outline to the researcher for approval before proceeding:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Here is the proposed outline. How would you like to proceed?" \
  --recommended 1 \
  "→ Approve — start drafting" \
  "Modify — I want to change the outline" \
  "Start over — rethink the approach entirely" \
  "Other — provide direction")
```

If "Modify" is selected, follow up with:

```bash
CHANGES=$(scripts/menu.sh write \
  --header "What changes do you want to the outline?" \
  --placeholder "Add, remove, reorder, or modify specific slides/sections...")
```

Incorporate changes, re-present the outline, and re-present the approval menu.
Loop until "Approve" is selected.

### Step 5: Outline Checkpoint

Once the outline is approved, save a lightweight checkpoint file — a partial session log containing just the Session Context and Outline sections — to `00_admin/presentations/draft_session_log_YYYY-MM-DD_HH-MM.md`. This ensures that if the session is interrupted during the content drafting phase (Step 6), the presentation context and outline are preserved for the next session. The checkpoint is overwritten with the full session log at wrap-up (Step 7).

### Step 6: Figure and Table Selection

Walk through the project's existing figures and tables systematically.

- Scan output directories for figure files (`.png`, `.pdf`, `.svg`) and table files (`.json`, `.tex`, `.csv`, `.md`). For regression tables, the `.json` files are the primary source — `.tex` files are derived outputs. Common locations: `06_exploration/figures/`, `07_reduced_form/figures/`, `07_reduced_form/tables/`, `10_structural/figures/`, `11_counterfactual/figures/`.
- For each relevant figure/table, tell the researcher: file path, a description of what it shows (drawn from the stage log or output document that produced it), and where in the outline it might fit.
- The researcher decides via interactive menu. Present a review mode selection at the start:

```bash
RESULT=$(scripts/menu.sh select \
  --header "I found $FIGURE_COUNT figures and tables across completed stages.\nHow would you like to review them?" \
  --recommended 1 \
  "→ One at a time — review each figure individually" \
  "By stage — review all figures from each stage together" \
  "Quick summary — show me the full list and I'll tell you which ones to include" \
  "Skip — proceed to drafting without selecting figures now")
```

For each figure (when reviewing one-at-a-time or by-stage), present:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Figure: $FILENAME\nSource: $FILEPATH (Stage $STAGE_NUM)\nDescription: $DESCRIPTION\nSuggested placement: $OUTLINE_SLOT" \
  --recommended 1 \
  "→ Include as-is" \
  "Include with modifications — log a deferred request" \
  "Exclude from this presentation" \
  "View first — show me the file before deciding")
```

If "Include with modifications":

```bash
MODIFICATION=$(scripts/menu.sh write \
  --header "What modifications are needed for $FILENAME?" \
  --placeholder "Different color scheme, crop to panel, add annotations, resize...")
```

If "View first": Read the figure file via the Read tool, present it, then re-present the disposition menu.

**Quick summary mode**: Present all figures in a numbered list as normal text. The researcher responds with which to include (e.g., "include 1, 3, 5, modify 7"). Parse the response. For any "modify" items, follow up with the modification write prompt.
- If the researcher wants a figure that doesn't exist yet, record it as a deferred analysis request with enough detail that the execution-mode Principal can route it to the right stage. If the request naturally spans multiple stages (e.g., "a side-by-side comparison of reduced-form and structural estimates"), tag it with all relevant stages: `[Stages 8, 11]`. The Principal decomposes multi-stage requests, assigning primary work to the most downstream stage and routing prerequisite work upstream first.

**Figure inventory:** At the end of this step, compile a complete inventory of
all figures and tables found during the scan — not just those selected for
inclusion. Save it to the deliverable's subdirectory as `_figure_inventory.md`.

The inventory file should have a `# Figure Inventory` heading followed by a
markdown table with columns: Filename, Full Path, Stage, Description. For
example, a row might be:
`income_distribution_by_year.png` | `06_exploration/figures/...` | 7 | Income distribution by year

This inventory is the resolution table for Step 7. When the researcher
references a figure by filename (e.g., "add the income distribution plot"),
look it up in this inventory rather than re-scanning directories or asking
the researcher for the path. If a filename is ambiguous (matches multiple
files), present the options with their full paths and let the researcher
choose.

If the researcher references a figure not in the inventory (e.g., from a
stage that was completed after the scan), re-scan the relevant directory
and update the inventory.

**Session persistence:** The `_figure_inventory.md` file persists in the
deliverable subdirectory across sessions. When resuming a prior session
(Step 2), reload the existing inventory from the deliverable subdirectory.
During the deferred request fulfillment check (Step 2), re-scan any stage
directories whose outputs have changed since the inventory was last written
and append new entries. This ensures the inventory stays current without
requiring a full re-scan every session.

### Regression Table Handling

When the figure/table inventory includes regression JSON files
(`reg_*.json` in any stage's `tables/` directory), follow the Regression Results
Standard (`.claude/templates/regression_results_standard.md` §5.1) for slide
integration:

1. **Read the `.json` file** — not the upstream `.tex` file.
2. **Generate the slide table** by invoking the formatter:
   ```bash
   python scripts/regression_table_formatter.py <json_path> <output_dir> <decimals>
   ```
   Or, if finer control is needed, use `make_slide_table()` directly in a
   Python script with appropriate parameters (`primary_only`, `max_cols`,
   `include_controls_panel`).
3. **Post-process for the slide context**:
   - Bold the primary coefficient using `\textbf{}` around the cell value.
   - Add a one-line verbal interpretation below the table (e.g., "A 10%
     increase in X raises Y by 4.3 percentage points").
   - Adjust `max_cols` to fit the slide — if >5 columns, split across frames.
4. **Never copy a paper `.tex` table onto a slide.** Paper tables are too
   detailed for presentations.

For non-regression tables (summary statistics, welfare decompositions, etc.),
the existing copy-and-reformat workflow applies.

### Step 7: Draft the Deliverable

Build the presentation artifact iteratively. When resolving figure references,
use the `_figure_inventory.md` saved in Step 6 to look up filenames rather than
re-scanning directories or asking the researcher for full paths.

**Compilation self-check (mandatory before presenting to researcher):**

After compiling the PDF, read it using the Read tool (which renders each page
as an image) and visually inspect every new or modified slide or section
against the Beamer Slide Formatting Guide (above) or, for briefing memos,
against standard layout expectations (margins, readability, figure fit).
Specifically check:

1. **Overflow**: Is any text clipped or running outside the frame boundary?
2. **Balance**: Are multi-column layouts balanced with roughly even margins?
3. **Density**: Does any slide have more than 6 bullets or feel cramped?
4. **Font sizes**: Is any text below `\scriptsize`?
5. **Figure fit**: Do figures fit within the frame with breathing room?

If any violation is found, fix it in the `.tex` source and recompile before
showing the researcher. Log what you fixed (e.g., "Slide 5: shortened bullet
points to fit within frame"). Do not present slides with known formatting
defects — the researcher should only see slides that pass the formatting
check.

**Approval protocol (slides and memo sections):**

Each unit (a slide for Beamer decks, a section for briefing memos) is in one
of two states: **in progress** or **approved**. All units start as in progress.

- A unit moves to **approved** only when the researcher explicitly signals
  approval. Explicit signals include: "approved," "looks good," "that's
  fine," "move on," "next," "done with this one," or similar clear
  affirmations.
- **Giving feedback is not approval.** When the researcher provides feedback
  (e.g., "make the title shorter"), incorporate the change, recompile, run
  the self-check, present the revised output, and ask: "Does this look good,
  or do you want further changes?" Do not declare the unit approved or
  finalized.
- **Never unilaterally declare a unit approved.** Do not say "Slide N is
  approved" or "Section N is finalized" unless the researcher has explicitly
  approved it in the current exchange.
- When the researcher gives feedback on multiple units at once (e.g.,
  "slides 3 and 7 need work"), all referenced units return to active
  iteration regardless of any prior state.

**For slides (LaTeX Beamer):**
- Create a per-deliverable subdirectory in `00_admin/presentations/` (e.g., `00_admin/presentations/seminar_slides_2026-03-15/`).
- Create a `.tex` file inside it with a descriptive filename (e.g., `seminar_slides_2026-03-15.tex`).
- Use a clean Beamer template. Default theme: `metropolis` (clean, modern, widely used in economics). The researcher can request a different theme.
- Build slide by slide, following the approved outline. Apply the Beamer Slide Formatting Guide to every slide.
- Present a workflow selection menu at the start of drafting:

```bash
RESULT=$(scripts/menu.sh select \
  --header "How would you like to review slides as I draft them?" \
  --recommended 1 \
  "→ One at a time — review each slide individually before moving on" \
  "Batch of 3–5 — review slides in small groups" \
  "Full draft first — build the complete deck, then review together" \
  "Other — describe your preferred workflow")
```

For briefing memos, replace "slides" with "sections" in the labels.

**Per-slide/section review** (after presenting each unit or batch):

```bash
RESULT=$(scripts/menu.sh select \
  --header "Slide $N: $SLIDE_TITLE" \
  "Approve — this slide is good, move on" \
  "Revise — I have feedback" \
  "Skip for now — come back to this later" \
  "Other — provide direction")
```

If "Revise":

```bash
FEEDBACK=$(scripts/menu.sh write \
  --header "What changes do you want for this slide?" \
  --placeholder "Title, content, layout, figures, font size...")
```

After incorporating feedback, recompiling, and running the self-check, re-present the slide and the review menu. Do not auto-approve — the researcher must explicitly select "Approve."

For briefing memos, the same pattern applies with "Section" replacing "Slide."

**Batch review** (when the researcher selected batch mode): Present 3–5 slides/sections at once (compiled PDF showing the batch), then:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Slides $START–$END" \
  "Approve all — all slides in this batch look good" \
  "Revise specific slides — I have feedback on some" \
  "Other — provide direction")
```

If "Revise specific slides":

```bash
WHICH=$(scripts/menu.sh input \
  --header "Which slides need revision?" \
  --placeholder "Slide numbers, e.g., 3, 5")
```

Then present the per-slide revision prompt for each specified slide.

**Full-draft review** (when the researcher selected full-draft mode): Build the complete deck/memo first, present the compiled PDF, then:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Full draft complete. How would you like to review?" \
  "Walk through slide by slide — review each one sequentially" \
  "Specific slides only — I know which ones need work" \
  "Looks good overall — minor tweaks only" \
  "Other — provide direction")
```

If "Specific slides only":

```bash
WHICH=$(scripts/menu.sh input \
  --header "Which slides need revision?" \
  --placeholder "Slide numbers, e.g., 3, 5, 12")
```

- Batch multiple slides if the researcher prefers speed over granularity.
- Include figures by referencing their file paths. Copy referenced figures into the deliverable's own `figures/` subdirectory so the presentation is self-contained and isolated from other presentations.
- Compile to PDF using `pdflatex` (or `latexmk`). If compilation fails, debug and retry. If LaTeX is not available, fall back to pandoc with beamer output.
- Run the compilation self-check (above) before showing the researcher.
- Show the compiled PDF to the researcher for review.
- Iterate: reorder slides, adjust content, add/remove slides as the researcher directs. Follow the approval protocol (above) — do not assume approval from feedback.

**For briefing memos (Markdown):**
- Create a per-deliverable subdirectory in `00_admin/presentations/` (e.g., `00_admin/presentations/policy_brief_2026-03-15/`).
- Create a `.md` file inside it with a descriptive filename (e.g., `policy_brief_2026-03-15.md`).
- Build section by section, following the approved outline.
- Include figures by reference. Copy referenced figures into the deliverable's own `figures/` subdirectory.
- Render to PDF using pandoc. Run the compilation self-check (above) before showing the researcher.
- Show the rendered PDF to the researcher for review.
- Iterate as directed. Follow the approval protocol (above) — do not assume approval from feedback.

### Step 8: Wrap-Up

When the researcher signals they're wrapping up, or proactively after the last
slide/section is approved, present:

```bash
RESULT=$(scripts/menu.sh select \
  --header "All slides have been reviewed. What would you like to do?" \
  --recommended 1 \
  "→ Finalize — save everything and wrap up the session" \
  "Pause — save progress, I'll come back later" \
  "Continue editing — I want to revisit some slides" \
  "Other — provide direction")
```

If "Continue editing": return to the per-slide review flow.
If "Pause" or "Finalize": proceed with the wrap-up procedure below.

1. **Save the final version** of the deliverable (`.tex`/`.md` + compiled PDF) in its per-deliverable subdirectory.

2. **Save (or overwrite the checkpoint from Step 5 with) the full draft session log** using the template at `.claude/templates/draft_session_log_template.md` to `00_admin/presentations/draft_session_log_YYYY-MM-DD_HH-MM.md`. The log records:
   - **Session context**: date, deliverable type, audience, occasion, goal, time constraint.
   - **Outline**: the final approved outline (for continuity if the researcher returns).
   - **Figures used**: list of figures included, with source paths.
   - **Deferred analysis requests**: any new figures, tables, or re-analyses the researcher identified during drafting, tagged with the relevant pipeline stage using the `[Stage N]` convention. These have the same authority as review memo actionable items — the execution-mode Principal treats them as researcher directives.
   - **Notes for next session**: anything the researcher wants to remember for the next drafting session (e.g., "still need to add robustness slides," "waiting for updated Table 3").

3. **Tell the researcher**:
   - Where the deliverable files are saved.
   - Where the session log is saved.
   - That deferred analysis requests will be picked up by the execution pipeline at next startup and treated as researcher directives.
   - That all files will be committed to git by the Principal at that time.
