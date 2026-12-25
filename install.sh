#!/usr/bin/env bash
# Install (or update) skillet plus every outside plugin I use. No EnergySage plugins.
#   ./install.sh           everything I need for development
#   ./install.sh --music   only the music skills (bitwize-music)
#   ./install.sh --local   use this checkout for skillet instead of GitHub (for editing skillet itself)
# Re-run any time to update: marketplaces are refreshed and every listed plugin is updated.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
skillet_source="zoran-pecic/skillet"
music=false
for arg in "$@"; do
  case "$arg" in
    --music) music=true ;;
    --local) skillet_source="$here" ;;
    *) echo "unknown option $arg (use --music or --local)"; exit 2 ;;
  esac
done

if $music; then
  marketplaces=(bitwize-music-studio/claude-ai-music-skills)
  plugins=(bitwize-music@bitwize-music)
else
  marketplaces=(
    "$skillet_source"
    anthropics/claude-plugins-official
    DietrichGebert/ponytail
    mattpocock/skills
    Leonxlnx/taste-skill
  )
  plugins=(
    # workflow
    workflow@skillet
    ponytail@ponytail
    superpowers@claude-plugins-official
    mattpocock-skills@mattpocock
    # git, PRs, review
    commit-commands@claude-plugins-official
    code-review@claude-plugins-official
    pr-review-toolkit@claude-plugins-official
    code-simplifier@claude-plugins-official
    coderabbit@claude-plugins-official
    security-guidance@claude-plugins-official
    # testing and browser
    playwright@claude-plugins-official
    chrome-devtools-mcp@claude-plugins-official
    # frontend and design
    frontend-design@claude-plugins-official
    taste-skill@taste-skill
    figma@claude-plugins-official
    playground@anthropic-plugin-directory
    # code intelligence
    typescript-lsp@claude-plugins-official
    pyright-lsp@claude-plugins-official
    gopls-lsp@claude-plugins-official
    # Claude setup
    claude-md-management@claude-plugins-official
    skill-creator@claude-plugins-official
    claude-code-setup@anthropic-plugin-directory
    feature-dev@claude-plugins-official
    pydantic-ai@claude-plugins-official
    # services
    sentry@claude-plugins-official
    google-multi-account@anthropic-plugin-directory
    slack@claude-plugins-official
    atlassian@claude-plugins-official
    linear@anthropic-plugin-directory
  )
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

# Final check: the skills the flow can't work without must be installed.
if ! $music; then
  required=(
    "workflow@skillet:flow intent decisions testing fakes-and-fast-tests agent-pipeline"
    "ponytail@ponytail:ponytail ponytail-review ponytail-debt"
    "mattpocock-skills@mattpocock:grill-me grill-with-docs grilling domain-modeling tdd"
    "superpowers@claude-plugins-official:brainstorming writing-plans"
  )
  echo "== checking required skills"
  for entry in "${required[@]}"; do
    plugin="${entry%%:*}"
    skills_line="$(claude plugin details "$plugin" 2>/dev/null | grep -m1 'Skills (')"
    for s in ${entry#*:}; do
      if [[ " $(echo "$skills_line" | tr ',' ' ') " == *" $s "* ]]; then echo "  ok  $plugin:$s"
      else echo "  MISSING  $plugin:$s"; failed+=("missing skill $plugin:$s"); fi
    done
  done
fi

if ! $music && [[ ! -f "$HOME/.claude/CLAUDE.md" ]]; then
  cp "$here/templates/user-CLAUDE.md" "$HOME/.claude/CLAUDE.md"
fi

if ((${#failed[@]})); then
  printf 'FAILED:\n'; printf '  %s\n' "${failed[@]}"; exit 1
fi
echo "Done. Restart Claude Code."
