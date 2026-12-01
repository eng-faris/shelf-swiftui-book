#!/bin/bash
# Runs only the extra UI flow tests on the final project (nothing is overwritten).
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
cd "$ROOT/Shelf" || exit 1
xcrun simctl boot "$ID" >/dev/null 2>&1
xcodebuild test -project Shelf.xcodeproj -scheme Shelf -only-testing:ShelfUITests/ShelfFlowTests \
  -destination "platform=iOS Simulator,id=$ID" \
  -derivedDataPath "$ROOT/build" > "$ROOT/logs/flow_tests_full.txt" 2>&1
echo "exit code: $?"
grep -E "Test Case.*(passed|failed)|error:|STATS HIERARCHY|TEST (SUCCEEDED|FAILED)" "$ROOT/logs/flow_tests_full.txt" | tail -25
