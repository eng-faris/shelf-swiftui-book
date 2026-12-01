#!/bin/bash
# Second extras run: which runtime the iPad used, then the app, unit tests and UI test on an iOS 18.6 iPhone.
# Usage: scripts/run_extras2.sh
set -u
ROOT="$HOME/Documents/shelf-swiftui-book"
LOG="$ROOT/logs/extras3_run.txt"
APP="$ROOT/build/Build/Products/Debug-iphonesimulator/Shelf.app"
mkdir -p "$ROOT/logs"
{
  echo "== date: $(date)"
  [ "${SKIP_HDR:-0}" = 1 ] || echo "== runtime of the iPad used before (4C80EC9D...)"
  xcrun simctl list -j devices available | python3 -c '
import json,sys
d=json.load(sys.stdin)["devices"]
for rt,devs in d.items():
    for x in devs:
        if x["udid"]=="4C80EC9D-A9DB-44E5-A93F-63C8FA331CD9": print(rt, x["name"])
'
  PH=$(xcrun simctl list -j devices available | python3 -c '
import json,sys
d=json.load(sys.stdin)["devices"]
for rt,devs in d.items():
    if rt.endswith("iOS-18-6"):
        for x in devs:
            if x["name"]=="iPhone 16 Pro": print(x["udid"]); sys.exit()
')
  echo "== iOS 18.6 iPhone 16 Pro: $PH"
  [ -z "$PH" ] && { echo "not found"; exit 1; }
  xcrun simctl boot "$PH" 2>&1 || true
  xcrun simctl bootstatus "$PH" -b 2>&1 | tail -1
  cd "$ROOT/Shelf"
  echo "== full test run (unit + UI) on iOS 18.6"
  xcodebuild test -project Shelf.xcodeproj -scheme Shelf \
    -destination "platform=iOS Simulator,id=$PH" \
    -derivedDataPath "$ROOT/build18" IPHONEOS_DEPLOYMENT_TARGET=17.0 > "$ROOT/logs/extras2_test_full.txt" 2>&1
  echo "exit code: $?"
  grep -E "Test Case|Test run|passed|failed|error:|TEST (SUCCEEDED|FAILED)|✔|✘" "$ROOT/logs/extras2_test_full.txt" | tail -30
  APP18="$ROOT/build18/Build/Products/Debug-iphonesimulator/Shelf.app"
  BID=$(plutil -extract CFBundleIdentifier raw "$APP18/Info.plist")
  xcrun simctl install "$PH" "$APP18" 2>&1
  xcrun simctl terminate "$PH" "$BID" >/dev/null 2>&1
  xcrun simctl launch "$PH" "$BID" -uiTesting 1 >/dev/null 2>&1
  sleep 6
  xcrun simctl io "$PH" screenshot "$ROOT/screenshots/extra_ios186_list.png" >/dev/null 2>&1
  echo "extra_ios186_list: $(stat -f%z "$ROOT/screenshots/extra_ios186_list.png") bytes"
  echo "== done"
} 2>&1 | tee "$LOG"
