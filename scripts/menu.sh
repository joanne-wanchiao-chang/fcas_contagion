#!/usr/bin/env bash
# menu.sh — Interactive menu wrapper for the research pipeline
#
# Three-tier fallback system:
#   Tier 1: gum (first attempt)
#   Tier 2: gum (retry after 0.3s delay)
#   Tier 3a: plain-text mode (if stdin is a TTY)
#   Tier 3b: structured fallback output (non-interactive caller parses it)
#
# Usage:
#   scripts/menu.sh select [--header "text"] [--recommended N] "Option 1" "Option 2" ...
#   scripts/menu.sh multi  [--header "text"] "Item 1" "Item 2" ...
#   scripts/menu.sh input  [--header "text"] [--placeholder "text"]
#   scripts/menu.sh write  [--header "text"] [--placeholder "text"]
#
# Output format (stdout):
#   select:  SELECTION=<label>\nINDEX=<N>  (+ CUSTOM=<text> if "Other" selected)
#   multi:   SELECTIONS=<a>|<b>\nINDICES=<N>,<M>
#   input:   TEXT=<text>
#   write:   TEXT=<text>
#
# Falls back to plain-text mode when gum is not installed or terminal is
# non-interactive. Emits structured fallback when no interactive input is
# possible.

set -u

# ---------------------------------------------------------------------------
# Detect capabilities (two separate flags)
# ---------------------------------------------------------------------------
has_gum=false
if command -v gum &>/dev/null && [ -n "${TERM:-}" ]; then
  has_gum=true
fi

stdin_is_tty=false
if [ -t 0 ]; then
  stdin_is_tty=true
fi

# ---------------------------------------------------------------------------
# Helper: try_gum — run a gum command with one retry (0.3s delay)
# Returns 0 on success, non-zero on failure. Captures stdout in $TRY_GUM_OUT.
# ---------------------------------------------------------------------------
TRY_GUM_OUT=""
try_gum() {
  TRY_GUM_OUT=""
  # First attempt
  if TRY_GUM_OUT=$("$@" </dev/tty 2>/dev/null); then
    return 0
  fi
  # Retry after 0.3s
  sleep 0.3
  if TRY_GUM_OUT=$("$@" </dev/tty 2>/dev/null); then
    return 0
  fi
  TRY_GUM_OUT=""
  return 1
}

# ---------------------------------------------------------------------------
# Parse mode
# ---------------------------------------------------------------------------
if [ $# -lt 1 ]; then
  echo "Error: mode required (select, multi, input, write)" >&2
  exit 1
fi

mode="$1"; shift

case "$mode" in
  select|multi|input|write) ;;
  *)
    echo "Error: unknown mode '$mode'. Expected: select, multi, input, write" >&2
    exit 1
    ;;
esac

# ---------------------------------------------------------------------------
# Parse flags
# ---------------------------------------------------------------------------
header=""
recommended=0
placeholder=""
options=()

while [ $# -gt 0 ]; do
  case "$1" in
    --header)
      header="$2"; shift 2 ;;
    --recommended)
      recommended="$2"; shift 2 ;;
    --placeholder)
      placeholder="$2"; shift 2 ;;
    --)
      shift; options+=("$@"); break ;;
    *)
      options+=("$1"); shift ;;
  esac
done

