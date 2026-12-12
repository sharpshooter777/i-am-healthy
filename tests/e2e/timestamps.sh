#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# vm-core --timestamps: every event line starts with a wall-clock time and
# the summary does not. hr-bridge replays the made-up session's strap log,
# four times faster than life.
#
# usage: timestamps.sh <bin dir> <strap log>
set -eu
bin=$1
strap=$2
port=56013
out=timestamps-test.out

"$bin/hr-bridge" replay "$strap" --port "$port" --speed 4 >/dev/null 2>&1 &
hr_pid=$!
trap 'kill "$hr_pid" 2>/dev/null || true' EXIT
sleep 1

"$bin/vm-core" --hr-client "127.0.0.1:$port" --timestamps --seconds 6 >"$out"

stamped=$(grep -c -E '^[0-9]{10}\.[0-9]{6} hr +[0-9]+ bpm ' "$out" || true)
bare=$(grep -c -E '^(hr |hr-client: )' "$out" || true)
summary=$(grep -c -E '^hr-client summary$' "$out" || true)
echo "stamped sample lines $stamped, unstamped event lines $bare, summary lines $summary"
[ "$stamped" -ge 5 ] && [ "$bare" -eq 0 ] && [ "$summary" -eq 1 ]
