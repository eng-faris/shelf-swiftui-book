#!/bin/bash
# Builds Shelf, installs it on the simulator, launches it, and saves a screenshot.
# Usage: scripts/run_sim.sh <chapter-tag>   e.g. scripts/run_sim.sh ch01
set -u
TAG="${1:-run}"
ROOT="$HOME/Documents/shelf-swiftui-book"
DEVICE_ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"   # iPhone 18 Pro, iOS 27.2 (24B8117), from simctl output
LOG="$ROOT/logs/${TAG}_run.txt"
cd "$ROOT/Shelf" || exit 1
{
  echo "== date: $(date)"
  sw_vers; xcodebuild -version; swift --version
  echo "== build"
  xcodebuild build -project Shelf.xcodeproj -scheme Shelf \
    -destination "id=$DEVICE_ID" -derivedDataPath "$ROOT/build" 2>&1 | tail -8
  APP="$ROOT/build/Build/Products/Debug-iphonesimulator/Shelf.app"
  BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
  echo "== bundle id: $BID"
  xcrun simctl boot "$DEVICE_ID" 2>&1 || true
  xcrun simctl bootstatus "$DEVICE_ID" -b 2>&1 | tail -2
  xcrun simctl install "$DEVICE_ID" "$APP" 2>&1
  xcrun simctl launch "$DEVICE_ID" "$BID" 2>&1
  sleep 4
  xcrun simctl io "$DEVICE_ID" screenshot "$ROOT/screenshots/${TAG}.png" 2>&1
  echo "== done"
} 2>&1 | tee "$LOG"
