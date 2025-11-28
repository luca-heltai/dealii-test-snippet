#!/usr/bin/env bash
# fix_golden_outputs.sh
# Scan a deal.II LastTest.log for DIFF failures and optionally replace golden outputs.

set -euo pipefail

LOG_DEFAULT="./Testing/Temporary/LastTest.log"
LOG="$LOG_DEFAULT"
AUTO_YES=false
DRY_RUN=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [options] [PATH/TO/LastTest.log]

Options:
  -y, --yes       Replace without prompting (non-interactive).
  -n, --dry-run   Show what would be done, but do not copy files.
  -f, --log FILE  Explicit path to LastTest.log (default: ${LOG_DEFAULT})

Examples:
  $(basename "$0")                               # use default path
  $(basename "$0") -f /path/to/LastTest.log      # explicit log
  $(basename "$0") --yes                         # accept all replacements
  $(basename "$0") --dry-run                     # preview actions only
EOF
}

# --- Parse CLI args ---------------------------------------------------------
if [[ $# -eq 0 ]]; then
  : # use defaults
else
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -y|--yes) AUTO_YES=true; shift ;;
      -n|--dry-run) DRY_RUN=true; shift ;;
      -f|--log)
        [[ $# -ge 2 ]] || { echo "error: missing argument for $1"; exit 1; }
        LOG="$2"; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) LOG="$1"; shift ;;
    esac
  done
fi

if [[ ! -f "$LOG" ]]; then
  echo "error: LastTest.log not found: $LOG"
  exit 1
fi

# --- Extract (test, source, result) triples from the log --------------------
# We look for lines like:
#   <test_name>: DIFF failed. ------ Source: /path/to/golden.output
#   <test_name>: DIFF failed. ------ Result: /path/to/current/output
#
# We pair Source and Result for the same <test_name>. We also dedupe by Source
# so we don't ask twice if multiple tests share the same golden file.
triples=$(
  awk '
    # capture Source and Result for each test, keyed by test name
    /: DIFF failed\./ && /Source:/ {
      # test name is everything up to the first colon
      split($0, parts, ":");
      test = parts[1];
      i = index($0, "Source: ");
      src = substr($0, i + 8);
      gsub(/^[ \t]+|[ \t]+$/, "", src);
      source_by_test[test] = src;
    }
    /: DIFF failed\./ && /Result:/ {
      split($0, parts, ":");
      test = parts[1];
      i = index($0, "Result: ");
      res = substr($0, i + 8);
      gsub(/^[ \t]+|[ \t]+$/, "", res);
      src = source_by_test[test];
      if (src != "") {
        if (!(src in seen_src)) {
          print test "\t" src "\t" res;
          seen_src[src] = 1; # de-duplicate by golden file
        }
        delete source_by_test[test];
      }
    }
  ' "$LOG"
)

if [[ -z "$triples" ]]; then
  echo "No DIFF failures with Source/Result pairs found in: $LOG"
  exit 0
fi

# --- Color definitions ------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# --- Iterate and prompt/copy ------------------------------------------------

while IFS=$'\t' read -r test_name src_path res_path; do
  [[ -n "$test_name" ]] || continue

  echo
  echo -e "DIFF failed: ${BLUE}$test_name${NC}"
  echo -e "  Source (golden): ${RED}$src_path${NC}"
  echo -e "  Result (new)   : ${GREEN}$res_path${NC}"

  if [[ ! -e "$res_path" ]]; then
    echo -e "  ${RED}! Skipping: Result path does not exist.${NC}"
    continue
  fi

  # Ensure destination directory exists
  dest_dir="$(dirname "$src_path")"
  if [[ ! -d "$dest_dir" ]]; then
    echo "  ~ Creating directory: $dest_dir"
    if ! $DRY_RUN; then
      mkdir -p "$dest_dir"
    fi
  fi

  # Ask the user unless auto-yes
  proceed="n"
  if $AUTO_YES; then
    proceed="y"
  else
    read -r -p "  Replace golden with result? [y/N] " reply </dev/tty
    case "${reply:-}" in
      y|Y|yes|YES) proceed="y" ;;
      *) proceed="n" ;;
    esac
  fi

  if [[ "$proceed" == "y" ]]; then
    echo -e "  - Copying:"
    echo -e "      ${GREEN}$res_path${NC}"
    echo -e "        -> ${RED}$src_path${NC}"
    if ! $DRY_RUN; then
      # Use cp -p to preserve mode/timestamps; fall back if needed
      cp -p "$res_path" "$src_path" 2>/dev/null || cp "$res_path" "$src_path"
    fi
    echo -e "  ${GREEN}✓ Updated.${NC}"
  else
    echo -e "  ${YELLOW}• Skipped.${NC}"
  fi

done <<< "$triples"

echo
echo "Done."