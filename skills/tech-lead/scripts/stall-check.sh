#!/bin/sh
# stall-check.sh — list task status files that stopped moving.
#
# Usage: stall-check.sh <state-dir> [minutes]
#   <state-dir>  directory holding <task>.status files (e.g. .worktrees/state)
#   [minutes]    staleness threshold, default 30
#
# A status file is reported when it has not changed for longer than the threshold
# and its last line is not a settled state:
#   working:, rejected:, stalled:   -> "agent"  (the worker should be moving)
#   done:, blocked:, needs-decision: -> "lead"   (a verdict or decision is owed)
#   accepted:                        -> settled, never reported
#   paused: ... until <ISO>          -> reported only after that time has passed
#
# A leading ISO 8601 timestamp on the line is ignored. A task closed without an
# accepted: line keeps being reported: append the verdict.
#
# Exit codes: 0 nothing stale, 1 stale files listed, 2 usage error.

set -u

dir=${1:-}
limit=${2:-30}

if [ -z "$dir" ] || [ ! -d "$dir" ]; then
  echo "usage: stall-check.sh <state-dir> [minutes]" >&2
  exit 2
fi
case $limit in
  ''|*[!0-9]*) echo "minutes must be a whole number" >&2; exit 2 ;;
esac

# mtime in epoch seconds. GNU stat first: on GNU coreutils `stat -f %m <file>` is the
# *filesystem* form and exits 0 with a filesystem report, so trying BSD first silently
# yields garbage instead of falling through. Validate that the answer is numeric.
mtime() {
  for fmt in '-c %Y' '-f %m'; do
    # shellcheck disable=SC2086 # $fmt is a two-word format flag on purpose.
    v=$(stat $fmt "$1" 2>/dev/null) || continue
    case $v in ''|*[!0-9]*) continue ;; esac
    printf '%s' "$v"
    return 0
  done
  return 1
}

now=$(date +%s)
found=0

for f in "$dir"/*.status; do
  [ -f "$f" ] || continue
  age=$(( (now - $(mtime "$f")) / 60 ))
  [ "$age" -gt "$limit" ] || continue

  # Last non-empty line, without an optional leading ISO 8601 timestamp.
  last=$(grep -v '^[[:space:]]*$' "$f" | tail -n 1 |
    sed 's/^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9:.]*Z*[[:space:]]*//')
  case $last in
    accepted:*) continue ;;
    paused:*)
      until_ts=$(printf '%s\n' "$last" | sed -n 's/.*until[[:space:]]*\([0-9T:Z+-]*\).*/\1/p')
      if [ -n "$until_ts" ]; then
        # ISO 8601 timestamps in UTC compare correctly as strings.
        nowiso=$(date -u +%Y-%m-%dT%H:%M:%SZ)
        [ "$nowiso" \< "$until_ts" ] && continue
      fi
      owner=agent ;;
    done:*|blocked:*|needs-decision:*) owner=lead ;;
    *) owner=agent ;;
  esac

  printf '%s\t%sm\t%s\t%s\n' "$(basename "$f" .status)" "$age" "$owner" "$last"
  found=1
done

exit "$found"
