#!/usr/bin/env bash
# Build each tests/style/*.tex once and check that
#   - the build succeeds;
#   - the bibliography files biblatex reads (the datasources in the .bcf) are
#     exactly the ones on the file's "% expect-datasources:" line;
#   - the log has no "Missing character" (text left out of the PDF).
set -u
cd "$(dirname "$0")/.."

out=tests/build
mkdir -p "$out" || exit 2
status=0
count=0

for src in tests/style/*.tex; do
  [ -e "$src" ] || continue
  job=style-$(basename "$src" .tex)
  log=$out/$job.log
  bcf=$out/$job.bcf
  rm -f "$log" "$bcf"
  count=$((count + 1))
  if ! xelatex -interaction=nonstopmode -halt-on-error \
      -output-directory="$out" -jobname="$job" "$src" > /dev/null 2>&1; then
    echo "FAIL [$job] build failed, see $log"
    status=1
    continue
  fi
  problems=""
  expected=$(sed -n 's/^% expect-datasources://p' "$src" | tr ' ' '\n' | grep . | sort | tr '\n' ' ')
  if [ ! -r "$bcf" ]; then
    problems+="cannot read $bcf"$'\n'
  else
    got=$(grep -o '<bcf:datasource[^>]*>[^<]*' "$bcf" | sed 's/.*>//' | sort | tr '\n' ' ')
    [ "$got" = "$expected" ] \
      || problems+="datasources: got '$got', expected '$expected'"$'\n'
  fi
  missing=$(grep '^Missing character' "$log")
  [ -z "$missing" ] || problems+="$missing"$'\n'
  if [ -z "$problems" ]; then
    echo "ok   [$job]"
  else
    printf '%s' "$problems" | sed "s/^/FAIL [$job] /"
    status=1
  fi
done

if [ $count = 0 ]; then
  echo "FAIL no test files in tests/style/"
  status=1
fi
exit $status
