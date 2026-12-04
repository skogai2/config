#!/usr/bin/env bash
# Tests for bin/testbox: option parsing and the bootstrap command it builds.
# TESTBOX_PRINT=1 makes it print its plan and stop, so no engine runs.
set -u

# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

box=$repo/bin/testbox
bin=$work/bin
stub "$bin" podman 'exit 0'
stub "$bin" docker 'exit 0'
stub "$bin" mise 'echo "2026.12.2 linux-x64 (2026-12-03)"'
path="$bin:$(toolbox)"

plan() { run env -u TESTBOX_ENGINE TESTBOX_PRINT=1 PATH="$path" "$box" "$@"; }

plan
expect "defaults: podman, host's mise, skip the Omarchy task" 0 \
  "engine podman" "mise 2026.12.2" "systemd 1" "keep 0" \
  "origin https://github.com/skogai/.dotfiles.git" \
  "run mise bootstrap --adopt file:///origin.git?ref=main --yes --skip task"

plan --env workstation --fast --take-remote --ref test -- --verbose
expect "env, fast, take-remote, ref and extra args" 0 \
  "run mise bootstrap --adopt file:///origin.git?ref=test --yes --take-remote-all -E workstation --save-env --skip task,tools --verbose"

plan --skip "" --dry-run
expect "empty --skip runs every part" 0 \
  "run mise bootstrap --adopt file:///origin.git?ref=main --yes --dry-run"

plan --shell --no-systemd --mise-version v2026.11.6
expect "--shell keeps the box; v prefix dropped" 0 \
  "keep 1" "shell 1" "systemd 0" "mise 2026.11.6"

run env TESTBOX_ENGINE=docker TESTBOX_PRINT=1 PATH="$path" "$box"
expect "TESTBOX_ENGINE picks the engine" 0 "engine docker"

rm "$bin/podman"
plan
expect "docker when there's no podman" 0 "engine docker"

rm "$bin/mise"
plan
expect "no host mise and no --mise-version is an error" 2 \
  "testbox: no mise on the host: pass --mise-version"

plan --mise-version latest
expect "a version must be x.y.z" 2 "testbox: bad mise version 'latest'"

plan --mise-version 2026.12.2 --bogus
expect "unknown option" 2 "testbox: unknown option '--bogus' (try --help)"

plan --mise-version 2026.12.2 --age-key "$work/nope"
expect "unreadable age key" 2 "testbox: age key '$work/nope' not readable"

exit "$failures"
