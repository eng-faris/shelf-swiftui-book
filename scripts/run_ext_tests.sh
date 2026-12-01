#!/bin/bash
# Runs only one UI test class on the scratch copy (no screenshots). Usage: scripts/run_ext_tests.sh 29 ShelfSwipeTests
UPTO="${1:?step}"; CLASS="${2:?test class}"
ROOT="$HOME/Documents/shelf-swiftui-book"; ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"; SCR="$ROOT/scratch/Shelf"
rsync -a --delete "$ROOT/Shelf/" "$SCR/"
for d in "$ROOT"/ext/ch[0-9][0-9]; do
  n=$(basename "$d" | sed 's/ch//' | sed 's/^0*//'); [ "$n" -le "$UPTO" ] || continue
  [ -d "$d/Shelf" ] && rsync -a "$d/Shelf/" "$SCR/Shelf/"
  [ -d "$d/ShelfTests" ] && rsync -a "$d/ShelfTests/" "$SCR/ShelfTests/"
  [ -d "$d/ShelfUITests" ] && rsync -a "$d/ShelfUITests/" "$SCR/ShelfUITests/"
done
xcrun simctl boot "$ID" >/dev/null 2>&1
cd "$SCR" && xcodebuild test -project Shelf.xcodeproj -scheme Shelf -destination "platform=iOS Simulator,id=$ID" \
  -only-testing:"ShelfUITests/$CLASS" -derivedDataPath "$ROOT/build_ext" > "$ROOT/logs/ext_tests_$CLASS.txt" 2>&1
echo "exit code: $?"
grep -E "Test Case .*(passed|failed)|error:|TEST (SUCCEEDED|FAILED)" "$ROOT/logs/ext_tests_$CLASS.txt" | tail -15
