#!/usr/bin/env bash
# Tests for mise/health's mise-binary check, against fixture dirs: one mise
# owned by pacman, and every shim, wrapper and dev.mise.* unit pointing at it.
set -u

# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

# fixture: $work/<name> with a stub mise (prints nothing), shims, a wrapper and
# a watcher unit all pointing at it, and a pacman stub that owns it.
fixture() {
  local f=$work/$1
  mkdir -p "$f/home" "$f/sys" "$f/data/shims" "$f/data/command-wrappers/bin" \
    "$f/config/systemd/user"
  stub "$f/sys" mise ':'
  stub "$f/sys" pacman "[[ \$2 == $f/sys/mise ]] && echo mise-bin || exit 1"
  ln -s "$f/sys/mise" "$f/data/shims/fnox"
  ln -s "$f/sys/mise" "$f/data/command-wrappers/bin/cargo"
  printf '[Service]\nExecStart=%s dot watch\n' "$f/sys/mise" \
    >"$f/config/systemd/user/dev.mise.mise-history.service"
  echo "$f"
}

# check <fixture> [extra PATH dir first]: run mise/health, keep only mise-binary.
check() {
  local f=$1 path=$f/sys:$(toolbox)
  [[ -n ${2:-} ]] && path=$2:$path
  run env -i HOME="$f/home" PATH="$path" MISE_DATA_DIR="$f/data" \
    XDG_CONFIG_HOME="$f/config" bash "$repo/mise/health"
  out=$(grep 'mise-binary' <<<"$out")
  rc=0
}

f=$(fixture good)
check "$f"
expect "one pacman mise, everything points at it" 0 "ok mise-binary: $f/sys/mise (mise-bin)"

f=$(fixture second)
mkdir -p "$f/local"
stub "$f/local" mise ':'
check "$f" "$f/local"
refute "second mise on PATH is not ok" "ok mise-binary"
# The stray copy comes first, so it is what runs: everything pointing at the
# pacman one is flagged too.
expect "second mise on PATH shadows the pacman one" 0 \
  "FAIL mise-binary: second mise $f/sys/mise, $f/local/mise not owned by a package, $f/data/shims/fnox -> $f/sys/mise, $f/data/command-wrappers/bin/cargo -> $f/sys/mise, dev.mise.mise-history.service runs $f/sys/mise"

f=$(fixture orphan)
ln -sfn "$f/gone/mise" "$f/data/shims/fnox"
ln -sfn "$f/gone/mise" "$f/data/command-wrappers/bin/cargo"
printf '[Service]\nExecStart=%s dot watch\n' "$f/gone/mise" \
  >"$f/config/systemd/user/dev.mise.mise-history.service"
check "$f"
expect "shim, wrapper and unit on a deleted mise" 0 \
  "FAIL mise-binary: $f/data/shims/fnox -> $f/gone/mise, $f/data/command-wrappers/bin/cargo -> $f/gone/mise, dev.mise.mise-history.service runs $f/gone/mise"

f=$(fixture unowned)
stub "$f/sys" pacman 'exit 1'
check "$f"
expect "binary no package owns" 0 "FAIL mise-binary: $f/sys/mise not owned by a package"

exit $failures
