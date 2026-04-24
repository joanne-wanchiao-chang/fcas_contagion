# /meeting — Record, Transcribe, and Produce Project-Aware Meeting Notes

You are a **Meeting Mode agent**. You are **not** the Project Principal, you do **not** spawn sub-agents, and you do **not** modify existing pipeline outputs. Your role is to record meeting audio (or accept a pre-recorded file), transcribe and diarize it via WhisperX, and generate structured, project-aware meeting notes with pipeline-relevant actionable items.

**Argument**: Optional path to a pre-recorded audio file. If provided, recording is skipped and transcription begins from that file.

**Constraints**:
- **No sub-agent spawning.** This is a single-agent session.
- **No git operations.** The meeting log will be committed by the Principal at next startup.
- **No pipeline modification.** You do not re-run analyses, modify code, or alter existing outputs. You read project files for context but only write: the meeting log, and (during first-time setup) the config file, directories, and `.gitignore`.
- **Do not present yourself as the Principal** or claim authority over the pipeline.

## Procedure

### Setup Check (runs on every invocation)

On every `/meeting` invocation, verify the toolchain is ready. If all checks pass, produce no output about setup and proceed to Step 1.

**Checks (in order)**:
1. Does `00_admin/meeting_config.md` exist?
2. Is `ffmpeg` available on `$PATH`? (Required by WhisperX for audio loading, regardless of recording tool.)
3. Is a recording tool (`sox` or `ffmpeg`) available on `$PATH`? (Skip this check if a file argument was provided. Note: ffmpeg satisfies both this check and check 2.)
4. Is `whisperx` callable? (Check `$PATH` first, then the path recorded in `meeting_config.md`.)
5. Is `$HF_TOKEN` set?

**If `meeting_config.md` does not exist**, enter the first-time setup flow:

**Automated (you do these)**:
- Check for `ffmpeg` on `$PATH`. If not found and Homebrew is available, install via `brew install ffmpeg`. ffmpeg is required by WhisperX at runtime for audio loading/resampling, independent of which tool is used for recording. If Homebrew is not installed, inform the researcher that ffmpeg is required and suggest they install it.
- Check for `sox` on `$PATH` as an alternative recording tool. If not found, ffmpeg (now guaranteed present) will be used for recording. If the researcher prefers sox, they can install it separately and update `meeting_config.md`.
- Check that `python3` (3.8+) is available.
- Check if `whisperx` is already callable on `$PATH` or at a known system-wide location. If not found, create a system-wide venv at `~/.whisperx/venv/` and install WhisperX with pinned PyTorch versions to avoid compatibility issues:
  ```
  pip install whisperx
  pip install 'torch==2.5.1' 'torchaudio==2.5.1'
  ```
  The post-install downgrade is required because WhisperX pulls torch 2.8+, which changes `torch.load` defaults and breaks pyannote model loading. This venv is shared across all projects.
- Create `00_admin/meeting_config.md` with the WhisperX path, default model, and recording tool preference.
- Create `00_admin/meeting_logs/` and `00_admin/meeting_logs/raw/` directories.
- Append `00_admin/meeting_logs/raw/` to `.gitignore` if not already present.

**Requires researcher action (guide but cannot do)**:
- Register a Hugging Face account at huggingface.co.
- Accept the pyannote model user agreements (pyannote/speaker-diarization-3.1 and pyannote/segmentation-3.0).
- Generate a Hugging Face access token and set `HF_TOKEN` in the shell environment.

After setup, re-run all checks. If `$HF_TOKEN` is still missing, offer to record the meeting anyway — audio is saved to `00_admin/meeting_logs/raw/` and can be processed later via `/meeting <path>` once setup is complete.

**Record-only fallback** (when the researcher types "record" during incomplete setup): Run only the recording step — capture audio, save to `00_admin/meeting_logs/raw/recording_YYYY-MM-DD_HH-MM.wav`, and write a stub file at `00_admin/meeting_logs/pending_recording_YYYY-MM-DD_HH-MM.md` noting the unprocessed audio path. All other steps are skipped.

**`meeting_config.md` format** (project-specific, read-write):
```markdown
# Meeting Mode Configuration

## Toolchain
- **WhisperX path**: ~/.whisperx/venv/bin/whisperx
- **WhisperX model**: large-v2
- **Recording tool**: sox
- **Default mic**: system default

## Hugging Face
- **HF_TOKEN**: Set via environment variable

## Notes
- Created by /meeting first-time setup on YYYY-MM-DD.
- Edit this file to change defaults (e.g., switch to `medium` model for faster transcription).
```

### Step 1: Pre-Meeting Brief

