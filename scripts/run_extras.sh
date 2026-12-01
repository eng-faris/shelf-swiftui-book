#!/bin/bash
# Extra runs for the deepened edition. Prints what is installed, then takes
# dark-mode screenshots of the final Shelf app and an iPad screenshot if an iPad simulator exists.
# Usage: scripts/run_extras.sh
set -u
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"   # iPhone 18 Pro, iOS 27.2
LOG="$ROOT/logs/extras_run.txt"
APP="$ROOT/build/Build/Products/Debug-iphonesimulator/Shelf.app"
mkdir -p "$ROOT/logs" "$ROOT/screenshots"
shoot() { # name, then extra launch args
  local name="$1"; shift
  xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
  xcrun simctl launch "$ID" "$BID" "$@" >/dev/null 2>&1
  sleep 5
  xcrun simctl io "$ID" screenshot "$ROOT/screenshots/${name}.png" >/dev/null 2>&1
  echo "$name: $(stat -f%z "$ROOT/screenshots/${name}.png") bytes"
}
{
  echo "== date: $(date)"
  echo "== runtimes"; xcrun simctl list runtimes
  echo "== devices (iPad / iPhone lines)"; xcrun simctl list devices available | grep -E "iPad|iPhone"
  echo "== build final app"
  cd "$ROOT/Shelf" && xcodebuild build -project Shelf.xcodeproj -scheme Shelf \
    -destination "id=$ID" -derivedDataPath "$ROOT/build" 2>&1 | tail -3
  BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
  xcrun simctl boot "$ID" 2>&1 || true
  xcrun simctl bootstatus "$ID" -b 2>&1 | tail -1
  xcrun simctl install "$ID" "$APP" 2>&1
  echo "== dark mode"
  xcrun simctl ui "$ID" appearance dark
  shoot extra_dark_list -uiTesting 1
  shoot extra_dark_detail -uiTesting 1 -demoRoute detail
  shoot extra_dark_finished -uiTesting 1 -demoRoute detail -demoFinish 1
  xcrun simctl launch "$ID" com.apple.springboard >/dev/null 2>&1
  sleep 2
  xcrun simctl io "$ID" screenshot "$ROOT/screenshots/extra_dark_home.png" >/dev/null 2>&1
  echo "extra_dark_home: $(stat -f%z "$ROOT/screenshots/extra_dark_home.png") bytes"
  xcrun simctl ui "$ID" appearance light
  echo "== iPad"
  IPAD=$(xcrun simctl list devices available | grep -m1 "iPad" | grep -oE '[0-9A-F-]{36}')
  if [ -n "$IPAD" ]; then
    echo "iPad id: $IPAD"
    xcrun simctl boot "$IPAD" 2>&1 || true
    xcrun simctl bootstatus "$IPAD" -b 2>&1 | tail -1
    xcrun simctl install "$IPAD" "$APP" 2>&1
    xcrun simctl launch "$IPAD" "$BID" -uiTesting 1 >/dev/null 2>&1
    sleep 6
    xcrun simctl io "$IPAD" screenshot "$ROOT/screenshots/extra_ipad_list.png" >/dev/null 2>&1
    echo "extra_ipad_list: $(stat -f%z "$ROOT/screenshots/extra_ipad_list.png") bytes"
  else
    echo "no iPad simulator found"
  fi
  echo "== done"
} 2>&1 | tee "$LOG"