# ---------------------------------------------------------------------------
# Validate
# ---------------------------------------------------------------------------
if [[ "$mode" == "select" || "$mode" == "multi" ]] && [ ${#options[@]} -eq 0 ]; then
  echo "Error: no options provided for '$mode' mode" >&2
  exit 1
fi

# Clamp --recommended to valid range (ignore if out of bounds)
if [ "$recommended" -gt 0 ] 2>/dev/null; then
  if [ "$recommended" -gt "${#options[@]}" ]; then
    recommended=0
  fi
else
  recommended=0
fi

# ---------------------------------------------------------------------------
# Emit helpers
# ---------------------------------------------------------------------------
emit_select_result() {
  local selected="$1"
  local idx=0
  local i
  for i in "${!options[@]}"; do
    if [ "${options[$i]}" = "$selected" ]; then
      idx=$((i + 1))
      break
    fi
  done
  echo "SELECTION=$selected"
  echo "INDEX=$idx"
  # Auto-detect "Other" selection
  if echo "$selected" | grep -qi '^other'; then
    local custom
    custom=$(prompt_other) || {
      echo "CUSTOM="
      return 0
    }
    echo "CUSTOM=$custom"
  fi
}

emit_multi_result() {
  local selected_raw="$1"
  local selections=""
  local indices=""
  local first=true
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    local i
    for i in "${!options[@]}"; do
      if [ "${options[$i]}" = "$line" ]; then
        if $first; then
          selections="$line"
          indices="$((i + 1))"
          first=false
        else
          selections="${selections}|${line}"
          indices="${indices},$((i + 1))"
        fi
        break
      fi
    done
  done <<< "$selected_raw"
  echo "SELECTIONS=$selections"
  echo "INDICES=$indices"
}

# ---------------------------------------------------------------------------
# Fallback emit functions (Tier 3b — non-interactive structured output)
# ---------------------------------------------------------------------------
emit_select_fallback() {
  echo "FALLBACK=true"
  echo "MODE=select"
  echo "HEADER=$header"
  echo "OPTION_COUNT=${#options[@]}"
  local i
  for i in "${!options[@]}"; do
    echo "OPTION_$((i + 1))=${options[$i]}"
  done
  if [ "$recommended" -gt 0 ]; then
    echo "RECOMMENDED=$recommended"
  fi
}
emit_multi_fallback() {
  echo "FALLBACK=true"
  echo "MODE=multi"
  echo "HEADER=$header"
  echo "OPTION_COUNT=${#options[@]}"
  local i
  for i in "${!options[@]}"; do
    echo "OPTION_$((i + 1))=${options[$i]}"
  done
}
emit_input_fallback() {
  echo "FALLBACK=true"
  echo "MODE=input"
  echo "HEADER=$header"
  echo "PLACEHOLDER=$placeholder"
}
emit_write_fallback() {
  echo "FALLBACK=true"
  echo "MODE=write"
  echo "HEADER=$header"
  echo "PLACEHOLDER=$placeholder"
}

# ---------------------------------------------------------------------------
# Helper: prompt for "Other" custom text (three-tier)
# ---------------------------------------------------------------------------
prompt_other() {
  # Tier 1+2: try gum
  if $has_gum; then
    if try_gum gum write --header "Provide your direction:" --char-limit 0; then
      echo "$TRY_GUM_OUT"
      return 0
    fi
  fi
  # Tier 3a: text mode if stdin is TTY
  if $stdin_is_tty; then
    echo "Provide your direction:" >&2
    local custom_text
    IFS= read -r custom_text
    echo "$custom_text"
    return 0
  fi
  # Tier 3b: no interactive input possible
  return 1
}

# ---------------------------------------------------------------------------
# SELECT mode
# ---------------------------------------------------------------------------
do_select() {
  # Tier 1+2: try gum
  if $has_gum; then
    local gum_args=()
    if [ -n "$header" ]; then
      gum_args+=(--header "$header")
    fi
    if [ "$recommended" -gt 0 ]; then
      local rec_text="${options[$((recommended - 1))]}"
      gum_args+=(--selected "$rec_text")
    fi
    if try_gum gum choose "${gum_args[@]}" -- "${options[@]}"; then
      emit_select_result "$TRY_GUM_OUT"
      return
    fi
  fi

  # Tier 3a: plain-text mode if stdin is TTY
  if $stdin_is_tty; then
    if [ -n "$header" ]; then
      echo -e "$header" >&2
      echo "" >&2
    fi
    echo "Options:" >&2
    local i
    for i in "${!options[@]}"; do
      echo "  $((i + 1)). ${options[$i]}" >&2
    done
    echo "" >&2

    local default_hint=""
    if [ "$recommended" -gt 0 ]; then
      default_hint=" [default: $recommended]"
    fi
    echo -n "Your choice (1-${#options[@]})${default_hint}: " >&2

    local choice
    IFS= read -r choice

    # Handle empty input with a recommended default
    if [ -z "$choice" ] && [ "$recommended" -gt 0 ]; then
      choice="$recommended"
    fi

    # Validate numeric input
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#options[@]}" ]; then
      echo "Error: invalid selection '$choice'" >&2
      exit 1
    fi

    local selected="${options[$((choice - 1))]}"
    emit_select_result "$selected"
    return
  fi

  # Tier 3b: structured fallback
  emit_select_fallback
}

# ---------------------------------------------------------------------------
# MULTI mode
# ---------------------------------------------------------------------------
do_multi() {
  # Tier 1+2: try gum
  if $has_gum; then
    local gum_args=(--no-limit)
    if [ -n "$header" ]; then
      gum_args+=(--header "$header")
    fi
    if try_gum gum choose "${gum_args[@]}" -- "${options[@]}"; then
      emit_multi_result "$TRY_GUM_OUT"
      return
    fi
  fi

  # Tier 3a: plain-text mode if stdin is TTY
  if $stdin_is_tty; then
    if [ -n "$header" ]; then
      echo -e "$header" >&2
      echo "" >&2
    fi
    echo "Options (enter comma-separated numbers):" >&2
    local i
    for i in "${!options[@]}"; do
      echo "  $((i + 1)). ${options[$i]}" >&2
    done
    echo "" >&2
    echo -n "Your choices: " >&2

    local choices_str
    IFS= read -r choices_str

    # Parse comma-separated numbers into newline-separated option labels
    local selected_raw=""
    local first=true
    IFS=',' read -ra nums <<< "$choices_str"
    for num in "${nums[@]}"; do
      num=$(echo "$num" | tr -d ' ')
      if ! [[ "$num" =~ ^[0-9]+$ ]] || [ "$num" -lt 1 ] || [ "$num" -gt "${#options[@]}" ]; then
        echo "Error: invalid selection '$num'" >&2
        exit 1
      fi
      if $first; then
        selected_raw="${options[$((num - 1))]}"
        first=false
      else
        selected_raw="${selected_raw}"$'\n'"${options[$((num - 1))]}"
      fi
    done

    emit_multi_result "$selected_raw"
    return
  fi

  # Tier 3b: structured fallback
  emit_multi_fallback
}

# ---------------------------------------------------------------------------
# INPUT mode
# ---------------------------------------------------------------------------
do_input() {
  # Tier 1+2: try gum
  if $has_gum; then
    local gum_args=()
    if [ -n "$header" ]; then
      gum_args+=(--header "$header")
    fi
    if [ -n "$placeholder" ]; then
      gum_args+=(--placeholder "$placeholder")
    fi
    if try_gum gum input "${gum_args[@]}"; then
      echo "TEXT=$TRY_GUM_OUT"
      return
    fi
  fi

  # Tier 3a: plain-text mode if stdin is TTY
  if $stdin_is_tty; then
    if [ -n "$header" ]; then
      echo -e "$header" >&2
    fi
    if [ -n "$placeholder" ]; then
      echo "  ($placeholder)" >&2
    fi
    echo -n "> " >&2
    local text
    IFS= read -r text
    echo "TEXT=$text"
    return
  fi

  # Tier 3b: structured fallback
  emit_input_fallback
}

# ---------------------------------------------------------------------------
# WRITE mode
# ---------------------------------------------------------------------------
do_write() {
  # Tier 1+2: try gum
  if $has_gum; then
    local gum_args=(--char-limit 0)
    if [ -n "$header" ]; then
      gum_args+=(--header "$header")
    fi
    if [ -n "$placeholder" ]; then
      gum_args+=(--placeholder "$placeholder")
    fi
    if try_gum gum write "${gum_args[@]}"; then
      echo "TEXT=$TRY_GUM_OUT"
      return
    fi
  fi

  # Tier 3a: plain-text mode if stdin is TTY
  if $stdin_is_tty; then
    if [ -n "$header" ]; then
      echo -e "$header" >&2
    fi
    if [ -n "$placeholder" ]; then
      echo "  ($placeholder)" >&2
    fi
    echo "Enter text (end with Ctrl+D on a blank line):" >&2
    local text
    text=$(cat)
    echo "TEXT=$text"
    return
  fi

  # Tier 3b: structured fallback
  emit_write_fallback
}

# ---------------------------------------------------------------------------
# Dispatch
# ---------------------------------------------------------------------------
case "$mode" in
  select) do_select ;;
  multi)  do_multi ;;
  input)  do_input ;;
  write)  do_write ;;
esac
