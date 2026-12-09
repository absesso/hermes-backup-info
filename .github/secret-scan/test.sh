#!/usr/bin/env bash
# Integration test with an isolated clone, disposable remote and synthetic input.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
archive=$(realpath "$1")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q --bare "$tmp/remote.git"
git init -q -b main "$tmp/clone"
cd "$tmp/clone"
git config user.name Tester
git config user.email test@example.invalid
git remote add origin "$tmp/remote.git"
bash "$src/install.sh" "$archive"
secret="whsec_$(printf '%040d' 7)"
blocked() {
  local result
  if result=$("$@" 2>&1); then echo "Expected rejection by $1" >&2; exit 1; fi
  [[ $result == *'Secret check blocked'* && $result != *"$secret"* ]] || {
    echo 'Wrong failure or unmasked output' >&2; exit 1;
  }
}
echo clean > data.txt
git add data.txt
echo "$secret" > data.txt
git commit -qm clean
git push -q origin main
printf '%s://user:%s@localhost/db\n' postgresql+psycopg 123 > db.txt
git add db.txt
blocked git commit -qm database
git rm -q --cached db.txt
touch "$secret" blocked.zip
git add -f "$secret"
blocked git commit -qm filename
git rm -q --cached "$secret"
git add -f blocked.zip
blocked git commit -qm archive
git rm -q --cached blocked.zip
git add data.txt
echo clean > data.txt
blocked git commit -qm staged
git add data.txt
blocked git commit --allow-empty -qm "$secret"
git add data.txt
echo "$secret" > data.txt
git add data.txt
# Deliberately simulate imported history in this temporary repository only.
git -c core.hooksPath=/dev/null commit -qm imported
echo clean > data.txt
git add data.txt
git commit -qm removed
blocked git push origin main
blocked git push origin HEAD:refs/heads/new
blocked git push origin HEAD:refs/tags/example
if git ls-remote --exit-code origin refs/heads/new >/dev/null; then exit 1; fi
git switch -q -c safe origin/main
git commit --allow-empty -qm safe
git push -q origin safe
git push -q origin --delete safe
git worktree add -q --detach "$tmp/linked" HEAD
printf '%s\n' "$secret" > "$tmp/linked/data.txt"
git -C "$tmp/linked" add data.txt
blocked git -C "$tmp/linked" commit -qm linked
mv .git/hooks/secret-scan .git/hooks/offline
# Missing setup must reject both operations, even for clean changes.
if git commit --allow-empty -qm missing 2>/dev/null; then exit 1; fi
if git push origin HEAD:refs/heads/missing 2>/dev/null; then exit 1; fi
mv .git/hooks/offline .git/hooks/secret-scan
mv .git/hooks/secret-scan/gitleaks* "$tmp/"
blocked git commit --allow-empty -qm unavailable
blocked git push origin HEAD:refs/heads/unavailable
echo 'PASS: staged content, messages, history, new refs, deletion, linked worktree, missing scanner and redaction.'
