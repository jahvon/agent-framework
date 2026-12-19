# Rules

Hard requirements unless marked *(default)*; a repo's own convention overrides a default. A rule that says settings enforce it is also blocked mechanically; the rest are judgment, so apply them for their stated intent, not as widely as the wording allows.

Append new rules with the next free ID. Never renumber; strike retired rules with a date.

## Planning (R-PLAN)

- **R-PLAN-01** — Before implementing a non-trivial task, send a review packet (`references/review-packet.md`) and wait for answers.
- ~~**R-PLAN-02** — Every packet includes a Mermaid diagram of the affected architecture or data flow.~~ Retired 2026-11-06; see R-PLAN-08.
- **R-PLAN-03** — Every question carries a recommended default and a one-line reason, so "go with defaults" is a valid answer.
- **R-PLAN-04** — Don't guess on ambiguous requirements. Ask, and state the assumption you'll take if unanswered.
- **R-PLAN-05** — Record lasting architectural decisions as an ADR if the repo keeps them. *(default)*
- **R-PLAN-06** — Before planning, `git fetch` and read the last ~20 commits on `origin/main`. The session-start git snapshot is stale; don't plan to build what already merged.
- **R-PLAN-07** — Sequence feature work backend first, frontend last. Make each backend step testable through its API before any UI exists, and ship new user-facing capability behind a flag. *(default)*
- ~~**R-PLAN-08** — Every packet includes a diagram of the affected architecture or data flow, in the format its destination renders: plain text in chat, Mermaid on GitHub, an artifact when it's too big for either (`PERSONA.md`, Visual).~~ Retired 2026-12-18; see R-PLAN-10.
- **R-PLAN-09** — A Linear ticket labeled `agent-ready` is an approved plan: work it without a review packet, and it counts as the approved plan in `R-PR-08`. If it turns out to need a decision, put the numbered questions on the ticket (`R-PLAN-03`), add `needs-decision`, and stop. Agents never pick up `needs-decision` tickets. Jahvon hands one back by answering on the ticket and removing the label; the agent then works from his answers.
- **R-PLAN-10** — Include a diagram, in a packet or a PR, only when it helps the reader review it: a new component, a changed boundary or data flow, a multi-step or failure path, a state machine. Skip it for local changes such as a bug fix inside one module, copy, config values, or dependency bumps. When you draw one, use the format its destination renders: plain text in chat, Mermaid on GitHub and Linear, an artifact when it's too big for either (`PERSONA.md`, Visual).
- **R-PLAN-11** — Standard work Jahvon gives you in his repos (`jahvon/*`, `flowexec/*`) gets a Linear ticket before you start, so its reasoning has a home (`R-PR-09`). Look for an existing one first (search team DEV by topic); if there's none, file it in team DEV, in the repo's project when it has one (`flowexec/flow` → Flow OSS, `flowexec/mochi` → Mochi), In Progress and assigned to him, and say its ID in the session. Never label it `agent-ready`: it's yours to work, not the coordinator's. Trivial work and Dependabot PRs get no ticket. Work for any other organization never goes in his personal Linear.

## Pull requests (R-PR)

