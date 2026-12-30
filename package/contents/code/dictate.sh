#!/bin/bash
# Records the microphone, then copies or pastes what was said.
#   dictate.sh status                          0 when set up, 3 when not
#   dictate.sh record <es|en|it|pt> <paste|copy>
#   dictate.sh stop                            ends the recording under way
# `record` prints the text. Exit codes: 3 not set up, 4 no speech heard,
# 5 already recording, 7 copied but not pasted.
here=$(cd "$(dirname "$0")" && pwd)
data="${XDG_DATA_HOME:-$HOME/.local/share}/kde-tinyasr"
run="${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"
pidfile="$run/kde-tinyasr.pid"
max_seconds=600

recorder() { # the pid of the recording under way, if any
  local pid
  pid=$(cat "$pidfile" 2>/dev/null) || return 1
  [ "$(cat "/proc/$pid/comm" 2>/dev/null)" = timeout ] && echo "$pid"
}

case "$1" in
  status)
    [ -f "$data/.ready" ] || exit 3
    exit 0
    ;;
  stop)
    # The person may press again before the microphone is open.
    for _ in $(seq 20); do
      pid=$(recorder) && { kill "$pid"; exit 0; }
      sleep 0.1
    done
    exit 0
    ;;
  record) language="${2:-en}"; finish="${3:-copy}" ;;
  *) echo "usage: dictate.sh status | record <language> <paste|copy> | stop" >&2; exit 2 ;;
esac

[ -f "$data/.ready" ] || exit 3
recorder >/dev/null && exit 5

# Recordings left by a run that was killed; newer ones may be in use.
find "$run" -maxdepth 1 -type d -name 'kde-tinyasr.*' -mmin +15 -exec rm -rf {} + 2>/dev/null

folder=$(mktemp -d "$run/kde-tinyasr.XXXXXX") || exit 1
trap 'rm -rf "$folder" "$pidfile"' EXIT
wav="$folder/voice.wav"

# setpriv: the microphone closes even if this script is killed.
setpriv --pdeathsig TERM timeout "$max_seconds" \
  pw-record --rate 16000 --channels 1 --format s16 "$wav" &
echo $! > "$pidfile"
wait $!
rm -f "$pidfile"

[ -s "$wav" ] || { echo "nothing was recorded" >&2; exit 1; }
python="$data/venv/bin/python"
text=$("$python" -I "$here/transcribe.py" "$data" "$wav" "$language" 2>"$folder/errors") ||
  { tail -5 "$folder/errors" >&2; exit 1; }
[ -n "$text" ] || exit 4
printf '%s\n' "$text"
printf '%s ' "$text" | "$python" -I "$here/deliver.py" "$finish" "$data/token"
