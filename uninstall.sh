#!/bin/bash
# Removes the shortcut, the program and the downloaded model.
set -euo pipefail
id=io.github.crojasaragonez.tinyasr
shares="${XDG_DATA_HOME:-$HOME/.local/share}"
rm -f "$shares/applications/$id.desktop"
rm -rf "$shares/kde-tinyasr"
busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
  unregister ss "$id.desktop" _launch >/dev/null || true
kbuildsycoca6 >/dev/null 2>&1
echo "Removed."
