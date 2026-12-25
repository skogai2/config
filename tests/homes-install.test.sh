#!/usr/bin/env bash
# Tests for mise/homes/install and the deploy/ config it loads: every file in
# machine/ is placed by deploy/, versions named in both agree, usage errors.
set -u

# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"
homes=$repo/mise/homes

while IFS= read -r f; do
  run grep -hF "\"/etc/mise/$f\" = { source = \"../machine/$f\"" "$homes"/deploy/*.toml
  if [[ $rc == 0 ]]; then pass "deploy/ places $f"; else fail "deploy/ places $f"; fi
done < <(cd "$homes/machine" && find . -type f | sed 's#^\./##' | sort)

# version <tool> <file>: from `tool = "1"`, `tool = { version = "1"` or `"tool[opt]" = "1"`.
version() { sed -nE "s/^\"?$1(\[[^]]*\])?\"? = (\{ version = )?\"([^\"]+)\".*/\3/p" "$2"; }
roottools=$(sed -n '/^\[bootstrap\.tools\.root\.tools\]/,/^$/p' "$homes/deploy/config.toml" | sed -nE 's/^"?([a-z-]+).*=.*/\1/p')
out=$roottools
if [[ -n $roottools ]]; then pass "deploy/ names root's tools"; else fail "deploy/ names root's tools"; fi
for t in $roottools; do
  a=$(version "$t" "$homes/deploy/config.toml") b=$(version "$t" "$homes/machine/config.toml")
  out="deploy '$a', machine '$b'"
  if [[ -n $a && $a == "$b" ]]; then pass "$t: same version in both"; else fail "$t: same version in both"; fi
done

run "$homes/install"
expect "no parts" 2 "install: name the parts this machine has, e.g. omarchy workstation"
run "$homes/install" nope
expect "unknown part" 2 "install: no $homes/machine/config.nope.toml"

exit "$failures"
