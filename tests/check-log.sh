#!/usr/bin/env bash
# Check the log of a finished build (used by make check and make test).
#
# Usage: tests/check-log.sh <file.log>
#
# Fails (exit 1) when the log has
#   - an Overfull \hbox or \vbox;
#   - an undefined or multiply defined reference or citation;
#   - a request to run LaTeX or Biber again (the build has not settled);
#   - a character missing from its font ("Missing character"), which is left
#     out of the PDF (for example Japanese text set in italics).
# Exit 2 when the log cannot be read.
#
# Footer warnings of the kyasual theme ("Package kyasual Warning") are shown
# as notes but do not fail the check.
set -u

if [ $# -ne 1 ]; then
  echo "usage: $0 <file.log>" >&2
  exit 2
fi
log=$1
if [ ! -r "$log" ] || [ ! -s "$log" ]; then
  echo "FAIL cannot read $log" >&2
  exit 2
fi

# Warning lines of the log, with the continuation lines of each warning
# (LaTeX indents them) joined to it.
warnings=$(awk '
  /^(LaTeX|Package [A-Za-z]+) Warning:/ { if (w != "") print w; w = $0; next }
  w != "" && /^\([A-Za-z]+\) / { sub(/^\([A-Za-z]+\) +/, " "); w = w $0; next }
  { if (w != "") print w; w = "" }
  END { if (w != "") print w }' "$log")

problems=$(
  grep -E '^Overfull \\[hv]box' "$log"
  grep -E '^Missing character:' "$log"
  echo "$warnings" | grep -E \
    -e '^LaTeX Warning: (Reference|Citation) .* undefined' \
    -e '^LaTeX Warning: There were (undefined|multiply-defined)' \
    -e '^LaTeX Warning: Label .* multiply defined' \
    -e '^LaTeX Warning: Label\(s\) may have changed' \
    -e '^Package biblatex Warning: Please \(re\)run'
)

echo "$warnings" | grep '^Package kyasual Warning:' | sed 's/^/note: /'

if [ -n "$problems" ]; then
  echo "$problems" | sed "s|^|FAIL [$log] |"
  exit 1
fi
echo "ok   [$log]"
