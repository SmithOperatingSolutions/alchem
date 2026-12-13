#!/usr/bin/env bash
# Whether a pull request needs the macOS and Windows runs: prints true when
# it changes code that differs between platforms, or carries the label
# "platforms", else false. What a library computes is the same everywhere,
# so a change to the library, the front end, documentation, fixtures or
# recorded answers alone runs on Linux only; the nightly run on main runs
# every platform, so what such a change shows only on one of them still
# turns up within a day. A library that talks to the operating system
# (File, Path, System, Process, Port and the like) is given the label.
# Anything unexpected prints true.
#
#   platform-changes.sh native <owner/repo> <pull request number>
#   (needs gh and GH_TOKEN)
#
# Platform code is the runtime's assembly and the Windows layer
# (native/spec), the compiler's code generation (native/implementations,
# but the data the library and the pinned facts make), the command's own
# code (tools/alchem.alc, tools/alchem-fetch.alc), the build and platform
# scripts, the pinned release and the workflows.
set -uo pipefail

repo=$2
number=$3
labels=$(gh api "repos/$repo/issues/$number/labels" --jq '.[].name') || { echo true; exit 0; }
if grep -qx platforms <<< "$labels"; then
  echo true
  exit 0
fi
files=$(gh api --paginate "repos/$repo/pulls/$number/files" --jq '.[].filename') || { echo true; exit 0; }
if [[ -z "$files" ]]; then
  echo true
  exit 0
fi
while IFS= read -r file; do
  case "$file" in
    .github/*|mise.toml) echo true; exit 0 ;;
  esac
  case "$file" in
    native/implementations/alchem/native-prelude-data.alc|native/implementations/alchem/native-enumerable-data.alc) ;;
    native/spec/*.s|native/spec/*.c|native/spec/windows*|native/spec/darwin*) echo true; exit 0 ;;
    native/implementations/*|native/tools/alchem.alc|native/tools/alchem-fetch.alc) echo true; exit 0 ;;
    native/scripts/build-*|native/scripts/verify-darwin.py|native/scripts/windows-*|native/scripts/fetch-*|native/scripts/linux-container.sh|native/pinned-compiler.json|native/docker/*) echo true; exit 0 ;;
  esac
done <<< "$files"
echo false
