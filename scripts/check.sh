#!/usr/bin/env bash
# Repo sanity check. Run before every push; CI runs it too.
#   bash scripts/check.sh
# Optional: BANNED_TERMS="term1,term2" fails if any term appears anywhere in the repo.
# Use it locally to make sure private names never reach this public repo.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

# 1. Every JSON file parses
while IFS= read -r f; do
  jq empty "$f" >/dev/null 2>&1 || err "invalid JSON: $f"
done < <(find . -name '*.json' -not -path './.git/*')

# 2. Every skill and agent has frontmatter with name and description
check_fm() {
  local f=$1
  [ "$(head -n1 "$f")" = "---" ] || { err "no frontmatter: $f"; return; }
  local fm
  fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")
  grep -q '^name:' <<<"$fm" || err "missing name: $f"
  grep -q '^description:' <<<"$fm" || err "missing description: $f"
}
while IFS= read -r f; do check_fm "$f"; done < <(find plugins -path '*/skills/*/SKILL.md' -o -path '*/agents/*.md')

# 3. No env files, keys or tokens
while IFS= read -r f; do err "env file committed: $f"; done < <(find . \( -name '.env' -o -name '.env.*' \) ! -name '.env.example' -not -path './.git/*')
if grep -rInE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|eyJ[A-Za-z0-9_-]{20,}\.eyJ' . --exclude-dir=.git >/dev/null; then
  err "possible secret found:"; grep -rInE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|eyJ[A-Za-z0-9_-]{20,}\.eyJ' . --exclude-dir=.git >&2
fi

# 4. Optional private-term guard
if [ -n "${BANNED_TERMS:-}" ]; then
  IFS=',' read -ra terms <<<"$BANNED_TERMS"
  for t in "${terms[@]}"; do
    [ -z "$t" ] && continue
    if grep -rIiF --exclude-dir=.git --exclude=check.sh -e "$t" . >/dev/null; then
      err "banned term '$t' found:"; grep -rIniF --exclude-dir=.git --exclude=check.sh -e "$t" . >&2
    fi
  done
fi

[ "$fail" -eq 0 ] && echo "OK: all checks passed" || { echo "Checks failed" >&2; exit 1; }
