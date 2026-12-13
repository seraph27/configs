#!/bin/bash
# Secret-checked dotfiles sync: refreshes Brewfile, checks for accidental secrets, commits, and pushes.
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"
cd "$DOTFILES"

if command -v brew >/dev/null 2>&1; then
  brew bundle dump --describe --force --file="$DOTFILES/Brewfile" >/dev/null 2>&1 || true
fi

git add -A

if git diff --cached --quiet; then
  echo "dotfiles already up to date."
  exit 0
fi

# Secret guard: abort before committing if any credential-like token appears in staged changes
if git diff --cached | grep -E '^\+' | grep -iE '(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{20,}|AKIA[0-9A-Z]{16}|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY)'; then
  echo "ABORTED: potential secret detected in staged dotfiles diff!" >&2
  git reset -q
  exit 1
fi

git commit -m "chore(dotfiles): sync config ($(date '+%Y-%m-%d'))"
git push origin HEAD
echo "dotfiles synced and pushed."
