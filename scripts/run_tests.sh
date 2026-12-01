#!/bin/bash
# Runs the unit tests on the simulator and keeps the full log.
ROOT="$HOME/Documents/shelf-swiftui-book"
DEVICE_ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
cd "$ROOT/Shelf" || exit 1
cp "$ROOT/chapters/ch17/BookTests.swift" "$ROOT/Shelf/ShelfTests/BookTests.swift" || { echo "ShelfTests folder missing: create the test target first"; exit 1; }
xcodebuild test -project Shelf.xcodeproj -scheme Shelf \
  -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -derivedDataPath "$ROOT/build" > "$ROOT/logs/ch17_test_full.txt" 2>&1
echo "exit code: $?"
grep -E "Test run|Test Suite|passed|failed|error:|TEST (SUCCEEDED|FAILED)|✔|✘" "$ROOT/logs/ch17_test_full.txt" | tail -40
