#!/usr/bin/env bash
# check_upstream.sh — Check for upstream pipeline updates with dynamic branch resolution.
#
# Usage: scripts/check_upstream.sh [--interval-hours N]
#
# Outputs key=value pairs to stdout:
#   UPDATE_AVAILABLE=true|false|inconclusive
#   UPDATE_COUNT=<number or 0>
#   UPDATE_SUMMARIES=<newline-separated one-line commit summaries, or empty>
#   SKIPPED=true|false
#   SKIP_REASON=<disabled|no_brief|no_remote|interval_not_elapsed|empty>
#
# Never exits non-zero.

set -u

# ---------------------------------------------------------------------------
# Resolve project root (parent of scripts/)
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# ---------------------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------------------
output_skipped() {
  echo "UPDATE_AVAILABLE=false"
  echo "UPDATE_COUNT=0"
  echo "UPDATE_SUMMARIES="
  echo "SKIPPED=true"
  echo "SKIP_REASON=$1"
}

output_inconclusive() {
  echo "UPDATE_AVAILABLE=inconclusive"
  echo "UPDATE_COUNT=0"
  echo "UPDATE_SUMMARIES="
  echo "SKIPPED=false"
  echo "SKIP_REASON="
}

# ---------------------------------------------------------------------------
# 1. Parse --interval-hours or read from principal_role.md
# ---------------------------------------------------------------------------
INTERVAL_HOURS=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --interval-hours)
      if [[ -n "${2:-}" ]]; then
        INTERVAL_HOURS="$2"
        shift 2
      else
        shift
      fi
      ;;
    *)
      shift
      ;;
  esac
done

if [[ -z "$INTERVAL_HOURS" ]]; then
  INTERVAL_HOURS=$(grep -m1 'pipeline_update_check_interval_hours:' \
    "$PROJECT_ROOT/00_admin/principal/principal_role.md" 2>/dev/null \
    | sed 's/.*: *//' | tr -d ' ')
fi

# Validate: must be an integer (possibly negative). Default to 6 if not.
if [[ -z "$INTERVAL_HOURS" ]] || ! [[ "$INTERVAL_HOURS" =~ ^-?[0-9]+$ ]]; then
  INTERVAL_HOURS=6
fi

# If -1, upstream checks are disabled.
if [[ "$INTERVAL_HOURS" -eq -1 ]]; then
  output_skipped "disabled"
  exit 0
fi

# ---------------------------------------------------------------------------
# 2. Check for project_brief.md
# ---------------------------------------------------------------------------
if [[ ! -f "$PROJECT_ROOT/00_admin/project_brief.md" ]]; then
  output_skipped "no_brief"
  exit 0
fi

# ---------------------------------------------------------------------------
# 3. Check for pipeline remote
# ---------------------------------------------------------------------------
if ! (cd "$PROJECT_ROOT" && git remote 2>/dev/null | grep -q '^pipeline$'); then
  output_skipped "no_remote"
  exit 0
fi

# ---------------------------------------------------------------------------
# 4. Check interval elapsed
# ---------------------------------------------------------------------------
TIMESTAMP_FILE="$PROJECT_ROOT/00_admin/.pipeline_update_check"

if [[ -f "$TIMESTAMP_FILE" ]]; then
  last_check=$(cat "$TIMESTAMP_FILE" 2>/dev/null | tr -d '[:space:]')
  if [[ -n "$last_check" ]]; then
    # Convert last check timestamp to epoch seconds
    last_epoch=$(date -d "$last_check" +%s 2>/dev/null || echo "")
    if [[ -n "$last_epoch" ]]; then
      now_epoch=$(date +%s)
      elapsed_hours=$(( (now_epoch - last_epoch) / 3600 ))
      if [[ "$elapsed_hours" -lt "$INTERVAL_HOURS" ]]; then
        output_skipped "interval_not_elapsed"
        exit 0
      fi
    fi
  fi
fi

# ---------------------------------------------------------------------------
# 5. Fetch from pipeline remote
# ---------------------------------------------------------------------------
fetch_output=$(cd "$PROJECT_ROOT" && timeout 5 git fetch pipeline --quiet 2>&1)
fetch_status=$?

if [[ $fetch_status -ne 0 ]]; then
  output_inconclusive
  exit 0
fi

# ---------------------------------------------------------------------------
# 6. Update timestamp on successful fetch
# ---------------------------------------------------------------------------
date -u +"%Y-%m-%dT%H:%M:%SZ" > "$TIMESTAMP_FILE" 2>/dev/null

# ---------------------------------------------------------------------------
# 7. Branch resolution
# ---------------------------------------------------------------------------
PIPELINE_BRANCH=""

for branch in main master; do
  if (cd "$PROJECT_ROOT" && git show-ref --verify --quiet "refs/remotes/pipeline/$branch" 2>/dev/null); then
    PIPELINE_BRANCH="$branch"
    break
  fi
done

if [[ -z "$PIPELINE_BRANCH" ]]; then
  # List refs under refs/remotes/pipeline/ and take first (excluding HEAD)
  PIPELINE_BRANCH=$(cd "$PROJECT_ROOT" && git for-each-ref --format='%(refname:lstrip=3)' refs/remotes/pipeline/ 2>/dev/null \
    | grep -v '^HEAD$' \
    | head -n1)
fi

if [[ -z "$PIPELINE_BRANCH" ]]; then
  output_inconclusive
  exit 0
fi

# ---------------------------------------------------------------------------
# 8. Compare HEAD to pipeline/<branch>
# ---------------------------------------------------------------------------
log_output=$(cd "$PROJECT_ROOT" && git log "HEAD..pipeline/$PIPELINE_BRANCH" --oneline 2>&1)
log_status=$?

if [[ $log_status -ne 0 ]]; then
  output_inconclusive
  exit 0
fi

if [[ -z "$log_output" ]]; then
  echo "UPDATE_AVAILABLE=false"
  echo "UPDATE_COUNT=0"
  echo "UPDATE_SUMMARIES="
  echo "SKIPPED=false"
  echo "SKIP_REASON="
else
  update_count=$(echo "$log_output" | wc -l | tr -d ' ')
  echo "UPDATE_AVAILABLE=true"
  echo "UPDATE_COUNT=$update_count"
  echo "UPDATE_SUMMARIES=$log_output"
  echo "SKIPPED=false"
  echo "SKIP_REASON="
fi

exit 0
