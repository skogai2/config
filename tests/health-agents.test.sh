#!/usr/bin/env bash
# Tests for agents/health: herdr-core (hc) is on PATH.
set -u

# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

test_found() {
  local home
  home=$(mktemp -d "$work/home.XXXX")
  stub "$home/.local/bin" hc 'exit 99'
  run env HOME="$home" PATH="$home/.local/bin:$(toolbox)" "$repo/agents/health"
  expect "herdr-core: hc found, path shown with ~" 0 "ok herdr-core: ~/.local/bin/hc"
}

test_missing() {
  local home
  home=$(mktemp -d "$work/home.XXXX")
  run env HOME="$home" PATH="$(toolbox)" "$repo/agents/health"
  expect "herdr-core: hc not on PATH" 1 "FAIL herdr-core: hc not found"
}

test_found
test_missing

exit $failures
