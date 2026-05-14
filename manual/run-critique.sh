#!/usr/bin/env bash
# run-critique.sh
# Run zero-context claude critique agents on all step-2.critique prompts.
# Iterates until all result files are present and error-free.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPTS_DIR="$SCRIPT_DIR/step-2.critique/prompts"
RESULTS_DIR="$SCRIPT_DIR/step-2.critique"
CONCURRENT="${1:-5}"

extract_json() {
  node --input-type=module -e "
import {createInterface} from 'readline';
let text = '';
const rl = createInterface({input: process.stdin});
rl.on('line', l => text += l + '\n');
rl.on('close', () => {
  text = text.replace(/\`\`\`(?:json)?\n?/g, '').replace(/\`\`\`/g, '');
  // accept array or object
  const m = text.match(/(\[[\s\S]*\]|\{[\s\S]*\})/);
  if (m) {
    try { JSON.parse(m[0]); process.stdout.write(m[0]); } catch {}
  }
});
"
}

process_batch() {
  local batch="$1"
  local prompt="$PROMPTS_DIR/${batch}.txt"
  local result="$RESULTS_DIR/${batch}.critique"

  local output
  output=$(claude --print --no-session-persistence --tools "" < "$prompt" 2>&1)
  local status=$?

  local json
  json=$(echo "$output" | extract_json)

  if [[ -n "$json" ]]; then
    echo "$json" > "$result"
    echo "  OK: $batch"
  else
    local msg
    msg=$(echo "$output" | head -1 | tr '"' "'" | tr '\n' ' ')
    printf '{"_error": "%s (exit %d)"}\n' "$msg" "$status" > "$result"
    echo "  ERR: $batch | $msg"
  fi
}

export -f extract_json process_batch
export PROMPTS_DIR RESULTS_DIR

pass=0
while true; do
  mapfile -t missing < <(
    for f in "$PROMPTS_DIR"/*.txt; do
      batch=$(basename "$f" .txt)
      result="$RESULTS_DIR/${batch}.critique"
      if [[ ! -f "$result" ]] || grep -q '"_error"' "$result" 2>/dev/null; then
        echo "$batch"
      fi
    done | sort
  )

  if [[ ${#missing[@]} -eq 0 ]]; then
    total=$(ls "$RESULTS_DIR"/*.critique 2>/dev/null | wc -l)
    echo "All $total critique results present with no errors. Done."
    break
  fi

  pass=$((pass + 1))
  echo "Pass $pass: ${#missing[@]} missing/errored — running $CONCURRENT at a time..."

  local_pids=()
  for batch in "${missing[@]}"; do
    process_batch "$batch" &
    local_pids+=($!)

    if [[ ${#local_pids[@]} -ge $CONCURRENT ]]; then
      wait "${local_pids[0]}" || true
      local_pids=("${local_pids[@]:1}")
    fi
  done

  for pid in "${local_pids[@]}"; do
    wait "$pid" || true
  done

  echo "Pass $pass done. Rechecking..."
done
