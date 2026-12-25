#!/usr/bin/env bash
# Skillet's own gate. Run before every commit: ./scripts/check.sh [base-ref]   (default base: origin/main)
set -u
cd "$(dirname "$0")/.."
base="${1:-origin/main}"
bad=0
ok()   { echo "  ok    $1"; }
fail() { echo "  FAIL  $1"; bad=1; }

echo "== manifests"
if command -v claude >/dev/null; then
  for d in . plugins/*/; do
    if out="$(claude plugin validate "$d" 2>&1)"; then ok "$d"; else fail "$d"; echo "$out"; fi
  done
else
  fail "claude is not installed, manifests not validated"
fi

echo "== guard hook"
if python3 plugins/workflow/hooks/guard.py --selfcheck >/dev/null; then ok "self-check"; else fail "self-check"; fi

echo "== install.sh"
if bash -n install.sh; then ok "syntax"; else fail "syntax"; fi

echo "== every plugin is in the marketplace"
for d in plugins/*/; do
  p="$(basename "$d")"
  if grep -q "\"./plugins/$p\"" .claude-plugin/marketplace.json; then ok "$p"; else fail "$p is missing from marketplace.json"; fi
done

echo "== skills and agents that are referred to exist"
for ref in $(grep -rhoE '\b(workflow|drawings|offers):[a-z][a-z-]+' plugins templates README.md CLAUDE.md | sort -u); do
  p="${ref%%:*}"; n="${ref#*:}"
  if [[ -f "plugins/$p/skills/$n/SKILL.md" || -f "plugins/$p/agents/$n.md" ]]; then ok "$ref"; else fail "$ref does not exist"; fi
done

echo "== changed plugins have a new version (against $base)"
if git rev-parse -q --verify "$base" >/dev/null; then
  for d in plugins/*/; do
    p="$(basename "$d")"; m="plugins/$p/.claude-plugin/plugin.json"
    [[ -z "$(git diff --name-only "$base" -- "$d"; git ls-files -o --exclude-standard -- "$d")" ]] && continue
    old="$(git show "$base:$m" 2>/dev/null | grep '"version"')"
    if [[ "$old" == "$(grep '"version"' "$m")" ]]; then fail "$p changed but its version did not"; else ok "$p"; fi
  done
else
  fail "no $base here; run: git fetch origin main"
fi

if ((bad)); then echo "NOT READY"; exit 1; fi
echo "READY"
