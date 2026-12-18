# Review Packet

Jahvon should be able to answer it in under five minutes. Omit sections that would be empty.

## Unattended

- Post it as one comment on the task's Linear ticket, starting with `**Agent:**`, and add the
  `needs-decision` label. The task has a ticket from the start (`R-PLAN-11`); never put a packet on GitHub.
- End it with how to hand it back: answer here, then remove `needs-decision`.
- On pickup, read the comments after the packet. Those without `**Agent:**` are Jahvon's answers;
  `defaults` accepts every recommendation. Ask again only about what he left open, and work from
  the answers as the approved plan.

## Template

```markdown
## Review packet: <task> (<ticket ID>)

> **Needs you:** <N> questions. Reply `defaults`, or answer by number (`2: B`).

### Goal
What you understood the task to be, in 1–2 sentences.

### Design
<Only when a diagram helps decide (`R-PLAN-10`): a ```text block in the session, Mermaid on a Linear
ticket. Mark new components and changed edges. Otherwise omit this section; the Plan carries it.>

### Questions
1. <question> — **Recommended:** <default>. *Why:* <one line>.

### Plan
1. <step> — <files or areas>

Out of scope: <...>

### Risks
- <risk, edge case, or shared state touched>

### Verification
<How you'll test it, what you can't test, and estimated size; for XL work, the proposed stack and how its PRs integrate (`R-PR-03`).>
```
