---
name: create-ticket
description: File a well-formed ticket (Linear or GitHub issue, per the repo's Project facts) when tracked work genuinely warrants one. Use when the user explicitly asks to file an issue, when starting non-trivial work in Jahvon's repos that has no ticket yet, or when a discovery is substantial and out of scope enough to need tracking. Not for small self-contained work — that ships as a PR with no ticket.
---

# Create a Ticket

The repo's `AGENTS.md` **Project facts** name the tracker (`linear`, `github`, or `none`), the
ID prefix, and the default team. In Jahvon's repos (`jahvon/*`, `flowexec/*`) without Project
facts, the tracker is Linear, team DEV. Elsewhere, with `none`, don't file anything — mention the
finding to the user instead.

## First: does this need a ticket at all?

A ticket is not a prerequisite for doing work. Filing one unprompted adds triage noise.

**Create one when:**
- The user asked ("file a bug", "create an issue for this")
- The work is real but out of scope now and would otherwise be forgotten
- It needs scheduling, prioritizing, or someone else to own it
- It's substantial: a feature, a multi-package effort, work with follow-ons
- Jahvon gave you non-trivial work in his repos and it has no ticket (`R-PLAN-11`)
- A `brainstorm` session produced a multi-ticket plan

**Don't create one when:**
- You're about to fix it in the current change anyway
- It's small and self-contained — open a PR with `No ticket` instead
- You only want something for a PR footer
- You're unsure — mention it and let the user decide

**Always confirm before creating.** Say what you'd file and why it needs tracking, then wait.
Never file as a silent side effect, and never file several without showing the list first. Two
exceptions, each checking for a duplicate first:

- **Work Jahvon gave you** that has no ticket (`R-PLAN-11`): file one for it, In Progress and
  assigned to him, and say its ID in the session. That covers an unattended session's review
  packet too: it goes on that ticket, with `needs-decision`.
- **A job Jahvon set up to file tickets**, such as the agent coordinator's follow-ups: it files
  within the cap he gave it and says on the source ticket what it opened.

In Linear, `agent-ready` means an agent can do it without asking anything; `needs-decision` means
it waits on Jahvon and agents skip it (`R-PLAN-09`). Label a ticket `agent-ready` only when it says
what's wrong, where, and how to tell it's done.

## Filing it

1. **Gather**: title, description, and team/repo (required); priority, labels, assignee,
   related tickets (recommended). Ask for what you can't infer.
2. **Format** the body with the matching template below. Point at real locations
   (`path/to/file.go:123`, package name) instead of paraphrasing code.
3. **Create**:
   - Linear → the Linear MCP `save_issue` tool (use `list_teams` / `list_issue_labels` to
     resolve IDs; don't guess them).
   - GitHub → `gh issue create --title … --body-file … [--label …]`.
4. Report the ID and URL.

**Multi-PR features** are one parent issue holding the design in its description, with each
complete phase as its own sub-issue and PR (Linear `parentId`), chained with `blockedBy`. Prefer ~5–6
cohesive sub-issues over a granular step list.

### Bug
```markdown
## Problem
## Steps to reproduce
1.
## Expected
## Actual
## Location
- `path/to/file:line` — context
## Additional context
```

### Tech debt
```markdown
## Current state
## Proposed improvement
## Why it matters
## Location
## Related
```

### Feature
```markdown
## What's needed
## Use case
## Proposed approach
## Acceptance criteria
- [ ]
## Related
```
