#!/usr/bin/env bash
# Runs the live check of the agent log summary over a long-running log on one
# model and prints, fold by fold, whether the summarizer took the fold, how
# many sections are frozen, how long the summary a wake is shown is beside
# all of it, and how many of the planted decisions it holds and shows.
#
# Usage:
#   scripts/agent_log_summary_eval.sh <model> [provider_type] [folds]
#
#   AGENT_SUMMARY_EVAL_API_KEY=... scripts/agent_log_summary_eval.sh glm-5.3
#   AGENT_SUMMARY_EVAL_API_KEY=... scripts/agent_log_summary_eval.sh mistral-large-4-0 mistral
#
# Reads the key from AGENT_SUMMARY_EVAL_API_KEY. AGENT_SUMMARY_EVAL_MAX_TOKENS
# overrides the summarizer's completion cap.
set -uo pipefail

MODEL="${1:?model id, e.g. glm-5.3}"
PROVIDER_TYPE="${2:-melious}"
FOLDS="${3:-12}"
case "$FOLDS" in (*[!0-9]*|0|'') echo "folds must be a positive integer, got '$FOLDS'" >&2; exit 2;; esac
if [[ -z "${AGENT_SUMMARY_EVAL_API_KEY:-}" ]]; then
  echo "Set AGENT_SUMMARY_EVAL_API_KEY." >&2
  exit 2
fi

# mktemp, not the timestamp alone: two runs of one model started in the same
# second — at different caps, say — must not write over each other.
mkdir -p eval_artifacts
OUT_DIR="$(mktemp -d "eval_artifacts/agent_summary_$(date +%Y%m%d-%H%M%S)_${MODEL//[^A-Za-z0-9._-]/_}_XXXX")" || {
  echo "Could not create a run directory under eval_artifacts/." >&2
  exit 1
}

LOTTI_AGENT_SUMMARY_EVAL_LIVE=1 \
AGENT_SUMMARY_EVAL_MODEL="$MODEL" \
AGENT_SUMMARY_EVAL_PROVIDER_TYPE="$PROVIDER_TYPE" \
AGENT_SUMMARY_EVAL_FOLDS="$FOLDS" \
AGENT_SUMMARY_EVAL_JSON="$OUT_DIR/folds.json" \
fvm flutter test \
  test/features/agents/service/agent_log_summarizer_eval_live_test.dart \
  --tags eval-live > "$OUT_DIR/run.log" 2>&1
TEST_STATUS=$?

if [[ ! -f "$OUT_DIR/folds.json" ]]; then
  echo "No folds written; see $OUT_DIR/run.log" >&2
  exit 1
fi

python3 - "$OUT_DIR/folds.json" <<'PY'
import json
import sys

data = json.load(open(sys.argv[1]))
print(f"{data['model']} ({data['provider']}), completion cap "
      f"{data['maxSummaryTokens']}")
for row in data['folds']:
    state = f"REFUSED ({row['refused']})" if 'refused' in row else 'ok'
    total = 10 * (row['fold'] + 1)
    print(f"  fold {row['fold']:2d} {state:<44s} "
          f"{row['frozenSections']} frozen, shown {row['shownWords']:5d}w of "
          f"{row['storedWords']:5d}w; decisions held {sum(row['keptPerFold'])}"
          f"/{total}, shown {sum(row['shownPerFold'])}/{total}")
PY

echo "Folds: $OUT_DIR/folds.json"
exit "$TEST_STATUS"
