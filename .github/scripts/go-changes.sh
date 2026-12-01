#!/usr/bin/env bash
# Whether a pull request changes anything the Go implementation's checks
# (ci.yml) read: prints true, or false when every file it changes is the
# native compiler's alone (native/, its workflows and their script, and the
# parity notes its gate reads). Anything unexpected prints true, so the
# checks run.
#
#   go-changes.sh <owner/repo> <pull request number>   (needs gh and GH_TOKEN)
set -uo pipefail

repo=$1
number=$2
files=$(gh api --paginate "repos/$repo/pulls/$number/files" --jq '.[].filename') || { echo true; exit 0; }
if [[ -z "$files" ]]; then
  echo true
  exit 0
fi
while IFS= read -r file; do
  case "$file" in
    native/*|.github/workflows/native.yml|.github/workflows/native-release.yml|.github/workflows/reach.yml|.github/scripts/native-verified.sh|docs/elixir-parity.md) ;;
    *) echo true; exit 0 ;;
  esac
done <<< "$files"
echo false
