# logs

## Identity

This is the **logging directory** for agent interaction logs and verification reports. It is not a pipeline stage.

**Owner**: All agents may write here; the Principal manages the directory.

## Purpose

Stores detailed agent interaction logs, verification reports, and debugging artifacts. This directory is **append-only** — existing log files are not modified after creation, only new entries are added.

## Contents

- Agent interaction logs (detailed records of sub-agent conversations and outputs)
- Verification reports (full verifier/criticizer outputs when retained for reference)
- Debugging artifacts (diagnostic information from escalations or non-convergence events)

## File Conventions

- Files are append-only — do not modify existing log entries
- Use descriptive filenames with stage and date context (e.g., `stage_8_verification_2025-02-15.md`)
- This directory may grow large; it is excluded from git tracking (see `.gitignore`)

## Note

Stage-specific logs (`stage_log.md` and `stage_log_archive.md`) live in their respective stage directories, not here. This directory is for cross-cutting logs and detailed agent outputs that don't belong in a specific stage folder.
