#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source tool/env.sh
bash tool/check.sh
flutter build apk --release --no-pub
out="$(mktemp -d "$PWD/../rush-export.XXXXXX")"
cp build/app/outputs/flutter-apk/app-release.apk "$out/"
flutter clean
mkdir "$out/sharif_rush"
rsync -a --exclude=.git --exclude=.gradle-rush --exclude=.dart_tool --exclude=.idea --exclude=.gradle --exclude=.kotlin --exclude=.cxx --exclude=build --exclude=local.properties --exclude='*.iml' --exclude=GeneratedPluginRegistrant.java --exclude=.DS_Store --exclude='*.jks' --exclude='*.keystore' --exclude=key.properties android assets lib tool test pubspec.yaml pubspec.lock .metadata .gitignore README.md "$out/sharif_rush/"
(cd "$out" && zip -qr sharif_rush.zip sharif_rush)
echo "$out"
