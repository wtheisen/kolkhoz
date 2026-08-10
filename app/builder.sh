#!/usr/bin/env bash
set -euo pipefail

OPEN_APP=1
CLEAN_BUILD=1
STOP_STALE=1
EXTRA_ARGS=()

usage() {
  cat <<'USAGE'
Usage: ./builder.sh [options] [extra flutter build args]

Builds the macOS debug app from the physical repo path and keeps local build
folders out of Dropbox sync.

Options:
  --no-open                 Build only; do not open the app afterward.
  --no-clean                Keep existing build caches for a faster build.
  --no-stop-stale           Do not stop stale Flutter/Xcode/app processes first.
  -h, --help                Show this help.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --open)
      OPEN_APP=1
      ;;
    --no-open)
      OPEN_APP=0
      ;;
    --clean)
      CLEAN_BUILD=1
      ;;
    --no-clean)
      CLEAN_BUILD=0
      ;;
    --stop-stale)
      STOP_STALE=1
      ;;
    --no-stop-stale)
      STOP_STALE=0
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      EXTRA_ARGS+=("$1")
      ;;
  esac
  shift
done

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$SCRIPT_DIR"
REPO_ROOT="$(cd -P "$APP_DIR/.." && pwd)"
FLUTTER_BIN="${FLUTTER_BIN:-${FLUTTER:-flutter}}"

if ! command -v "$FLUTTER_BIN" >/dev/null 2>&1; then
  for candidate in \
    "$HOME/.codex/flutter-sdk/flutter/bin/flutter" \
    "/opt/homebrew/bin/flutter" \
    "/usr/local/bin/flutter"
  do
    if [[ -x "$candidate" ]]; then
      FLUTTER_BIN="$candidate"
      break
    fi
  done
fi

if ! command -v "$FLUTTER_BIN" >/dev/null 2>&1; then
  echo "Could not find Flutter. Set FLUTTER_BIN to your flutter executable." >&2
  exit 1
fi

DART_BIN="$(dirname "$FLUTTER_BIN")/dart"
if [[ ! -x "$DART_BIN" ]]; then
  DART_BIN="dart"
fi
export PATH="$(dirname "$FLUTTER_BIN"):$PATH"

mark_dropbox_ignored() {
  local dirs=(
    "build"
    ".dart_tool"
    "macos/Flutter/ephemeral"
    "ios/Flutter/ephemeral"
  )

  for dir in "${dirs[@]}"; do
    mkdir -p "$dir"
    if [[ -x /usr/bin/xattr ]]; then
      /usr/bin/xattr -w com.dropbox.ignored 1 "$dir" 2>/dev/null || true
    fi
  done
}

stop_stale_processes() {
  pkill -f "kolkhoz_app.app/Contents/MacOS/kolkhoz_app" 2>/dev/null || true
  pkill -f "kolkhoz/app.*flutter_tools.snapshot run -d macos" 2>/dev/null || true
  pkill -f "kolkhoz/app.*flutter_tools.snapshot build macos" 2>/dev/null || true
  pkill -f "kolkhoz/app.*Runner.xcworkspace" 2>/dev/null || true
  pkill -f "codesign --force.*kolkhoz_app.app" 2>/dev/null || true
}

cd "$APP_DIR"

echo "Repo: $REPO_ROOT"
echo "App:  $APP_DIR"
echo "Flutter: $FLUTTER_BIN"

if [[ "$STOP_STALE" == "1" ]]; then
  stop_stale_processes
fi

if [[ "$CLEAN_BUILD" == "1" ]]; then
  "$FLUTTER_BIN" clean
  rm -rf build .dart_tool macos/Flutter/ephemeral ios/Flutter/ephemeral
fi

mark_dropbox_ignored

"$DART_BIN" run tool/sync_policy_assets.dart
"$FLUTTER_BIN" pub get

BUILD_ARGS=(build macos --debug)
if [[ ${#EXTRA_ARGS[@]} -gt 0 ]]; then
  BUILD_ARGS+=("${EXTRA_ARGS[@]}")
fi

"$FLUTTER_BIN" "${BUILD_ARGS[@]}"

APP_BUNDLE="$APP_DIR/build/macos/Build/Products/Debug/kolkhoz_app.app"
echo "Built $APP_BUNDLE"

if [[ "$OPEN_APP" == "1" ]]; then
  open "$APP_BUNDLE"
fi
