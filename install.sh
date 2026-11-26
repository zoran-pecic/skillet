#!/usr/bin/env bash
# Install (or update) skillet plus the external plugins from PLUGINS.md.
#   ./install.sh           core + optional plugins
#   ./install.sh --all     also work + hobby plugins
#   ./install.sh --local   use this checkout instead of GitHub (for editing skillet itself)
# Re-run any time to update: marketplaces are refreshed and installed plugins are updated.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
skillet_source="zoran-pecic/skillet"
all=false
for arg in "$@"; do
  case "$arg" in
    --all) all=true ;;
    --local) skillet_source="$here" ;;
    *) echo "unknown option $arg"; exit 2 ;;
  esac
done

marketplaces=(
  "$skillet_source"
  anthropics/claude-plugins-official
  DietrichGebert/ponytail
  mattpocock/skills
  Leonxlnx/taste-skill
)
core=(
  workflow@skillet
  ponytail@ponytail
  superpowers@claude-plugins-official
  mattpocock-skills@mattpocock
  commit-commands@claude-plugins-official
  code-review@claude-plugins-official
  pr-review-toolkit@claude-plugins-official
  playwright@claude-plugins-official
  chrome-devtools-mcp@claude-plugins-official
  frontend-design@claude-plugins-official
  taste-skill@taste-skill
  claude-md-management@claude-plugins-official
  skill-creator@claude-plugins-official
  typescript-lsp@claude-plugins-official
  pyright-lsp@claude-plugins-official
  security-guidance@claude-plugins-official
)
optional=(
  gopls-lsp@claude-plugins-official
  feature-dev@claude-plugins-official
  code-simplifier@claude-plugins-official
  sentry@claude-plugins-official
  figma@claude-plugins-official
  claude-code-setup@anthropic-plugin-directory
  playground@anthropic-plugin-directory
  google-multi-account@anthropic-plugin-directory
)
extra_marketplaces=(EnergySage/claude-code-config bitwize-music-studio/claude-ai-music-skills)
extra=(
  be-energysage@es-claude-plugins
  fe-energysage@es-claude-plugins
  atlassian@claude-plugins-official
  slack@claude-plugins-official
  linear@anthropic-plugin-directory
  coderabbit@claude-plugins-official
  pydantic-ai@claude-plugins-official
  bitwize-music@bitwize-music
)

plugins=("${core[@]}" "${optional[@]}")
if $all; then
  marketplaces+=("${extra_marketplaces[@]}")
  plugins+=("${extra[@]}")
fi

failed=()
for m in "${marketplaces[@]}"; do
  echo "== marketplace $m"; claude plugin marketplace add "$m" >/dev/null 2>&1 || true
done
echo "== refreshing marketplaces"; claude plugin marketplace update || failed+=("marketplace update")
for p in "${plugins[@]}"; do
  echo "== plugin $p"
  claude plugin install "$p" >/dev/null 2>&1  # no-op when already installed
  claude plugin update "$p" || failed+=("$p")
done

[[ -f "$HOME/.claude/CLAUDE.md" ]] || cp "$here/templates/user-CLAUDE.md" "$HOME/.claude/CLAUDE.md"

if ((${#failed[@]})); then
  printf 'FAILED:\n'; printf '  %s\n' "${failed[@]}"; exit 1
fi
echo "Done. Restart Claude Code."
