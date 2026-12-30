#!/bin/bash
# What the global shortcut runs: dictate.sh <es|en|it|pt>
# First press: records. Second press: stops, transcribes and pastes the text
# in the active window, as if it had been typed there.
here=$(cd "$(dirname "$0")" && pwd)
data=$(dirname "$here")
run="${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"
pidfile="$run/kde-tinyasr.pid"
language="${1:-en}"
max_seconds=600

case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in
  es*) title="Dictado por voz"
       recording="● Grabando. Presione el atajo otra vez para terminar."
       transcribing="Transcribiendo…"
       silence="No se oyó nada."
       copied="No se pudo pegar. El texto está copiado: presione Ctrl+V."
       failed="Falló el dictado:" ;;
  *)   title="Voice dictation"
       recording="● Recording. Press the shortcut again to finish."
       transcribing="Transcribing…"
       silence="No speech heard."
       copied="Could not paste. The text is copied: press Ctrl+V."
       failed="Dictation failed:" ;;
esac

notice=0
show() { # <milliseconds, 0 = until replaced> <text>: replaces the previous notice
  notice=$(notify-send -p -r "$notice" -a "$title" -i audio-input-microphone -t "$1" -- "$title" "$2") || notice=0
}
hide() {
  [ "${notice:-0}" = 0 ] || busctl --user call org.freedesktop.Notifications \
    /org/freedesktop/Notifications org.freedesktop.Notifications CloseNotification u "$notice" >/dev/null 2>&1
}

# Whoever holds the lock is dictating; any other press asks it to finish.
exec 9>"$run/kde-tinyasr.lock"
if ! flock -n 9; then
  pid=$(cat "$pidfile" 2>/dev/null)
  [ -n "$pid" ] && [ "$(cat "/proc/$pid/comm" 2>/dev/null)" = timeout ] && kill "$pid"
  exit 0
fi

# Recordings left by a run that was killed: the lock says no one uses them.
rm -rf "$run"/kde-tinyasr.voice.*
folder=$(mktemp -d "$run/kde-tinyasr.voice.XXXXXX") || exit 1
trap 'rm -rf "$folder" "$pidfile"' EXIT
trap 'hide; exit 1' TERM INT HUP
wav="$folder/voice.wav"

# setpriv: the microphone closes even if this script is killed.
setpriv --pdeathsig TERM timeout "$max_seconds" \
  pw-record --rate 16000 --channels 1 --format s16 "$wav" 2>"$folder/errors" 9>&- &
recorder=$!
echo "$recorder" > "$pidfile"
show 0 "$recording"
wait "$recorder"
rm -f "$pidfile"
show 0 "$transcribing"

fail() {
  tail -5 "$folder/errors" >&2
  show 10000 "$failed $(tail -1 "$folder/errors")"
  exit 1
}

[ -s "$wav" ] || fail
python="$data/venv/bin/python"
text=$("$python" -I "$here/transcribe.py" "$data" "$wav" "$language" 2>"$folder/errors") || fail
[ -n "$text" ] || { show 3000 "$silence"; exit 0; }

# The notice goes first, so that nothing is over the window that gets the text.
hide
printf '%s ' "$text" | "$python" -I "$here/deliver.py" paste "$data/token" 2>"$folder/errors"
case $? in
  0) ;;
  7) cat "$folder/errors" >&2; notice=0; show 10000 "$copied" ;;
  *) notice=0; fail ;;
esac
