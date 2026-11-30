#!/usr/bin/env bash
# Build tests/kyasual-test.tex for each aspect ratio and check the build logs.
#
# Fails when
#   - the build fails,
#   - the footer warnings differ from the expected ones below, or
#   - a frame's content runs past the bottom of the frame (Overfull \vbox),
#     except on title page frames, whose template is taller than the text area.
#
# The PDFs are left in tests/build/ to check the layout by eye.
set -u
cd "$(dirname "$0")/.."

src=tests/kyasual-test.tex
out=tests/build
ratios="43 169 1610"
# footer regions expected to be scaled down a lot: <region>@<frame number>
expected="date@14 text@6"

mkdir -p "$out"
status=0

# \end{frame} lines of the frames that contain a title page
title_lines=$(awk '/\\maketitle|\\titlepage/ { t = 1 }
                   /\\end\{frame\}/ { if (t) print NR; t = 0 }' "$src")

for ratio in $ratios; do
  job=kyasual-test-$ratio
  log=$out/$job.log
  ok=1
  # two passes so that the total number of frames is known
  for pass in 1 2; do
    if ! xelatex -interaction=nonstopmode -halt-on-error \
        -output-directory="$out" -jobname="$job" \
        "\def\testaspectratio{$ratio}\input{$src}" > /dev/null 2>&1; then
      echo "FAIL [$ratio] build failed, see $log"
      ok=0
      break
    fi
  done
  if [ $ok = 1 ]; then
    got=$(grep -o 'Footer [a-z]* on frame [0-9]*' "$log" \
          | awk '{ print $2 "@" $5 }' | sort -u | tr '\n' ' ' | sed 's/ $//')
    if [ "$got" != "$expected" ]; then
      echo "FAIL [$ratio] footer warnings: got '$got', expected '$expected'"
      ok=0
    fi
    overfull=$(grep -o 'Overfull \\vbox ([0-9.]*pt too high) detected at line [0-9]*' "$log" \
               | while read -r line; do
                   n=${line##* }
                   echo "$title_lines" | grep -qx "$n" || echo "$line"
                 done)
    if [ -n "$overfull" ]; then
      echo "FAIL [$ratio] content runs past the bottom of a frame:"
      echo "$overfull" | sed 's/^/    /'
      ok=0
    fi
  fi
  if [ $ok = 1 ]; then
    echo "ok   [$ratio] $out/$job.pdf"
  else
    status=1
  fi
done

exit $status
