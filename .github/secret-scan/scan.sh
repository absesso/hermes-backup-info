#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
export GIT_NO_REPLACE_OBJECTS=1
unset GITLEAKS_CONFIG GITLEAKS_CONFIG_TOML
fail() { echo "Secret check blocked the operation. $1" >&2; exit 1; }

scan() {
  # Never echo scanner diagnostics, matched text, commit messages or remote URLs.
  local output rc=0
  output=$("$here/gitleaks" "$@" --config "$here/rules.toml" \
    --gitleaks-ignore-path "$here" --ignore-gitleaks-allow --redact=100 \
    --max-archive-depth=2 --max-decode-depth=3 --no-banner --no-color \
    --log-level error --exit-code 23 2>&1) || rc=$?
  if [[ $rc == 23 ]]; then
    fail 'Potential credential found. Review the staged content, history or message locally.'
  fi
  [[ $rc == 0 && -z $output ]] || fail 'Scanner or Git error. Check installation and history.'
}

paths() {
  # Git omits binary contents from patches. Refuse common containers and
  # private files even when force-added, and scan names without printing them.
  tr '\0' '\n' | awk '
    tolower($0) ~ /(^|\/)(id_rsa|id_ed25519|\.env)$|\.(zip|7z|rar|tar|tgz|gz|p12|pfx|pem|key|dpapi|sqlite3|har)$/ { bad=1 }
    { print }
    END { if (bad) exit 1 }
  ' | scan stdin || fail 'Check filenames, archives and private file types.'
}

history() {
  local tip
  [[ $(git rev-parse --is-shallow-repository) == false ]] || fail 'Full history required.'
  tip=$(git rev-parse --verify --end-of-options "$1^{commit}" 2>/dev/null) || fail 'Expected a commit.'
  # Scan all ancestors, including merged work, first pushes and secrets later removed.
  git log --full-history -m --no-renames --format= --name-only -z "$tip" -- | paths
  scan git --log-opts="--full-history -m --no-renames $tip --" .
  git log --format=%B "$tip" -- | scan stdin
}

case "${1:-}" in
  pre-commit)
    git diff --cached --no-ext-diff --no-textconv --diff-filter=AMT --no-renames --name-only -z -- | paths
    scan git --pre-commit --staged . ;;
  commit-msg) scan stdin < "$2" ;;
  pre-push)
    while read -r local_ref oid remote_ref old; do
      [[ $oid =~ ^0+$ ]] && continue
      [[ $oid =~ ^[0-9a-f]{40}([0-9a-f]{24})?$ ]] || fail 'Invalid ref update.'
      printf '%s\n' "$remote_ref" | scan stdin
      if [[ $(git cat-file -t "$oid") == tag ]]; then
        git cat-file tag "$oid" | scan stdin
      fi
      history "$oid" </dev/null
    done ;;
  history) history "${2:-HEAD}" ;;
  text) scan stdin ;;
  *) fail 'Unknown check.' ;;
esac
