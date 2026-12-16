#!/usr/bin/env bash
# Wait until this workflow run lists an artifact by name.
#
# Usage: wait-for-run-artifact.sh <artifact-name>
#
# Environment: GH_TOKEN, GITHUB_REPOSITORY and GITHUB_RUN_ID (all set by the
# workflow), plus optional WAIT_ATTEMPTS (default 60) and WAIT_SECONDS
# (default 5) for the polling budget.
#
# actions/deploy-pages looks its artifact up in the run's artifact listing the
# moment it starts, and that listing lags the upload: a 195 MB Pages artifact
# finalized at 09:54:25.03 was not listed at 09:54:25.80, so deploy-pages died
# with `No artifacts named "github-pages-1" were found` (2026-12-15, three
# runs in a row, each opening a "CI red: Manual" issue). The upload had
# succeeded; only the read was early. Polling the same listing until it names
# the artifact closes that gap, and asking twice in a row guards against one
# replica answering ahead of another.
set -euo pipefail

name="$1"
attempts="${WAIT_ATTEMPTS:-60}"
pause="${WAIT_SECONDS:-5}"
listing="repos/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}/artifacts"

last_error=""

listed() {
  # An unreachable API counts as "not listed yet", never as a failure; the
  # last error is kept so a timeout caused by a missing permission says so.
  local names
  names="$(gh api "$listing" --paginate \
    --jq '.artifacts[] | select(.expired | not) | .name' 2>&1)" || {
    last_error="$names"
    return 1
  }
  grep -Fxq -- "$name" <<< "$names"
}

seen=0
for ((i = 1; i <= attempts; i++)); do
  if listed; then
    seen=$((seen + 1))
    if ((seen >= 2)); then
      echo "Artifact ${name} is listed for run ${GITHUB_RUN_ID}."
      exit 0
    fi
  else
    seen=0
  fi
  sleep "$pause"
done

echo "::error::Artifact ${name} was still not listed for run" \
  "${GITHUB_RUN_ID} after $((attempts * pause)) seconds."
[[ -z "$last_error" ]] || echo "Last API error: ${last_error}"
exit 1
