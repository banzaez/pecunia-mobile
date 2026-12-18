#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

cd "$REPO_ROOT"

echo "1/3 Capturing raw screens via Flutter widget test..."
flutter test store_screenshots/scripts/store_screenshots_test.dart

echo "2/3 Composing store screenshots..."
swift store_screenshots/scripts/compose_store_screenshots.swift

echo "3/3 Composing feature graphic..."
swift store_screenshots/scripts/compose_feature_graphic.swift

echo "Done! Screenshots updated in store_screenshots/"
