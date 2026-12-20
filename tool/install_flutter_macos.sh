#!/usr/bin/env bash
set -euo pipefail
[[ "$(uname -s)" == Darwin ]] || { echo 'macOS only'; exit 1; }
dest="$HOME/development"
if [[ -e "$dest/flutter" ]]; then
  echo "Existing $dest/flutter left untouched."
  exit 1
fi
case "$(uname -m)" in
  arm64) archive=flutter_macos_arm64_3.32.8-stable.zip
    hash=21ae58e8cf814b3d2f632f92b6ce03ead031823c944aa2f281e26e58d2122dc9 ;;
  x86_64) archive=flutter_macos_3.32.8-stable.zip
    hash=8bc345f85565346a02b2afa190a58bba5f1ee17aa64233f595c4e8e319efa23d ;;
  *) exit 1 ;;
esac
mkdir -p "$dest"
temp="$(mktemp -d "$dest/rush-sdk.XXXXXX")"
cd "$temp"
curl --fail --location --retry 3 "${FLUTTER_STORAGE_BASE_URL:-https://mirrors.sjtug.sjtu.edu.cn}/flutter_infra_release/releases/stable/macos/$archive" -o "$archive"
printf '%s  %s\n' "$hash" "$archive" | shasum -a 256 -c -
ditto -x -k "$archive" "$temp"
mv "$temp/flutter" "$dest/flutter"
rm "$archive"
cd "$dest"
rmdir "$temp" 2>/dev/null || true
echo "$dest/flutter"
