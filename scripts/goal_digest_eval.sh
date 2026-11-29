#!/usr/bin/env bash
# Runs the live check of a goal agent's month digests (ADR 0170) on one
# model and prints, per case and arm, how many samples met each check.
# The digests themselves are in the JSON it writes: read them — the checks
# are keyword tests, and a sampled model's wording is judged by reading.
#
# Usage:
#   scripts/goal_digest_eval.sh <model> [provider_type] [samples]
#
#   GOAL_DIGEST_EVAL_API_KEY=... scripts/goal_digest_eval.sh glm-5.3
#   GOAL_DIGEST_EVAL_API_KEY=... scripts/goal_digest_eval.sh mistral-large-4-0 mistral
#
# Reads the key from GOAL_DIGEST_EVAL_API_KEY. GOAL_DIGEST_EVAL_CASES
# (comma-separated) and GOAL_DIGEST_EVAL_BASE_URL pass through to the test.
set -uo pipefail

MODEL="${1:?model id, e.g. glm-5.3}"
PROVIDER_TYPE="${2:-melious}"
SAMPLES="${3:-3}"
case "$SAMPLES" in (*[!0-9]*|0|'') echo "samples must be a positive integer, got '$SAMPLES'" >&2; exit 2;; esac
if [[ -z "${GOAL_DIGEST_EVAL_API_KEY:-}" ]]; then
  echo "Set GOAL_DIGEST_EVAL_API_KEY." >&2
  exit 2
fi

# mktemp, not the timestamp alone: two runs of one model started in the same
# second must not write over each other.
mkdir -p eval_artifacts
OUT_DIR="$(mktemp -d "eval_artifacts/goal_digest_$(date +%Y%m%d-%H%M%S)_${MODEL//[^A-Za-z0-9._-]/_}_XXXX")" || {
  echo "Could not create a run directory under eval_artifacts/." >&2
  exit 1
}

LOTTI_GOAL_DIGEST_EVAL_LIVE=1 \
GOAL_DIGEST_EVAL_MODEL="$MODEL" \
GOAL_DIGEST_EVAL_PROVIDER_TYPE="$PROVIDER_TYPE" \
GOAL_DIGEST_EVAL_SAMPLES="$SAMPLES" \
GOAL_DIGEST_EVAL_JSON="$OUT_DIR/digests.json" \
fvm flutter test \
  test/features/goals/service/goal_observation_digest_eval_live_test.dart \
  --tags eval-live > "$OUT_DIR/run.log" 2>&1
TEST_STATUS=$?

if [[ ! -f "$OUT_DIR/digests.json" ]]; then
  echo "No digests written; see $OUT_DIR/run.log" >&2
  exit 1
fi

python3 - "$OUT_DIR/digests.json" <<'PY'
import collections
import json
import sys

data = json.load(open(sys.argv[1]))
met = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0]))
for run in data['runs']:
    for check, ok in run['verdict'].items():
        cell = met[(run['case'], run['arm'])][check]
        cell[0] += bool(ok)
        cell[1] += 1
print(f"{data['model']} ({data['provider']}): "
      f"{data['failedCalls']} of {data['calls']} calls returned nothing")
for (case, arm), checks in met.items():
    print(f'  {case} / {arm}')
    for check, (ok, total) in checks.items():
        print(f'    {check}: {ok}/{total}')
PY

echo "Digests: $OUT_DIR/digests.json"
exit "$TEST_STATUS"
