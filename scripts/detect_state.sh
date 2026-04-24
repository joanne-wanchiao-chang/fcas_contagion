#!/usr/bin/env bash
# detect_state.sh — Detect project state and output structured key=value data.
# Run from the project root directory (no arguments).
set -u

# ---------------------------------------------------------------------------
# Stage-to-directory mapping (canonical)
# ---------------------------------------------------------------------------
STAGE_DIRS=(
  ""               # index 0 unused
  "00_admin"
  "01_literature"
  "02_data_raw"
  "03_data_clean"
  "04_data_profile"
  "05_domain_knowledge"
  "06_exploration"
  "07_reduced_form"
  "08_counterfactual_design"
  "09_model"
  "10_structural"
  "11_counterfactual"
  "12_paper"
)

STAGE_NAMES=(
  ""
  "Project Intake & Scoping"
  "Literature Review"
  "Data Source Validation"
  "Data Acquisition & Codebook"
  "Data Profiling"
  "Domain Knowledge Elicitation"
  "Data Exploration"
  "Reduced-Form Analysis"
  "Counterfactual Design"
  "Structural Model Design"
  "Structural Estimation"
  "Counterfactual Execution"
  "Paper Drafting"
)

NUM_STAGES=13

# Phase boundaries: stage ranges (inclusive)
# A: 1-3, B: 4-7, C: 8-12, D: 13
# Phase boundary stages (last stage in each phase): 3, 7, 12, 13

# ---------------------------------------------------------------------------
# Helper: map stage number to phase letter
# ---------------------------------------------------------------------------
stage_to_phase() {
  local s="$1"
  if [ "$s" -ge 1 ] && [ "$s" -le 3 ]; then
    echo "A"
  elif [ "$s" -ge 4 ] && [ "$s" -le 7 ]; then
    echo "B"
  elif [ "$s" -ge 8 ] && [ "$s" -le 12 ]; then
    echo "C"
  elif [ "$s" -eq 13 ]; then
    echo "D"
  else
    echo ""
  fi
}

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------
STATE="UNINITIALIZED"
PROJECT_TITLE=""
LAST_COMPLETED_STAGE=0
LAST_COMPLETED_NAME=""
CURRENT_PHASE=""
NEXT_STAGE=0
NEXT_STAGE_NAME=""
PENDING_PHASE_GATE=false
PENDING_PHASE_GATE_PHASE=""
PENDING_ESCALATION=false
PENDING_ESCALATION_COUNT=0
PENDING_RESEARCHER_INPUT=false
HAS_CHECKPOINT=false
PHASE_A_APPROVED=false
PHASE_B_APPROVED=false
PHASE_C_APPROVED=false
PHASE_D_APPROVED=false

# ---------------------------------------------------------------------------
# Helper: output all keys and exit
# ---------------------------------------------------------------------------
output_and_exit() {
  echo "STATE=${STATE}"
  echo "PROJECT_TITLE=${PROJECT_TITLE}"
  echo "LAST_COMPLETED_STAGE=${LAST_COMPLETED_STAGE}"
  echo "LAST_COMPLETED_NAME=${LAST_COMPLETED_NAME}"
  echo "CURRENT_PHASE=${CURRENT_PHASE}"
  echo "NEXT_STAGE=${NEXT_STAGE}"
  echo "NEXT_STAGE_NAME=${NEXT_STAGE_NAME}"
  echo "PENDING_PHASE_GATE=${PENDING_PHASE_GATE}"
  echo "PENDING_PHASE_GATE_PHASE=${PENDING_PHASE_GATE_PHASE}"
  echo "PENDING_ESCALATION=${PENDING_ESCALATION}"
  echo "PENDING_ESCALATION_COUNT=${PENDING_ESCALATION_COUNT}"
  echo "PENDING_RESEARCHER_INPUT=${PENDING_RESEARCHER_INPUT}"
  echo "HAS_CHECKPOINT=${HAS_CHECKPOINT}"
  echo "PHASE_A_APPROVED=${PHASE_A_APPROVED}"
  echo "PHASE_B_APPROVED=${PHASE_B_APPROVED}"
  echo "PHASE_C_APPROVED=${PHASE_C_APPROVED}"
  echo "PHASE_D_APPROVED=${PHASE_D_APPROVED}"
  exit 0
}

# ---------------------------------------------------------------------------
# 1. Check if project brief exists
# ---------------------------------------------------------------------------
if [ ! -f "00_admin/project_brief.md" ]; then
  output_and_exit
