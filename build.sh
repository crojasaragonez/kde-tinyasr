#!/bin/bash
# Builds dist/kde-tinyasr-<version>.plasmoid. Needs msgfmt (gettext) and zip.
set -euo pipefail
cd "$(dirname "$0")"
id=$(sed -n 's/.*"Id": "\(.*\)".*/\1/p' package/metadata.json)
version=$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' package/metadata.json)

rm -rf package/contents/locale
for po in po/*.po; do
  folder="package/contents/locale/$(basename "$po" .po)/LC_MESSAGES"
  mkdir -p "$folder"
  msgfmt --check -o "$folder/plasma_applet_$id.mo" "$po"
done

mkdir -p dist
file="$PWD/dist/kde-tinyasr-$version.plasmoid"
rm -f "$file"
(cd package && zip -qr -X "$file" . -x '*__pycache__*')
echo "$file"
