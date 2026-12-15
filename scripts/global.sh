#!/usr/bin/env bash
# Installs, updates, or checks the machine-level Claude Code setup.
#   global.sh install | update | check
# Env: CLAUDE_CONFIG_DIR (default ~/.claude), MARKETPLACE_SOURCE (default: this repo's path),
#      FORCE=true to overwrite live settings that drifted from the last build.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
STATE_DIR="$CLAUDE_DIR/.agent-framework"
LIVE="$CLAUDE_DIR/settings.json"
OVERLAY="$CLAUDE_DIR/settings.overlay.json"
BUILT="$STATE_DIR/settings.built.json"
MARKETPLACE="jahvon"
MARKETPLACE_SOURCE="${MARKETPLACE_SOURCE:-$REPO}"
PLUGINS=(core flow diagrams)
# mochi is personal (paid), so it's wired in per machine here, never in project files.
MOCHI_BIN="$(command -v mochi || true)"
[ -z "$MOCHI_BIN" ] && [ -x "$HOME/.mochi/bin/mochi" ] && MOCHI_BIN="$HOME/.mochi/bin/mochi"
CLAUDE_JSON="${CLAUDE_CONFIG_DIR:+$CLAUDE_CONFIG_DIR/.claude.json}"
CLAUDE_JSON="${CLAUDE_JSON:-$HOME/.claude.json}"
# Linked into $CLAUDE_DIR; global/CLAUDE.md @-imports the last two.
PERSONAL_SKILL="plugins/core/skills/personal-dev-workflow"
LINKS=("CLAUDE.md:global/CLAUDE.md" "PERSONA.md:$PERSONAL_SKILL/PERSONA.md" "RULES.md:$PERSONAL_SKILL/RULES.md")
# Keys Claude Code writes on its own; never treated as drift.
RUNTIME_KEYS='["feedbackSurveyState"]'

stamp() { date +%Y%m%d%H%M%S; }

marketplace_source_json() {
  if [ -d "$MARKETPLACE_SOURCE" ]; then
    jq -n --arg p "$MARKETPLACE_SOURCE" '{source: "directory", path: $p}'
  else
    jq -n --arg r "$MARKETPLACE_SOURCE" '{source: "github", repo: $r}'
  fi
}

build_settings() {
  # The plugin CLI records the marketplace and enabled plugins in settings.json, so the build
  # declares them too; otherwise every install would register as drift.
  [ -f "$OVERLAY" ] || echo '{}' > "$OVERLAY"
  jq -n --slurpfile a "$REPO/global/settings.base.json" --slurpfile b "$OVERLAY" \
    -f "$REPO/scripts/lib/merge.jq" \
    | jq --arg m "$MARKETPLACE" --argjson src "$(marketplace_source_json)" --args \
      '.extraKnownMarketplaces[$m] = {source: $src}
       | reduce $ARGS.positional[] as $p (.; .enabledPlugins["\($p)@\($m)"] = true)' "${PLUGINS[@]}" \
    | if [ -n "$MOCHI_BIN" ]; then
        # The user-scope mochi server already has every flow tool; hide repos' flow server.
        jq '.disabledMcpjsonServers = ((.disabledMcpjsonServers // []) + ["flow"] | unique)'
      else cat; fi
}

mochi_server_json() {
  jq -nc --arg cmd "$MOCHI_BIN" '{type: "stdio", command: $cmd, args: ["mcp"], timeout: 600000}'
}

registered_mochi_server() {
  [ -f "$CLAUDE_JSON" ] && jq -c '.mcpServers.mochi // empty' "$CLAUDE_JSON" || true
}

ensure_mochi_mcp() {
  local current
  current="$(registered_mochi_server)"
  if [ -z "$MOCHI_BIN" ]; then
    if [ -n "$current" ]; then
      claude mcp remove mochi -s user >/dev/null
      echo "  mochi not installed; removed the user mochi MCP server"
    else
      echo "  mochi not installed; agents use flow"
    fi
    return
  fi
  if [ "$current" = "$(mochi_server_json)" ]; then
    echo "  mochi MCP server already registered ($MOCHI_BIN)"
    return
  fi
  [ -n "$current" ] && claude mcp remove mochi -s user >/dev/null
  claude mcp add-json -s user mochi "$(mochi_server_json)" >/dev/null
  echo "  registered user MCP server mochi -> $MOCHI_BIN mcp"
}

strip_runtime() { jq --argjson k "$RUNTIME_KEYS" 'delpaths([$k[] | [.]])' "$1"; }

settings_drift() {
  # Prints a diff of live settings against the last build; empty when in sync.
  [ -f "$LIVE" ] && [ -f "$BUILT" ] || return 0
  diff <(strip_runtime "$BUILT" | jq -S .) <(strip_runtime "$LIVE" | jq -S .) || true
}

link_file() {
  local name="$1" target="$REPO/$2" link="$CLAUDE_DIR/$1"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    echo "  $name already linked"
    return
  fi
  if [ -e "$link" ] && ! cmp -s "$link" "$target"; then
    cp "$link" "$link.bak.$(stamp)"
    echo "  backed up differing $name to $link.bak.*"
  fi
  ln -sfn "$target" "$link"
  echo "  linked $link -> $target"
}