fi

# ---------------------------------------------------------------------------
# 2. Extract project title
# ---------------------------------------------------------------------------
PROJECT_TITLE=$(head -20 "00_admin/project_brief.md" 2>/dev/null \
  | grep -m1 '^# ' \
  | sed 's/^# //' ) || true
PROJECT_TITLE="${PROJECT_TITLE:-}"

# ---------------------------------------------------------------------------
# 3-4. Check stage_log.md files and determine completion
# ---------------------------------------------------------------------------
declare -a stage_has_log
declare -a stage_complete

for i in $(seq 1 $NUM_STAGES); do
  stage_has_log[$i]=false
  stage_complete[$i]=false
done

# Check which stages have a stage_log.md
for i in $(seq 1 $NUM_STAGES); do
  log_file="${STAGE_DIRS[$i]}/stage_log.md"
  if [ -f "$log_file" ]; then
    stage_has_log[$i]=true
  fi
done

# Count how many stage logs exist
any_log=false
for i in $(seq 1 $NUM_STAGES); do
  if [ "${stage_has_log[$i]}" = true ]; then
    any_log=true
    break
  fi
done

if [ "$any_log" = false ]; then
  STATE="BRIEF_EXISTS_NO_STAGES"
  output_and_exit
fi

# Pass 1: Check each stage_log.md for completion markers
for i in $(seq 1 $NUM_STAGES); do
  if [ "${stage_has_log[$i]}" = true ]; then
    log_file="${STAGE_DIRS[$i]}/stage_log.md"
    match=$(head -50 "$log_file" 2>/dev/null \
      | grep -i -E 'status.*complete|stage.*complete|deliverables.*finalized|handed.*off.*principal|stage.*finished' \
      ) || true
    if [ -n "$match" ]; then
      stage_complete[$i]=true
    fi
  fi
done

# Pass 2: Downstream inference — if a later stage has a log, earlier stages
# without a Pass 1 match are inferred complete.
latest_with_log=0
for i in $(seq 1 $NUM_STAGES); do
  if [ "${stage_has_log[$i]}" = true ]; then
    latest_with_log=$i
  fi
done

for i in $(seq 1 $NUM_STAGES); do
  if [ "$i" -lt "$latest_with_log" ] && [ "${stage_complete[$i]}" = false ]; then
    # A later stage has a log, so infer this stage is complete
    stage_complete[$i]=true
  fi
done

# ---------------------------------------------------------------------------
# 5. Determine STATE
# ---------------------------------------------------------------------------
if [ "${stage_complete[$NUM_STAGES]}" = true ]; then
  STATE="COMPLETE"
else
  STATE="IN_PROGRESS"
fi

# ---------------------------------------------------------------------------
# 6. Find last completed stage (walk in reverse)
# ---------------------------------------------------------------------------
for i in $(seq $NUM_STAGES -1 1); do
  if [ "${stage_complete[$i]}" = true ]; then
    LAST_COMPLETED_STAGE=$i
    LAST_COMPLETED_NAME="${STAGE_NAMES[$i]}"
    break
  fi
done

# ---------------------------------------------------------------------------
# 7. Next stage
# ---------------------------------------------------------------------------
if [ "$LAST_COMPLETED_STAGE" -lt "$NUM_STAGES" ]; then
  NEXT_STAGE=$((LAST_COMPLETED_STAGE + 1))
  NEXT_STAGE_NAME="${STAGE_NAMES[$NEXT_STAGE]}"
fi

# ---------------------------------------------------------------------------
# 8. Current phase (from next stage, or last completed if project is done)
# ---------------------------------------------------------------------------
if [ "$NEXT_STAGE" -gt 0 ]; then
  CURRENT_PHASE=$(stage_to_phase "$NEXT_STAGE")
elif [ "$STATE" = "COMPLETE" ]; then
  CURRENT_PHASE="D"
fi

# ---------------------------------------------------------------------------
# 9. Phase gate approval via git tags
# ---------------------------------------------------------------------------
git_available=false
if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
  git_available=true
fi

if [ "$git_available" = true ]; then
  git tag -l "phase-a-approved" 2>/dev/null | grep -q "phase-a-approved" && PHASE_A_APPROVED=true
  git tag -l "phase-b-approved" 2>/dev/null | grep -q "phase-b-approved" && PHASE_B_APPROVED=true
  git tag -l "phase-c-approved" 2>/dev/null | grep -q "phase-c-approved" && PHASE_C_APPROVED=true
  git tag -l "phase-d-approved" 2>/dev/null | grep -q "phase-d-approved" && PHASE_D_APPROVED=true
