#!/usr/bin/env bash
# Check the log of a finished build (used by make check and make test).
#
# Usage: tests/check-log.sh [--require-biber] <file.log>
#
# Fails (exit 1) when the log has
#   - an Overfull \hbox or \vbox;
#   - an undefined or multiply defined reference, citation or label;
#   - a request to run LaTeX or Biber again (the build has not settled);
#   - a character missing from its font ("Missing character"), which is left
#     out of the PDF;
# or when the Biber log next to it (<file>.blg) has
#   - an ERROR or FATAL message;
#   - a duplicate entry key (Biber keeps one of the entries and drops the
#     other, and LaTeX does not report it).
# Messages are recognized by the level field of a Biber log line
# ("[<n>] <source>> <LEVEL> - <message>"), not by text in the message.
#
# The .blg must be a readable, non-empty regular file with --require-biber
# (make check uses it: main.tex always uses Biber through sty/style.sty), and
# also when biblatex wrote <file>.bcf. latexmk does not run Biber again when
# only the .blg (or the .bcf and the .blg) was removed or emptied, so a
# missing .blg cannot be told from a clean one. Otherwise a missing .blg is
# fine.
#
# Exit 2 when the log is not a readable, non-empty regular file, the .blg is
# required but missing or empty, the .blg exists but cannot be read, or the
# check itself fails.
#
# Footer warnings of the kyasual theme ("Package kyasual Warning") and other
# Biber warnings are shown as notes but do not fail the check.
#
# tests/check-log-test.sh tests this script against tests/check-log/.
set -u

die() {
  echo "FAIL $*" >&2
  exit 2
}

require_biber=0
if [ "${1-}" = --require-biber ]; then
  require_biber=1
  shift
fi
if [ $# -ne 1 ]; then
  echo "usage: $0 [--require-biber] <file.log>" >&2
  exit 2
fi
log=$1
blg=${log%.log}.blg
bcf=${log%.log}.bcf

if [ ! -f "$log" ] || [ ! -r "$log" ] || [ ! -s "$log" ]; then
  die "cannot read $log (not a readable, non-empty regular file)"
fi
if { [ $require_biber = 1 ] || [ -e "$bcf" ]; } \
    && { [ ! -f "$blg" ] || [ ! -r "$blg" ] || [ ! -s "$blg" ]; }; then
  die "the Biber log $blg is missing or empty; run make clean, then build again"
fi
if [ -e "$blg" ] && { [ ! -f "$blg" ] || [ ! -r "$blg" ]; }; then
  die "cannot read $blg (not a readable regular file)"
fi

# grep_into <var> <grep args...>: append the matching lines to the variable
# <var>; stop with exit 2 when grep fails (status 2), not when nothing
# matches (status 1).
grep_into() {
  local var=$1 out status
  shift
  out=$(grep "$@")
  status=$?
  [ $status -le 1 ] || die "grep failed: grep $*"
  if [ -n "$out" ]; then
    printf -v "$var" '%s%s\n' "${!var}" "$out"
  fi
}

# print_prefixed <prefix> <lines>: print each line (ending in a newline) with
# the prefix.
print_prefixed() {
  [ -z "$2" ] || printf '%s' "$2" | sed "s|^|$1|"
}

# Warning lines of the log, with the continuation lines of each warning
# (LaTeX indents them) joined to it.
warnings=$(awk '
  /^(LaTeX|Package [A-Za-z]+) Warning:/ { if (w != "") print w; w = $0; next }
  w != "" && /^\([A-Za-z]+\) / { sub(/^\([A-Za-z]+\) +/, " "); w = w $0; next }
  { if (w != "") print w; w = "" }
  END { if (w != "") print w }' "$log") || die "awk failed on $log"

problems=""
notes=""
grep_into problems -E '^Overfull \\[hv]box' "$log"
grep_into problems -E '^Missing character:' "$log"
grep_into problems -E \
  -e '^LaTeX Warning: (Reference|Citation) .* undefined' \
  -e '^LaTeX Warning: There were (undefined|multiply-defined)' \
  -e '^LaTeX Warning: Label .* multiply defined' \
  -e '^LaTeX Warning: Label\(s\) may have changed' \
  -e '^Package biblatex Warning: Please (\(re\)run|rerun)' \
  <<< "$warnings"
grep_into notes -E '^Package kyasual Warning:' <<< "$warnings"

blg_problems=""
blg_warnings=""
blg_notes=""
if [ -e "$blg" ]; then
  level='^\[[0-9]+\] [^>]*> '
  grep_into blg_problems -E \
    -e "$level(ERROR|FATAL) - " -e "${level}WARN - Duplicate entry key" "$blg"
  grep_into blg_warnings -E "${level}WARN - " "$blg"
  if [ -n "$blg_warnings" ]; then
    grep_into blg_notes -v -E "${level}WARN - Duplicate entry key" \
      <<< "${blg_warnings%$'\n'}"
  fi
fi

print_prefixed "note: " "$notes"
print_prefixed "note: $blg: " "$blg_notes"

if [ -n "$problems$blg_problems" ]; then
  print_prefixed "FAIL [$log] " "$problems"
  print_prefixed "FAIL [$log] $blg: " "$blg_problems"
  exit 1
fi
echo "ok   [$log]"
