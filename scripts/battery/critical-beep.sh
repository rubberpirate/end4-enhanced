#!/usr/bin/env bash
# Quiet looping laptop alarm for critical battery.
# Plays as its own mixed stream so other audio and sink settings stay untouched.
set -euo pipefail

SOUND="${1:-}"
# ffplay volume is 0-100. Keep this modest so the alarm stays quiet.
PLAY_VOLUME=28

need() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "missing $1" >&2
        exit 1
    }
}

self_check() {
    need ffplay
    [[ -f "$SOUND" ]]
    [[ "$PLAY_VOLUME" -le 35 ]]
    echo "critical-beep self-check ok"
}

if [[ "${1:-}" == "--self-check" ]]; then
    SOUND="${2:-}"
    self_check
    exit 0
fi

need ffplay
[[ -n "$SOUND" && -f "$SOUND" ]]

player_pid=""
cleanup() {
    trap - EXIT INT TERM
    if [[ -n "$player_pid" ]]; then
        kill -TERM "$player_pid" >/dev/null 2>&1 || true
    fi
    exit 0
}
trap cleanup EXIT INT TERM

while true; do
    # Keep this stream from rewriting sink volume or other players.
    PULSE_PROP='module-stream-restore.restore=false' \
        ffplay -nodisp -autoexit -volume "$PLAY_VOLUME" "$SOUND" >/dev/null 2>&1 &
    player_pid=$!
    wait "$player_pid" || true
    player_pid=""
    sleep 0.35
done