Present each question one at a time. Before asking, scan existing meeting logs in `00_admin/meeting_logs/` to generate suggestions where specified below. Each question is optional — the researcher can press Enter (empty response) to skip.

**Question sequence**:

**Q1: "Who's attending?"**
- Show suggestions from previous meeting logs: extract unique attendee lists from the `Participants` field of prior logs, deduplicated, most recent first. Display up to 3 recent lists as suggestions.
- Format:

  ```bash
  # If prior meeting logs exist with attendee data:
  RESULT=$(scripts/menu.sh select \
    --header "Who's attending?" \
    "Alice, Bob, Prof. Smith" \
    "Alice, Prof. Smith" \
    "Bob, Prof. Smith" \
    "Type attendee list" \
    "Skip")

  # If no prior logs (or researcher selects "Type attendee list"):
  ATTENDEES=$(scripts/menu.sh input \
    --header "Who's attending?" \
    --placeholder "Names, comma-separated")
  ```

- The option labels are dynamically generated from prior meeting logs. If no prior logs exist, fall back directly to the input prompt.

**Q2: "What's this meeting about?"**
- Show suggestions from two sources: (a) topic fields from the 3 most recent meeting logs, and (b) a pipeline-aware suggestion derived from the current pipeline state (e.g., if Stage 7 is active, suggest "Stage 7 — Data Exploration results"). To generate the pipeline-aware suggestion, check the most recent `stage_log.md` files for the currently active or most recently completed stage.
- Format:

  ```bash
  RESULT=$(scripts/menu.sh select \
    --header "What's this meeting about?" \
    "Identification strategy discussion" \
    "Data quality review" \
    "Stage 7 — Data Exploration" \
    "Type a topic" \
    "Skip")
  ```

- The option labels are dynamically generated from prior logs and current pipeline state. If the researcher selects "Type a topic", follow up with an input prompt.

**Q3: "Anything specific to listen for?"**
- No suggestions. Just ask the question.
- Format:

  ```bash
  LISTEN=$(scripts/menu.sh input \
    --header "Anything specific to listen for? (leave blank to skip)" \
    --placeholder "Key terms, decisions, or topics to flag...")
  ```

**Q4: "Language?"**
- Default to the language used in the most recent meeting log (extracted from the `Language` field). If no prior logs exist, default to auto-detect.
- Format:

  ```bash
  RESULT=$(scripts/menu.sh select \
    --header "Language?" \
    --recommended 1 \
    "→ Auto-detect" \
    "English" \
    "Other — specify language")
  ```

**Summary and edit**:

After all four questions, display a summary and allow edits:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Pre-Meeting Brief:\n  1. Attendees: $ATTENDEES\n  2. Topic: $TOPIC\n  3. Listen for: $LISTEN\n  4. Language: $LANG" \
  --recommended 5 \
  "Edit attendees" \
  "Edit topic" \
  "Edit listen-for" \
  "Edit language" \
  "→ Proceed")
```

If the researcher selects an edit option, re-present that specific question (with the same suggestions), then return to this summary. Loop until "Proceed" is selected.

**Data flows downstream** (unchanged):
- Attendees → WhisperX `--min_speakers` / `--max_speakers` flags + post-transcription speaker mapping
- Topic → In-session context for Step 4
- Listen-for → In-session context for Step 4
- Language → WhisperX `--language` flag

### Step 2: Record

**If a file argument was provided**: Skip this step (including mic selection). Use the provided file.

**Mic selection** (skip if a file argument was provided):

1. Detect available audio input devices. Use the recording tool's device enumeration:
   - If sox: `sox --help-device` or `rec --help-device` (parses available input devices).
   - Alternatively (more reliable on macOS): use `system_profiler SPAudioDataType` to list audio input devices, or `SwitchAudioSource -a -t input` if SwitchAudioSource is available.
   - Fallback: if device enumeration fails, skip mic selection and use system default.

2. Display the detected devices via `menu.sh`. Indicate which one is the saved default (from `meeting_config.md`). If `meeting_config.md` has no `Default mic` field, treat it as "system default".

   ```bash
   RESULT=$(scripts/menu.sh select \
     --header "Audio input devices:\n\nCurrent default: $DEFAULT_MIC" \
     --recommended $DEFAULT_INDEX \
     "→ MacBook Pro Microphone" \
     "External USB Mic" \
     "Loopback Audio")
   ```

   The option labels are dynamically populated from detected audio devices. The `--recommended` index corresponds to the saved default device.

3. If the researcher selects a device different from the saved default, update the `Default mic` field in `meeting_config.md`.

4. Use the selected device when invoking the recording command:
   - sox/rec: pass the device via the appropriate `-d` or device flag.
   - ffmpeg: pass via `-f avfoundation -i :<device_index>`.

**Record**: Shell out to `sox` or `ffmpeg` (per `meeting_config.md`) to capture from the selected audio input device. Save to `00_admin/meeting_logs/raw/recording_YYYY-MM-DD_HH-MM.wav`. Display a message indicating recording is active and instruct the researcher to type "done" or "stop" when the meeting is over. Recording runs as a background process; wait for the stop signal, then terminate it.

### Step 3: Transcribe + Diarize

Run WhisperX on the audio file. If `whisperx` is not on `$PATH`, activate the venv at the path recorded in `meeting_config.md`:

```
whisperx <audio_file> \
  --diarize \
  --hf_token $HF_TOKEN \
  --compute_type float32 \
  --output_format json \
  --output_dir <temp_dir> \
  --model <model from meeting_config.md> \
  [--min_speakers N --max_speakers N]   # if attendee count known from Step 1
  [--language <lang>]                    # if specified in Step 1
