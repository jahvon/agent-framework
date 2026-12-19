# Review guide

Read by Claude reviewers (Code Review, `/code-review`, `core:review-pr`) and by people. Keep it short.

## What failure means here

<!-- The worst outcome a change in this repo can cause, e.g. "a run reports success when it failed". -->
Anything that could cause this is **Important**, whatever its size.

## Evidence

- Every claim about behavior cites a file and line. No citation, no finding.
- When a finding is a pattern, name every place it occurs so all of them get fixed.

## Risky areas

<!-- Paths that broke before and what broke, e.g. "`internal/runner/`: exit codes lost on timeout". -->

## Skip

- Lockfiles, generated code, and anything CI already checks (format, lint, types).

## Nits

Style and naming are a Nit. Report five of those at most.
