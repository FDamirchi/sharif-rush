#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source tool/env.sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
