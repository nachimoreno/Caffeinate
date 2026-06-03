#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Keep the machine awake using macOS caffeinate.

Options:
  -t SECONDS   Stay awake for this many seconds
  -m MINUTES   Stay awake for this many minutes
  -h HOURS     Stay awake for this many hours
  -d           Also prevent display from sleeping (default: only prevents idle sleep)
  --help       Show this help

Examples:
  $(basename "$0")              # Stay awake indefinitely (Ctrl+C to stop)
  $(basename "$0") -m 30        # Stay awake for 30 minutes
  $(basename "$0") -h 2 -d      # Stay awake 2 hours, keep display on
EOF
}

SECONDS_ARG=""
DISPLAY=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t) SECONDS_ARG="$2"; shift 2 ;;
    -m) SECONDS_ARG=$(( $2 * 60 )); shift 2 ;;
    -h) SECONDS_ARG=$(( $2 * 3600 )); shift 2 ;;
    -d) DISPLAY=true; shift ;;
    --help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

FLAGS="-i"  # prevent idle sleep
[[ "$DISPLAY" == true ]] && FLAGS="$FLAGS -d"

if [[ -n "$SECONDS_ARG" ]]; then
  FLAGS="$FLAGS -t $SECONDS_ARG"
  duration_msg="${SECONDS_ARG}s"
  if (( SECONDS_ARG >= 3600 )); then
    duration_msg="$((SECONDS_ARG / 3600))h $(( (SECONDS_ARG % 3600) / 60 ))m"
  elif (( SECONDS_ARG >= 60 )); then
    duration_msg="$((SECONDS_ARG / 60))m $((SECONDS_ARG % 60))s"
  fi
  echo "Keeping awake for ${duration_msg}. Press Ctrl+C to cancel."
else
  echo "Keeping awake indefinitely. Press Ctrl+C to stop."
fi

[[ "$DISPLAY" == true ]] && echo "Display sleep: prevented" || echo "Display sleep: allowed"

# shellcheck disable=SC2086
caffeinate $FLAGS
echo "Done."
