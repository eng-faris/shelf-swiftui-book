#!/bin/bash
# Final check on the project exactly as it is now (nothing is copied over it):
# build + unit tests + UI test on the iOS 27.2 Simulator, and the privacy manifest check inside the app.
# Usage: scripts/run_final.sh
set -u
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
LOG="$ROOT/logs/final_check.txt"
{
  echo "== date: $(date)"
  xcodebuild -version; swift --version 2>&1 | head -1
  cd "$ROOT/Shelf" || exit 1
  xcrun simctl boot "$ID" >/dev/null 2>&1
  xcodebuild test -project Shelf.xcodeproj -scheme Shelf \
    -destination "platform=iOS Simulator,id=$ID" \
    -derivedDataPath "$ROOT/build" > "$ROOT/logs/final_test_full.txt" 2>&1
  echo "exit code: $?"
  grep -E "Test Case .*(passed|failed)|✔ Test run|✘|error:|TEST (SUCCEEDED|FAILED)" "$ROOT/logs/final_test_full.txt" | tail -12
  echo "== privacy manifest inside the built app:"
  find "$ROOT/build/Build/Products/Debug-iphonesimulator" -name PrivacyInfo.xcprivacy -path "*Shelf.app*" | sed "s|$HOME|~|"
  echo "== git:"
  cd "$ROOT" && git status --short | head -5
  echo "== done"
} 2>&1 | tee "$LOG"