fi

# Phase gate is pending if last completed stage is a phase boundary AND the
# corresponding tag does not exist.
# Boundaries: 3→A, 7→B, 12→C, 13→D
case "$LAST_COMPLETED_STAGE" in
  3)
    if [ "$PHASE_A_APPROVED" = false ]; then
      PENDING_PHASE_GATE=true
      PENDING_PHASE_GATE_PHASE="A"
    fi
    ;;
  7)
    if [ "$PHASE_B_APPROVED" = false ]; then
      PENDING_PHASE_GATE=true
      PENDING_PHASE_GATE_PHASE="B"
    fi
    ;;
  12)
    if [ "$PHASE_C_APPROVED" = false ]; then
      PENDING_PHASE_GATE=true
      PENDING_PHASE_GATE_PHASE="C"
    fi
    ;;
  13)
    if [ "$PHASE_D_APPROVED" = false ]; then
      PENDING_PHASE_GATE=true
      PENDING_PHASE_GATE_PHASE="D"
    fi
    ;;
esac

# ---------------------------------------------------------------------------
# 10. Pending escalations
# ---------------------------------------------------------------------------
if [ -d "00_admin/status_reports" ]; then
  esc_count=$(find "00_admin/status_reports" -maxdepth 1 -name 'escalation_pending_*.md' 2>/dev/null | wc -l) || true
  PENDING_ESCALATION_COUNT="${esc_count:-0}"
  # Trim whitespace
  PENDING_ESCALATION_COUNT=$(echo "$PENDING_ESCALATION_COUNT" | tr -d '[:space:]')
  if [ "$PENDING_ESCALATION_COUNT" -gt 0 ] 2>/dev/null; then
    PENDING_ESCALATION=true
  fi
fi

# ---------------------------------------------------------------------------
# 11. Pending researcher input
# ---------------------------------------------------------------------------
if [ -d "00_admin/researcher_inputs" ]; then
  # Find the most recent stage_log.md modification time
  latest_log_time=0
  for i in $(seq 1 $NUM_STAGES); do
    log_file="${STAGE_DIRS[$i]}/stage_log.md"
    if [ -f "$log_file" ]; then
      mod_time=$(stat -c '%Y' "$log_file" 2>/dev/null) || true
      if [ -n "$mod_time" ] && [ "$mod_time" -gt "$latest_log_time" ] 2>/dev/null; then
        latest_log_time=$mod_time
      fi
    fi
  done

  # Check if any file in researcher_inputs/ is newer
  if [ "$latest_log_time" -gt 0 ] 2>/dev/null; then
    newer_count=$(find "00_admin/researcher_inputs" -maxdepth 1 -type f -newer "$(
      # Find the actual file with that timestamp
      newest_log=""
      for i in $(seq 1 $NUM_STAGES); do
        lf="${STAGE_DIRS[$i]}/stage_log.md"
        if [ -f "$lf" ]; then
          mt=$(stat -c '%Y' "$lf" 2>/dev/null) || true
          if [ "${mt:-0}" = "$latest_log_time" ]; then
            newest_log="$lf"
          fi
        fi
      done
      echo "$newest_log"
    )" 2>/dev/null | wc -l) || true
    newer_count=$(echo "$newer_count" | tr -d '[:space:]')
    if [ "${newer_count:-0}" -gt 0 ] 2>/dev/null; then
      PENDING_RESEARCHER_INPUT=true
    fi
  else
    # No stage logs but researcher_inputs has files → consider it pending
    ri_count=$(find "00_admin/researcher_inputs" -maxdepth 1 -type f 2>/dev/null | wc -l) || true
    ri_count=$(echo "$ri_count" | tr -d '[:space:]')
    if [ "${ri_count:-0}" -gt 0 ] 2>/dev/null; then
      PENDING_RESEARCHER_INPUT=true
    fi
  fi
fi

# ---------------------------------------------------------------------------
# 12. Checkpoint
# ---------------------------------------------------------------------------
if [ -f "00_admin/checkpoints/latest_checkpoint.md" ]; then
  HAS_CHECKPOINT=true
fi

# ---------------------------------------------------------------------------
# Output
# ---------------------------------------------------------------------------
output_and_exit
