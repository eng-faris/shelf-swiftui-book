#!/bin/bash
# Second diagnosis of the blank screen: launches the step-28 build several ways, takes screenshots over time,
# and samples what the app's main thread is doing.
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
APP="$ROOT/build_ext/Build/Products/Debug-iphonesimulator/Shelf.app"
BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
OUT="$ROOT/logs/diag_ext2.txt"
D="$ROOT/screenshots/diag"
mkdir -p "$D"
shot() { xcrun simctl io "$ID" screenshot "$D/$1.png" >/dev/null 2>&1; echo "shot $1: $(stat -f%z "$D/$1.png") bytes"; }
run() {  # $1 = label, rest = launch args
  local label="$1"; shift
  xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
  xcrun simctl uninstall "$ID" "$BID" >/dev/null 2>&1
  xcrun simctl install "$ID" "$APP"
  echo "== $label: args [$*]"
  xcrun simctl launch "$ID" "$BID" "$@" 2>&1 | tail -1
  sleep 3;  shot "${label}_3s"
  PID=$(pgrep -f "Shelf.app/Shelf" | head -1)
  echo "host pid of the app: ${PID:-none}"
  [ -n "$PID" ] && sample "$PID" 2 2>/dev/null | grep -E "Thread_|main|SwiftUI|Shelf|Call graph" | head -25
  sleep 7;  shot "${label}_10s"
  sleep 10; shot "${label}_20s"
}
{
  echo "== date: $(date)"
  xcrun simctl list devices booted | head -5
  run plain
  run uitesting -uiTesting 1
  run grid -layout grid
  echo "== done"
} 2>&1 | tee "$OUT"