link_files() {
  local entry
  for entry in "${LINKS[@]}"; do link_file "${entry%%:*}" "${entry#*:}"; done
}

write_settings() {
  local drift
  drift="$(settings_drift)"
  if [ -n "$drift" ] && [ "${FORCE:-}" != "true" ]; then
    echo "  live settings.json changed since the last build:"
    echo "$drift" | sed 's/^/    /'
    echo "  move these into global/settings.base.json or $OVERLAY, or rerun with flow update agent:global -- --force=true"
    exit 1
  fi
  mkdir -p "$STATE_DIR"
  if [ -f "$LIVE" ] && [ ! -f "$BUILT" ]; then
    cp "$LIVE" "$LIVE.bak.$(stamp)"
    echo "  first build: backed up existing settings.json to $LIVE.bak.*"
  fi
  build_settings > "$BUILT"
  # Carry runtime keys over so a rebuild doesn't reset Claude Code's own state.
  if [ -f "$LIVE" ]; then
    jq --slurpfile live "$LIVE" --argjson k "$RUNTIME_KEYS" \
      '. + ($live[0] | with_entries(select(.key as $x | $k | index($x))))' "$BUILT" > "$LIVE.tmp"
  else
    cp "$BUILT" "$LIVE.tmp"
  fi
  mv "$LIVE.tmp" "$LIVE"
  echo "  wrote $LIVE (base + $(basename "$OVERLAY"))"
}

ensure_plugins() {
  if claude plugin marketplace list --json | jq -e --arg n "$MARKETPLACE" 'any(.[]; .name == $n)' >/dev/null; then
    claude plugin marketplace update "$MARKETPLACE"
  else
    claude plugin marketplace add "$MARKETPLACE_SOURCE"
  fi
  local installed
  installed="$(claude plugin list --json)"
  for p in "${PLUGINS[@]}"; do
    if jq -e --arg id "$p@$MARKETPLACE" 'any(.[]; .id == $id and .scope == "user")' <<<"$installed" >/dev/null; then
      claude plugin update "$p@$MARKETPLACE" --scope user
    else
      claude plugin install "$p@$MARKETPLACE" --scope user
    fi
  done
}

check() {
  local ok=0 entry name target link
  for entry in "${LINKS[@]}"; do
    name="${entry%%:*}" target="$REPO/${entry#*:}" link="$CLAUDE_DIR/${entry%%:*}"
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
      echo "✓ $name linked"
    else
      echo "✗ $link is not a symlink to $target"; ok=1
    fi
  done
  if [ ! -f "$BUILT" ]; then
    echo "✗ settings never built — run install agent:global"; ok=1
  else
    local drift
    drift="$(settings_drift)"
    if [ -n "$drift" ]; then echo "✗ live settings.json drifted from the last build:"; echo "$drift" | sed 's/^/    /'; ok=1
    else echo "✓ settings.json matches the last build"; fi
    if ! diff -q <(build_settings | jq -S .) <(jq -S . "$BUILT") >/dev/null; then
      echo "✗ base or overlay changed since the last build — run update agent:global"; ok=1
    fi
  fi
  local installed
  installed="$(claude plugin list --json)"
  for p in "${PLUGINS[@]}"; do
    if jq -e --arg id "$p@$MARKETPLACE" 'any(.[]; .id == $id and .scope == "user" and .enabled)' <<<"$installed" >/dev/null; then
      echo "✓ plugin $p@$MARKETPLACE enabled"
    else
      echo "✗ plugin $p@$MARKETPLACE not installed or disabled at user scope"; ok=1
    fi
  done
  if [ -z "$MOCHI_BIN" ]; then
    echo "· mochi not installed; agents use flow"
  else
    if [ "$(registered_mochi_server)" = "$(mochi_server_json)" ]; then
      echo "✓ mochi MCP server registered"
    else
      echo "✗ mochi MCP server missing or stale — run update agent:global"; ok=1
    fi
    if "$MOCHI_BIN" license status -o json 2>/dev/null | jq -e '.usable == true' >/dev/null; then
      echo "✓ mochi license usable"
    else
      echo "✗ mochi license not usable — agents fall back to flow (mochi license status)"; ok=1
    fi
  fi
  return $ok
}

mkdir -p "$CLAUDE_DIR"
case "${1:-}" in
  install)
    echo "→ links"; link_files
    echo "→ settings"; write_settings
    echo "→ plugins"; ensure_plugins
    echo "→ mochi"; ensure_mochi_mcp
    ;;
  update)
    echo "→ pull"
    if git -C "$REPO" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
      git -C "$REPO" pull --ff-only
    else
      echo "  no upstream configured; using the local checkout"
    fi
    # Re-run from the pulled copy; bash has already read this file's old version.
    exec "$REPO/scripts/global.sh" install
    ;;
  check) check ;;
  *) echo "usage: $0 install|update|check" >&2; exit 2 ;;
esac
