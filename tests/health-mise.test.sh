#!/usr/bin/env bash
# Tests for mise/health's mise-binary check, against fixture dirs: the home's own
# mise first on PATH, and every shim, wrapper and dev.mise.* unit pointing at it.
set -u

# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

# fixture: $work/<name> with a stub mise in ~/.local/bin, shims, a wrapper and a
# watcher unit all pointing at it, and pacman's copy behind it on PATH.
fixture() {
  local f=$work/$1
  mkdir -p "$f/home/.local/bin" "$f/sys" "$f/data/shims" \
    "$f/data/command-wrappers/bin" "$f/config/systemd/user"
  stub "$f/home/.local/bin" mise ':'
  stub "$f/sys" mise ':'
  stub "$f/sys" pacman "[[ \$2 == $f/sys/mise ]] && echo mise-bin || exit 1"
  point "$f" "$f/home/.local/bin/mise"
  echo "$f"
}

# point <fixture> <mise>: shim, wrapper and unit name that binary.
point() {
  ln -sfn "$2" "$1/data/shims/fnox"
  ln -sfn "$2" "$1/data/command-wrappers/bin/cargo"
  printf '[Service]\nExecStart=%s dot watch\n' "$2" \
    >"$1/config/systemd/user/dev.mise.mise-history.service"
}

# check <fixture> [PATH dirs first]: run mise/health, keep only mise-binary.
check() {
  local f=$1 path=$f/home/.local/bin:$f/sys:$(toolbox)
  [[ -n ${2:-} ]] && path=$2:$path
  run env -i HOME="$f/home" PATH="$path" MISE_DATA_DIR="$f/data" \
    XDG_CONFIG_HOME="$f/config" bash "$repo/mise/health"
  out=$(grep 'mise-binary' <<<"$out")
  rc=0
}

f=$(fixture good)
check "$f"
expect "own mise first, pacman's behind it" 0 "ok mise-binary: ~/.local/bin/mise"

f=$(fixture shadowed)
check "$f" "$f/sys"
expect "pacman's mise first on PATH" 0 "FAIL mise-binary: PATH finds $f/sys/mise first"

f=$(fixture stale)
point "$f" "$f/sys/mise"
check "$f"
expect "shim, wrapper and unit on pacman's mise" 0 \
  "FAIL mise-binary: $f/data/shims/fnox -> $f/sys/mise, $f/data/command-wrappers/bin/cargo -> $f/sys/mise, dev.mise.mise-history.service runs $f/sys/mise"

f=$(fixture orphan)
point "$f" "$f/gone/mise"
check "$f"
expect "shim, wrapper and unit on a deleted mise" 0 \
  "FAIL mise-binary: $f/data/shims/fnox -> $f/gone/mise, $f/data/command-wrappers/bin/cargo -> $f/gone/mise, dev.mise.mise-history.service runs $f/gone/mise"

f=$(fixture extra)
stub "$f/other" mise ':'
check "$f" "$f/home/.local/bin:$f/other"
expect "a third mise no package owns" 0 "FAIL mise-binary: extra mise $f/other/mise"

f=$(fixture missing)
rm "$f/home/.local/bin/mise"
check "$f"
expect "own mise missing" 0 "FAIL mise-binary: no ~/.local/bin/mise"

exit $failures
