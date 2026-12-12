#!/usr/bin/env bash
#
# Build and run the complete sample programs of "The Art of 64-Bit
# Assembly" Linux/Gas edition (source tree: AoA1Linux).
#
# Every source file that defines both asmMain and getTitle is a
# stand-alone program that links against the book's c.cpp driver.
# Files that are only fragments, that kept their MASM syntax, or that
# deliberately fault are listed in SKIP below and are not built.
#
# Usage: bash ci/linux.sh
#
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/AoA1Linux"
work="$root/build/linux"
input="$root/ci/input.txt"
mkdir -p "$work/bin"

# Not stand-alone Gas programs:
#   listing3-0, listing6-0, listing7-0  - chapter overview text, not code
#   listing4-1, listing4-4              - left in MASM syntax by the author
#   listing5-3                          - left in MASM syntax by the author
SKIP=" listing3-0 listing4-1 listing4-4 listing5-3 listing6-0 listing7-0 "

# Built and linked, but the INT64_MIN edge case at the end of the demo
# aborts on the current glibc, so it is not part of the run check.
RUN_SKIP=" listing9-14 "

total=0
built=0
failed_build=""
failed_run=""

record_fail() { # $1 = program, $2 = log file
  printf '\n--- %s ---\n' "$1"
  sed -n '1,25p' "$2"
  echo '  ... tail ...'
  tail -n 8 "$2"
}

echo "== Building and running Gas samples from $src"

# The listings use '.include "regs.inc"', which Gas resolves relative to
# the assembler's working directory, so assemble from inside the source tree.
cd "$src"

for file in *.s; do
  prog="$(basename "$file" .s)"
  case "$SKIP" in *" $prog "*) continue ;; esac
  grep -q 'asmMain' "$file" || continue
  grep -q 'getTitle' "$file" || continue

  total=$((total + 1))
  exe="$work/bin/$prog"

  if ! gcc -o "$exe" -fno-pie -no-pie c.cpp "$file" -lstdc++ \
        >"$work/$prog.build.log" 2>&1; then
    echo "BUILD FAIL: $prog"
    record_fail "$prog" "$work/$prog.build.log"
    failed_build="$failed_build $prog"
    continue
  fi
  built=$((built + 1))
  case "$RUN_SKIP" in *" $prog "*) echo "SKIP RUN (documented): $prog"; continue ;; esac

  stdinFile="$input"
  [ -f "$root/ci/inputs/$prog.txt" ] && stdinFile="$root/ci/inputs/$prog.txt"
  out="$work/$prog.out"
  timeout 25 "$exe" <"$stdinFile" >"$out" 2>&1
  rc=$?
  if [ $rc -ne 0 ]; then
    echo "RUN FAIL: $prog (exit $rc)"
    record_fail "$prog" "$out"
    failed_run="$failed_run $prog"
    continue
  fi
  if ! grep -q 'terminated' "$out" && ! grep -q 'Exception occurred' "$out"; then
    echo "RUN FAIL: $prog (missing driver banner)"
    record_fail "$prog" "$out"
    failed_run="$failed_run $prog"
  fi
done

# The pure syscall programs (chapter 16 stands in for the Win32 API
# versions) do not use the C++ driver and are linked without libc.
for prog in hw listing1-1 listing16-1 listing16-4; do
  total=$((total + 1))
  if ! gcc -nostdlib -no-pie -o "$work/bin/$prog" "$src/$prog.s" \
        >"$work/$prog.build.log" 2>&1; then
    echo "BUILD FAIL: $prog"
    record_fail "$prog" "$work/$prog.build.log"
    failed_build="$failed_build $prog"
    continue
  fi
  built=$((built + 1))
  timeout 25 "$work/bin/$prog" >"$work/$prog.out" 2>&1
  rc=$?
  if [ $rc -ne 0 ]; then
    echo "RUN FAIL: $prog (exit $rc)"
    record_fail "$prog" "$work/$prog.out"
    failed_run="$failed_run $prog"
  fi
done

echo
echo "Gas samples: $built/$total built"
[ -n "$failed_build" ] && echo "build failures:$failed_build"
[ -n "$failed_run" ] && echo "run failures:$failed_run"

if [ -n "$failed_build$failed_run" ]; then
  exit 1
fi
echo "All Gas samples built and ran successfully."