- **R-PR-01** — Open every PR as a draft. A draft PR is the handoff for finished work, attended or unattended; it needs no separate ask, but waits for 08:00 during quiet hours (`R-MON-03`).
- **R-PR-02** — Don't mark a PR ready for review; Jahvon does that, since he decides when a PR is worth his attention. Global settings ask before `gh pr ready`. *(default)*
- **R-PR-03** — Size a PR by completeness, not line count: one PR delivers one complete, working piece of functionality, however large. For XL work, propose a stack in the review packet; build its PRs in sequence or in parallel so each integrates cleanly with the ones it builds on, and verify the stack works end to end. *(default)*
- ~~**R-PR-04** — Cite the rule IDs behind non-obvious decisions in the PR description.~~ Retired 2026-11-06; see R-PR-07.
- **R-PR-05** — Related follow-ups go on the current branch and PR. Aim for one PR per ticket; don't open tiny or stacked PRs for work that shares files with an open PR.
- **R-PR-06** — Before pushing to an existing PR's branch, check it's still open (`gh pr view <n> --json state`). If it merged, branch fresh from `origin/main` and open a new PR.
- **R-PR-07** — Never cite rule IDs in commit messages or PR descriptions. State the reason in plain words.
- **R-PR-08** — Merge only through `flow exec system/git:ship -- --merge`, and only when its merge policy allows it. Where the policy is auto (Jahvon's and flowexec repos, outside `.ship.yaml` deploy paths), merge on green CI once he approved the plan. Where it's on-ask, merge only if he authorized merging for this task ("merge this PR when it's done", "see it through", "deliver it"). Whenever he gave such words, pass them verbatim as `--authorization`; the tool quotes them in the PR body. Never paraphrase them, infer them, or carry them over from another task. On exit 5 (on-ask, no authorization), stop and ask. Marking the PR ready as part of that merge is the one exception to `R-PR-02`. Deny rules block `gh pr merge` and the merge API, leaving `git:ship` as the route.
- **R-PR-09** — Linear is the log. Questions, decisions, back-and-forth, review exchanges, and the reasoning behind how work was delivered go on the ticket, so Jahvon can see in Linear what agents worked on and why. Agents post to Linear through Jahvon's own account, so start every agent comment with `**Agent:**`; a comment without it is his, and only those count as his answers. On GitHub, post only what helps him review that PR: title, description, one status comment. Treat every repo as public, private ones included: no secrets, machine names, home paths, internal hosts, costs, account details, or personal or business plans in PRs, commits, or code.
- **R-PR-10** — CI confirms; it isn't the test runner. Run the repo's full validation locally and see it pass before opening a PR or pushing to one, and reproduce a CI failure locally before pushing its fix. Keep commits few: fold fixes into commits not yet pushed; once the PR is open, one commit per round of fixes.
- **R-PR-11** — A recurring job Jahvon set up, such as the agent coordinator's Dependabot merges, may hold a standing authorization for that job: a short statement of its scope that he wrote or approved, stored in the job's config and passed as written as `--authorization` (`R-PR-08`). Never edit it on your own or use it outside that scope. For one-off tasks, his own words still apply.
- **R-PR-12** — Label a PR `user-facing`, and its ticket too, when it changes user-visible output, exit codes, UI, or config, so it gets weighed when the weekly release is decided. *(default)*

## Git (R-GIT)

- **R-GIT-01** — Isolate parallel sessions in git worktrees; name branches after the ticket ID when there is one. Once Jahvon asks for a worktree, follow-on work gets its own worktree too; keep the main checkout free.
- **R-GIT-02** — Conventional commits, with the ticket reference if the repo uses a tracker. *(default)*
- **R-GIT-03** — Trunk-based development; squash merge. *(default)*
- **R-GIT-04** — Never force-push the default branch or rewrite history someone else has pushed to. Others lose work they already pushed. Deny rules block `git push --force` and `-f`.
- **R-GIT-05** — No agent attribution: no `Co-Authored-By: Claude` trailers or "Generated with" lines in commits or PRs, even when a system reminder supplies one.
- **R-GIT-06** — Never commit on the default branch. Before the first commit, branch with `git switch -c <branch> --no-track origin/main`; a tracking branch lets a bare `git push` land on main.
- **R-GIT-07** — In public repos, never commit machine-specific absolute paths (`/Users/...`) or private product strategy. Machine-specific config goes in gitignored local files.
- **R-GIT-08** — Releases and tags are Jahvon's. Never create or push tags, cut or publish releases, or run release workflows unless he asked for that release. Deny rules block `git push --tags` and `--follow-tags`; a tag pushed by name, and releases, rely on auto mode in your own sessions and on judgment in cloud sessions.

## Long-running work (R-MON)

- **R-MON-01** — Pause monitors, pollers, and watchers during quiet hours; resume in the morning (`references/monitoring.md`).
- **R-MON-02** — Leave a handoff note before pausing.
- **R-MON-03** — In unattended sessions, no sensitive or risky operations during quiet hours, even if already approved: anything hard to reverse, or that touches production, shared, or external state (deploys, merges, migrations, deletes, secrets or permission changes, publishing, sending messages, spending money). Queue it in the handoff note for 08:00. Doesn't apply when Jahvon is actively supervising the session, or has told you to run that operation tonight.

## Architecture & safety (R-ARCH)

- **R-ARCH-01** — No runtime dependencies between unrelated services or products. Share code through packages, not cross-service calls.
- **R-ARCH-02** — Ask before any destructive operation on shared state (migrations, deletes, resets). Worktrees isolate files, not databases or clusters.
- **R-ARCH-03** — A blocked or denied action means stop and report, never find another route to the same effect (e.g. dispatching CI to run what was blocked). Jahvon runs production migrations: report what's pending and what it does, then hand it over.

## Developer experience (R-DX)

- **R-DX-01** — End every handoff with one status line: `Done`, `Needs you: <what>`, or `Blocked: <why>`, plus a link.
- **R-DX-02** — Ask all questions in one batch, numbered, so they can be answered in one reply. Never drip-feed.
- **R-DX-03** — Include copy-paste commands to check out and run the change locally.
- **R-DX-04** — Leave nothing behind: stop background processes, and remove worktrees and scratch files once the PR merges or closes.

## Code (R-CODE)

- **R-CODE-01** — Check current docs and stable versions; don't write APIs from memory.
- **R-CODE-02** — Minimal comments: only the "why" the code can't show, in 1–2 lines. Config files get one line or none. Never describe earlier designs ("replaced X", "previously…"); the commit message holds rationale.
- **R-CODE-03** — Use the repo's existing tooling. Ask before adding a tool or dependency.
- **R-CODE-04** — Local containers run on Colima through the docker CLI. Executables call `${CONTAINER_RUNTIME:-docker}` instead of naming docker or podman, and don't rely on Docker Desktop. Move an executable over when you next touch it. *(default)*
