#!/usr/bin/env bash
# Test tests/check-log.sh against the logs in tests/check-log/:
#   ok-*.log    must pass (exit 0);
#   fail-*.log  must fail (exit 1), with a FAIL line;
#   error-*.log must be rejected as unreadable (exit 2).
# A <name>.blg next to a log is read by check-log.sh as its Biber log, and a
# <name>.bcf marks a document that uses Biber (its .blg is then required).
# The logs in tests/check-log/require-biber/ are checked with --require-biber
# (as make check does), with the same naming.
# Also checks that a missing log and a directory are rejected (exit 2).
set -u
cd "$(dirname "$0")/.."

dir=tests/check-log
status=0
count=0

# expect <exit status> <log> [check-log.sh option]
expect() {
  local want=$1 log=$2 out got
  out=$(./tests/check-log.sh ${3:+"$3"} "$log" 2>&1)
  got=$?
  count=$((count + 1))
  if [ "$got" != "$want" ]; then
    echo "FAIL [$log] exit $got, expected $want"
    printf '%s\n' "$out" | sed 's/^/     /'
    status=1
  elif [ "$want" = 1 ] && ! grep -q '^FAIL ' <<< "$out"; then
    echo "FAIL [$log] exit 1 without a FAIL line"
    status=1
  else
    echo "ok   [$log${3:+ $3}] exit $got"
  fi
}

for log in "$dir"/ok-*.log; do expect 0 "$log"; done
for log in "$dir"/fail-*.log; do expect 1 "$log"; done
for log in "$dir"/error-*.log; do expect 2 "$log"; done
for log in "$dir"/require-biber/ok-*.log; do expect 0 "$log" --require-biber; done
for log in "$dir"/require-biber/fail-*.log; do expect 1 "$log" --require-biber; done
for log in "$dir"/require-biber/error-*.log; do expect 2 "$log" --require-biber; done

tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/directory.log"
touch "$tmp/directory.log/x"
expect 2 "$tmp/directory.log"
expect 2 "$tmp/missing.log"
cp "$dir/ok-clean.log" "$tmp/blg-directory.log"
mkdir "$tmp/blg-directory.blg"
expect 2 "$tmp/blg-directory.log"

if [ "$count" -lt 10 ]; then
  echo "FAIL only $count cases in $dir"
  status=1
fi
exit $status
