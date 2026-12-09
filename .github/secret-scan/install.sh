#!/usr/bin/env bash
# Run in the target clone. A copy in the shared Git directory covers linked worktrees.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
common=$(git rev-parse --path-format=absolute --git-common-dir)
hooks="$common/hooks"
dest="$hooks/secret-scan"
if git config --get core.hooksPath >/dev/null; then
  echo 'Custom core.hooksPath detected. Integrate the checks with the existing hooks first.' >&2
  exit 1
fi
for name in pre-commit commit-msg pre-push; do
  if [[ -e "$hooks/$name" ]] && ! cmp -s "$src/hook" "$hooks/$name"; then
    echo "Existing $name preserved. Integrate it before installing." >&2
    exit 1
  fi
done
case "$(uname -sm)" in
  MINGW*' x86_64'|MSYS*' x86_64')
    archive=windows_x64.zip
    digest=d29144deff3a68aa93ced33dddf84b7fdc26070add4aa0f4513094c8332afc4e
    exe=gitleaks.exe ;;
  'Linux x86_64')
    archive=linux_x64.tar.gz
    digest=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
    exe=gitleaks ;;
  *) echo 'Installer supports Git Bash x64 and Linux x64.' >&2; exit 1 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
if [[ $# == 0 ]]; then
  curl -fsSL --proto '=https' --proto-redir '=https' \
    "https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_$archive" -o "$tmp/archive"
else
  cp "$1" "$tmp/archive"
fi
(cd "$tmp" && printf '%s  archive\n' "$digest" | sha256sum -c -)
if [[ $exe == *.exe ]]; then
  unzip -q "$tmp/archive" "$exe" -d "$tmp"
else
  tar -xzf "$tmp/archive" -C "$tmp" "$exe"
fi
mkdir -p "$dest"
install -m 755 "$tmp/$exe" "$dest/$exe"
install -m 755 "$src/scan.sh" "$dest/scan.sh"
install -m 644 "$src/rules.toml" "$src/.gitleaksignore" "$dest/"
"$dest/gitleaks" version
for name in pre-commit commit-msg pre-push; do
  install -m 755 "$src/hook" "$hooks/$name"
done
echo 'Installed secret checks for this clone and its linked worktrees.'
