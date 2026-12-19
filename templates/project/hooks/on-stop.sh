#!/usr/bin/env bash
# Stop hook: in cloud sessions, runs the repo's Validate command before Claude may finish.
# Exit 2 sends the failure back to Claude. It lets Claude stop when nothing changed since the
# last failure (it's stopping to ask or report) or after three failed tries.
# Managed by agent-framework (install agent:project); change the command in AGENTS.md Project facts.
set -uo pipefail

[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
VALIDATE={{VALIDATE_CMD}}
MAX_TRIES=3

allow_stop() { jq -nc --arg m "$1" '{systemMessage: $m}' 2>/dev/null || echo "$1"; exit 0; }

session="$(jq -r '.session_id // "default"' 2>/dev/null || echo default)"
cd "${CLAUDE_PROJECT_DIR:-.}" || allow_stop "Stop hook skipped: project directory not found."
state="${TMPDIR:-/tmp}/agent-check.${session}"
command -v "${VALIDATE%% *}" >/dev/null 2>&1 \
  || allow_stop "Stop hook skipped: ${VALIDATE%% *} is not installed in this environment."

fingerprint="$({
  git rev-parse HEAD; git status --porcelain; git diff HEAD
  git ls-files -o --exclude-standard -z | xargs -0 -r git hash-object --
} 2>/dev/null | cksum)"
if [ -f "$state.failed" ] && [ "$(cat "$state.failed")" = "$fingerprint" ]; then
  allow_stop "$VALIDATE still fails and nothing changed since. Report it as unresolved; don't call the work done."
fi

if bash -c "$VALIDATE" >"$state.log" 2>&1; then
  rm -f "$state.tries" "$state.failed"
  echo "Validation passed: $VALIDATE"
  exit 0
fi

echo "$fingerprint" > "$state.failed"
tries=$(( $(cat "$state.tries" 2>/dev/null || echo 0) + 1 ))
echo "$tries" > "$state.tries"
if [ "$tries" -ge "$MAX_TRIES" ]; then
  rm -f "$state.tries"
  allow_stop "$VALIDATE still fails after $MAX_TRIES tries. Report it as unresolved; don't call the work done."
fi

{
  echo "Validation failed ($VALIDATE), try $tries of $MAX_TRIES. Fix the cause without weakening or"
  echo "skipping the check. If you're stopping to ask or to report a blocker, say so and stop again."
  tail -n 80 "$state.log" | tail -c 8000
} >&2
exit 2
