# agent-framework

Jahvon's personal coding-agent setup, installed onto Jahvon's machines and into Jahvon's projects through flow.
Single user: optimize for Jahvon's workflow, not for teammates.

## What the code doesn't show

- `plugins/core/skills/personal-dev-workflow` owns the persona and the numbered `RULES.md`; other
  skills defer to it. `install agent:global` symlinks those two and `global/CLAUDE.md` into `~/.claude/`.
- The `flow` plugin's skills drive tasks through mochi when the machine has it and fall back to flow
  (decision 0003). Files written for others say `flow`.
- Excalidraw colors come only from `scripts/excalidraw/palette.json`.
- `.execs/` namespaces: `agent` for installs, none for this repo's own tasks.

## Rules

- Every task runs through a flow executable. Add one before documenting a raw command.
- Skills must stay project-agnostic. Anything a skill needs to know about a project comes from that
  project's `AGENTS.md` **Project facts** block, never from a hardcoded path, prefix, or command.
- Installs never overwrite a file silently. Personal files are symlinked; team-shared project files are
  copied and skipped when present.
- `flowexec/flow` is a public OSS repo: nothing here may assume its `.claude/` setup changes, and nothing
  personal belongs in content meant to be upstreamed there.
- Skill directory name must equal the skill's `name:`.
- Change rules by appending to `RULES.md` with the next free ID in the category. Never renumber; strike
  retired rules with a date.

## Tasks

- `flow validate` — flowfiles, JSON, unit tests, skill frontmatter, `claude plugin validate`. Must pass before commit.
- `flow setup` — register this repo as the `agent-framework` workspace.
- `flow install agent:global` / `flow update agent:global` / `flow check agent:global`
- `flow install agent-framework/agent:project` / `flow check agent-framework/agent:project` — run from the target repo.
- `flow render agent-framework/excalidraw:diagram -- <file-or-dir>` — render diagrams from any directory.
- `flow test excalidraw:renderer` — unit tests plus a real render of the skill's examples (needs Chrome and esm.sh). Run after changing `scripts/excalidraw/`.
