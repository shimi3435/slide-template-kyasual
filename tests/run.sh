#!/usr/bin/env bash
# Build each tests/*.tex for each aspect ratio and check the results.
#
# For every build, fails when
#   - the build fails;
#   - the footer warnings ("Footer <region> on frame <n>") differ from the
#     file's "% expect-warnings:" line, counted one by one;
#   - the log has an Overfull \hbox or \vbox;
#   - in the PDF text (pdftotext), a page marked EXPECTFOOTER has no footer,
#     a page marked EXPECTNOFOOTER has one, or a page has neither mark.
#     The footer is recognized by its frame number "<n>/<total>".
#
# What these checks do not cover (the layout of the footer, the look of
# \alert, ...) is noted in the comments of each test file; check it by eye in
# the PDFs left in tests/build/.
set -u
cd "$(dirname "$0")/.."

out=tests/build
ratios="43 169 1610"
mkdir -p "$out"

if ! command -v pdftotext > /dev/null; then
  echo "make test needs pdftotext (poppler-utils)" >&2
  exit 2
fi

status=0
for src in tests/*.tex; do
  name=$(basename "$src" .tex)
  expected=$(sed -n 's/^% expect-warnings://p' "$src" | tr ' ' '\n' | grep . | sort | tr '\n' ' ')
  for ratio in $ratios; do
    job=$name-$ratio
    log=$out/$job.log
    pdf=$out/$job.pdf
    fail() { echo "FAIL [$job] $*"; ok=0; }
    ok=1

    # three passes: total frames, and title pages placed with remember picture
    for pass in 1 2 3; do
      if ! xelatex -interaction=nonstopmode -halt-on-error \
          -output-directory="$out" -jobname="$job" \
          "\def\testaspectratio{$ratio}\input{$src}" > /dev/null 2>&1; then
        fail "build failed, see $log"
        break
      fi
    done

    if [ $ok = 1 ]; then
      got=$(tr -d '\n' < "$log" | grep -o 'Footer [a-z]* on frame [0-9]*' \
            | awk '{ print $2 "@" $5 }' | sort | tr '\n' ' ')
      [ "$got" = "$expected" ] \
        || fail "footer warnings: got '$got', expected '$expected'"

      overfull=$(grep 'Overfull \\[hv]box' "$log")
      [ -z "$overfull" ] || fail "$(printf 'overfull boxes:\n%s' "$overfull")"

      pages=$(pdfinfo "$pdf" | awk '/^Pages:/ { print $2 }')
      for page in $(seq 1 "$pages"); do
        text=$(pdftotext -f "$page" -l "$page" -layout "$pdf" -)
        footer=0
        echo "$text" | grep -Eq '(^|[^0-9/])[0-9]+/[0-9]+([^0-9/]|$)' && footer=1
        if echo "$text" | grep -qw EXPECTFOOTER; then
          [ $footer = 1 ] || fail "page $page: footer expected but not found"
        elif echo "$text" | grep -qw EXPECTNOFOOTER; then
          [ $footer = 0 ] || fail "page $page: footer found but not expected"
        else
          fail "page $page: not marked with \\expectfooter or \\expectnofooter"
        fi
      done
    fi

    if [ $ok = 1 ]; then
      echo "ok   [$job] $pdf"
    else
      status=1
    fi
  done
done

exit $status
