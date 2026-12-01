#!/bin/bash
# Installs the ch18 app sources, copies the UI test, runs ONLY the UI tests and keeps the log.
ROOT="$HOME/Documents/shelf-swiftui-book"
DEVICE_ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
APP="$ROOT/Shelf/Shelf"
find "$APP" -name '*.swift' -delete
find "$APP" -type d -empty -delete 2>/dev/null
cp -R "$ROOT/chapters/ch18/app/." "$APP/"
cp "$ROOT/chapters/ch18/ShelfUITests.swift" "$ROOT/Shelf/ShelfUITests/ShelfUITests.swift" || { echo "ShelfUITests folder missing: create the UI test target first"; exit 1; }
cd "$ROOT/Shelf" || exit 1
xcrun simctl boot "$DEVICE_ID" >/dev/null 2>&1
xcodebuild test -project Shelf.xcodeproj -scheme Shelf -only-testing:ShelfUITests \
  -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -derivedDataPath "$ROOT/build" > "$ROOT/logs/ch18_uitest_full.txt" 2>&1
echo "exit code: $?"
grep -E "Test Case|passed|failed|error:|TEST (SUCCEEDED|FAILED)|✔|✘" "$ROOT/logs/ch18_uitest_full.txt" | tail -30
