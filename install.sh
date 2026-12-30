#!/bin/bash
# Installs the dictation shortcut, Meta+Z, for this user: install.sh [es|en|it|pt]
# Needs no root. Running it again updates it.
set -euo pipefail
cd "$(dirname "$0")"
id=io.github.crojasaragonez.tinyasr
shares="${XDG_DATA_HOME:-$HOME/.local/share}"
data="$shares/kde-tinyasr"
meta_z=268435546 # Qt::META | Qt::Key_Z

language="${1:-${LANG:0:2}}"
case "$language" in
  es|en|it|pt) ;;
  *) [ $# -eq 0 ] || { echo "usage: install.sh [es|en|it|pt]" >&2; exit 2; }
     language=en ;;
esac
for command in notify-send busctl flock kbuildsycoca6; do
  command -v "$command" >/dev/null || { echo "Missing command: $command. See Requirements in the README." >&2; exit 1; }
done

[ -f "$data/.ready" ] || bash src/setup.sh
mkdir -p "$data/app" "$shares/applications"
install -m 755 src/dictate.sh "$data/app/"
install -m 644 src/transcribe.py src/deliver.py "$data/app/"

# Who has Meta+Z now? Never take it from something else.
owner=$(busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
  getGlobalShortcutsByKey i "$meta_z")
shortcut="X-KDE-Shortcuts=Meta+Z"
case "$owner" in
  "a(ssssssaiai) 0"|*"$id"*) taken= ;;
  *) taken=1; shortcut= ;;
esac

cat > "$shares/applications/$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Voice Dictation (TinyASR)
Name[es]=Dictado por voz (TinyASR)
Comment=Speak and get the text wherever the cursor is
Comment[es]=Hable y obtenga el texto donde esté el cursor
Exec="$data/app/dictate.sh" $language
Icon=audio-input-microphone
NoDisplay=true
StartupNotify=false
X-KDE-GlobalAccel-CommandShortcut=true
${shortcut}
EOF
kbuildsycoca6 >/dev/null 2>&1

if [ ! -f "$data/token" ]; then
  echo "KDE will ask for permission to control the keyboard. It is used only to paste."
  "$data/venv/bin/python" -I "$data/app/deliver.py" authorize "$data/token" ||
    echo "Without it, the text is copied and you paste it yourself." >&2
fi

if [ -n "$taken" ]; then
  echo "Installed, but Meta+Z already belongs to something else:"
  echo "  $owner"
  echo "Free it in System Settings > Keyboard > Shortcuts and run this again,"
  echo "or give 'Voice Dictation (TinyASR)' another shortcut there."
  exit 1
fi
echo "Ready. Press Meta+Z in any application, speak, and press it again. Language: $language"
