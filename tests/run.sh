#!/usr/bin/env bash
# Build each tests/*.tex for each aspect ratio and check the results.
#
# For every build, fails when
#   - the build fails, or its log or PDF cannot be read;
#   - the footer warnings ("Footer <region> on frame <n>") differ from the
#     file's "% expect-warnings:" line, counted one by one;
#   - the log has an Overfull \hbox or \vbox;
#   - the PDF has no pages, or a page cannot be read;
#   - a page marked EXPECTFOOTER has no footer, a page marked EXPECTNOFOOTER
#     has one, or a page has neither or both marks. The footer is recognized
#     by its frame number "<n>/<total>", read (pdftotext) only from the
#     bottom right corner of the page, where the footer puts it.
#
# What these checks do not cover (the layout of the footer, the look of
# \alert, ...) is noted in the comments of each test file; check it by eye in
# the PDFs left in tests/build/.
set -u
cd "$(dirname "$0")/.."

out=tests/build
ratios="43 169 1610"

for tool in xelatex pdfinfo pdftotext; do
  if ! command -v "$tool" > /dev/null; then
    echo "make test needs $tool (pdfinfo and pdftotext are in poppler-utils)" >&2
    exit 2
  fi
done
mkdir -p "$out" || exit 2

# Check one build; prints a line per problem, and nothing when it is fine.
check() {
  local src=$1 log=$2 pdf=$3

  if [ ! -r "$log" ] || [ ! -s "$log" ]; then
    echo "cannot read $log"; return
  fi
  if [ ! -r "$pdf" ] || [ ! -s "$pdf" ]; then
    echo "cannot read $pdf"; return
  fi

  local expected got
  expected=$(sed -n 's/^% expect-warnings://p' "$src" | tr ' ' '\n' | grep . | sort | tr '\n' ' ')
  got=$(tr -d '\n' < "$log" | grep -o 'Footer [a-z]* on frame [0-9]*' \
        | awk '{ print $2 "@" $5 }' | sort | tr '\n' ' ')
  [ "$got" = "$expected" ] \
    || echo "footer warnings: got '$got', expected '$expected'"

  grep 'Overfull \\[hv]box' "$log" | sed 's/^/overfull box: /'

  local info pages width height
  if ! info=$(pdfinfo "$pdf" 2> /dev/null); then
    echo "pdfinfo failed on $pdf"; return
  fi
  pages=$(echo "$info" | awk '/^Pages:/ { print $2 }')
  width=$(echo "$info" | awk '/^Page size:/ { printf "%d", $3 }')
  height=$(echo "$info" | awk '/^Page size:/ { printf "%d", $5 }')
  if ! [[ "$pages" =~ ^[1-9][0-9]*$ ]]; then
    echo "no pages in $pdf (got '$pages')"; return
  fi
  if ! [[ "$width" =~ ^[1-9][0-9]*$ && "$height" =~ ^[1-9][0-9]*$ ]]; then
    echo "cannot read the page size of $pdf"; return
  fi

  # bottom right corner, in points: right 30% of the width, bottom 0.8 cm
  local cx=$(( width * 7 / 10 )) cw=$(( width - width * 7 / 10 ))
  local ch=23 cy=$(( height - 23 ))

  local page text corner marks footer
  for page in $(seq 1 "$pages"); do
    if ! text=$(pdftotext -f "$page" -l "$page" -layout "$pdf" - 2> /dev/null); then
      echo "page $page: pdftotext failed"; continue
    fi
    if ! corner=$(pdftotext -f "$page" -l "$page" -x "$cx" -y "$cy" -W "$cw" -H "$ch" \
                    "$pdf" - 2> /dev/null); then
      echo "page $page: pdftotext failed on the footer corner"; continue
    fi
    footer=0
    echo "$corner" | grep -Eq '^[[:space:]]*[0-9]+/[0-9]+[[:space:]]*$' && footer=1
    # neither mark contains the other, so they are found even when pdftotext
    # joins them to the surrounding text
    marks=$(echo "$text" | grep -o 'EXPECTNOFOOTER\|EXPECTFOOTER' | sort -u | tr '\n' ' ')
    case "$marks" in
      "EXPECTFOOTER ")
        [ $footer = 1 ] || echo "page $page: footer expected but not found" ;;
      "EXPECTNOFOOTER ")
        [ $footer = 0 ] || echo "page $page: footer found but not expected" ;;
      "")
        echo "page $page: not marked with \\expectfooter or \\expectnofooter" ;;
      *)
        echo "page $page: marked with both \\expectfooter and \\expectnofooter" ;;
    esac
  done
}

status=0
count=0
for src in tests/*.tex; do
  name=$(basename "$src" .tex)
  for ratio in $ratios; do
    job=$name-$ratio
    log=$out/$job.log
    pdf=$out/$job.pdf
    rm -f "$log" "$pdf"
    problems=""
    # three passes: total frames, and title pages placed with remember picture
    for pass in 1 2 3; do
      if ! xelatex -interaction=nonstopmode -halt-on-error \
          -output-directory="$out" -jobname="$job" \
          "\def\testaspectratio{$ratio}\input{$src}" > /dev/null 2>&1; then
        problems="build failed, see $log"
        break
      fi
    done
    [ -n "$problems" ] || problems=$(check "$src" "$log" "$pdf")
    count=$((count + 1))
    if [ -z "$problems" ]; then
      echo "ok   [$job] $pdf"
    else
      echo "$problems" | sed "s/^/FAIL [$job] /"
      status=1
    fi
  done
done

if [ $count = 0 ]; then
  echo "FAIL no test files in tests/"
  status=1
fi
exit $status