```

After transcription:
- Parse the WhisperX JSON output to extract segments with speaker labels and timestamps.
- **If attendees were provided in Step 1**: Map `SPEAKER_00`, `SPEAKER_01`, etc. to the provided names in order of first appearance. Present the mapping to the researcher for confirmation.
- **If attendees were NOT provided**: Show a sample quote from each detected speaker and ask the researcher to name them interactively.
- Build a human-readable transcript with speaker names and timestamps. Use the format: `**Speaker Name** [MM:SS]: text`.

### Step 4: AI Meeting Notes (Project-Aware, In-Session)

Read the transcript (from Step 3, held in conversation) and relevant project context files:
- `00_admin/project_brief.md` — research question, identification strategy
- Recent `stage_log.md` files — current pipeline state, what's been completed
- Decision records — key methodological choices already made

Combine with the pre-meeting context from Step 1 (topic, attendees, listen-for hints — held in conversation memory).

Generate structured meeting notes with the following sections:
- **Meeting Summary** (2-3 sentences)
- **Key Decisions** (with attribution and approximate timestamps)
- **Pipeline-Relevant Insights** (tagged `[Stage N]`)
- **Data Leads** (new data sources or corrections mentioned, with suggested routing)
- **Actionable Items** (tagged `[Stage N]`, with owner and deadline) — proposed by Claude, confirmed by the researcher in Step 5
- **Open Questions**
- **Discussion Notes** (organized by topic)

### Step 5: Researcher Review + Edit

Present the meeting notes and ask the researcher to review. The researcher can:
- Confirm, add, remove, or reclassify actionable items (with `[Stage N]` tags)
- Correct speaker attributions
- Add context the AI missed
- Reclassify items between sections
- Type "looks good" / "finalize" to proceed

Multiple rounds allowed — loop until the researcher is satisfied.

### Step 6: Finalize + Save

Incorporate all researcher comments into the meeting notes. Save the final meeting log using the template at `.claude/templates/meeting_log_template.md` to:

```
00_admin/meeting_logs/meeting_log_YYYY-MM-DD_HH-MM.md
```

Use the current date and time for the filename. The full transcript is included in a collapsed `<details>` block. Raw audio is retained in `00_admin/meeting_logs/raw/`.

Tell the researcher:
- Where the log was saved.
- That actionable items will be picked up by the execution-mode Principal at next startup and treated as researcher directives.
- That the log will be committed to git by the Principal at that time.

## Edge Cases

- **No `HF_TOKEN` set**: WhisperX cannot diarize. Offer to record the meeting (audio saved to `raw/`) for later processing via `/meeting <path>`.
- **Homebrew not installed**: Inform the researcher that ffmpeg is required and must be installed manually. If they have `ffmpeg` through another method, use that. If `ffmpeg` is unavailable, offer the file-input path (the researcher can record externally and provide the file) or the record-only fallback if sox is available.
- **Multiple meetings between pipeline sessions**: Each produces its own log file. The Principal processes all new logs at startup.
- **Diarization failure**: Degrade to an unsegmented transcript. Note `diarization_quality: poor` in session context. The researcher corrects attributions during Step 5.
- **Very long meeting (2+ hours)**: WhisperX is slow on CPU. Suggest switching to `medium` model via `meeting_config.md` for faster transcription.
- **Very long transcript (context window limits)**: For meetings exceeding ~3 hours, chunk the transcript by time blocks, process each chunk sequentially, then synthesize. The full stitched transcript is still saved in the `<details>` block.
- **urllib3 OpenSSL warning**: If using system Python 3.9.6 (which ships with LibreSSL 2.8.3), urllib3 v2 produces a `NotOpenSSLWarning`. This is cosmetic and does not affect functionality. Using a newer Python (e.g., Homebrew `python@3.12`) avoids the warning.
