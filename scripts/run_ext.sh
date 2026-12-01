#!/bin/bash
# Builds the extension chapters on a scratch COPY of the finished project (the real Shelf/ folder is never changed).
# Steps ext/ch26 ... are applied in order. For every step that has a shots.txt ("name|launch arguments"),
# the project is rebuilt exactly as it is at THAT step and its screenshots are taken.
# Usage: scripts/run_ext.sh 29            (screenshots for every step up to 29)
#        UNIT=1 scripts/run_ext.sh 29     (also run all unit and UI tests at step 29)
#        ONLY=28 scripts/run_ext.sh 28    (only the shots of step 28)
set -u
UPTO="${1:?step number, e.g. 28}"
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
SCR="$ROOT/scratch/Shelf"
LOG="$ROOT/logs/ext_run_${ONLY:-$UPTO}.txt"
mkdir -p "$ROOT/scratch" "$ROOT/logs" "$ROOT/screenshots"

apply_upto() {   # reset the scratch copy, then apply every step up to $1
  local d n
  rsync -a --delete "$ROOT/Shelf/" "$SCR/"
  for d in "$ROOT"/ext/ch[0-9][0-9]; do
    n=$(basename "$d" | sed 's/ch//' | sed 's/^0*//')
    [ "$n" -le "$1" ] || continue
    [ -d "$d/Shelf" ] && rsync -a "$d/Shelf/" "$SCR/Shelf/"
    [ -d "$d/ShelfTests" ] && rsync -a "$d/ShelfTests/" "$SCR/ShelfTests/"
    [ -d "$d/ShelfUITests" ] && rsync -a "$d/ShelfUITests/" "$SCR/ShelfUITests/"
    # Steps that add a target (Chapter 39) also bring folders of their own, and a script that edits the project file.
    for extra in Shared ShelfWidget Config; do
      [ -d "$d/$extra" ] && rsync -a "$d/$extra/" "$SCR/$extra/"
    done
    [ -f "$d/patch_project.py" ] && python3 "$d/patch_project.py" "$SCR/Shelf.xcodeproj/project.xcproj"
  done
}

{
  echo "== date: $(date)"
  xcodebuild -version | head -1
  xcrun simctl boot "$ID" >/dev/null 2>&1
  xcrun simctl bootstatus "$ID" -b 2>&1 | tail -1
  for d in "$ROOT"/ext/ch[0-9][0-9]; do
    n=$(basename "$d" | sed 's/ch//' | sed 's/^0*//')
    [ "$n" -le "$UPTO" ] || continue
    [ -n "${ONLY:-}" ] && [ "$n" != "$ONLY" ] && continue
    [ -f "$d/shots.txt" ] || continue
    echo "== step $n: build"
    apply_upto "$n"
    ( cd "$SCR" && xcodebuild build -project Shelf.xcodeproj -scheme Shelf -destination "id=$ID" \
        -derivedDataPath "$ROOT/build_ext" > "$ROOT/logs/ext_build_$n.txt" 2>&1 )
    echo "build exit code: $?"
    grep -E "error:|BUILD (SUCCEEDED|FAILED)" "$ROOT/logs/ext_build_$n.txt" | head -10
    APP="$ROOT/build_ext/Build/Products/Debug-iphonesimulator/Shelf.app"
    BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
    # A system permission alert stays on the screen after the app is uninstalled, and it would cover the next screenshots.
    # Restarting the simulator removes it. Only the steps that show such an alert need this.
    if grep -q "demoReminderEnable" "$d/shots.txt"; then
      xcrun simctl shutdown "$ID" >/dev/null 2>&1; xcrun simctl boot "$ID" >/dev/null 2>&1; sleep 15
    fi
    while IFS='|' read -r name args; do
      [ -z "$name" ] && continue
      xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
      xcrun simctl uninstall "$ID" "$BID" >/dev/null 2>&1
      xcrun simctl install "$ID" "$APP"
      T0=$(date '+%Y-%m-%d %H:%M:%S')
      xcrun simctl launch "$ID" "$BID" $args 2>&1 | tail -1
      sleep 15
      xcrun simctl io "$ID" screenshot "$ROOT/screenshots/ext_$name.png" >/dev/null 2>&1
      echo "shot ext_$name  ($args): $(stat -f%z "$ROOT/screenshots/ext_$name.png") bytes"
      # If the step has logpredicate.txt, also save the app's log lines written since the launch.
      if [ -f "$d/logpredicate.txt" ]; then
        xcrun simctl spawn "$ID" log show --start "$T0" --info --debug --style compact \
          --predicate "$(cat "$d/logpredicate.txt")" > "$ROOT/logs/ext_oslog_$name.txt" 2>&1
        echo "log  ext_oslog_$name: $(wc -l < "$ROOT/logs/ext_oslog_$name.txt") lines"
      fi
    done < "$d/shots.txt"
    xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
  done
  if [ "${UNIT:-0}" = 1 ]; then
    echo "== tests at step $UPTO"
    apply_upto "$UPTO"
    ( cd "$SCR" && xcodebuild test -project Shelf.xcodeproj -scheme Shelf -destination "platform=iOS Simulator,id=$ID" \
        -derivedDataPath "$ROOT/build_ext" > "$ROOT/logs/ext_test_full_$UPTO.txt" 2>&1 )
    echo "exit code: $?"
    grep -E "Test Case .*(passed|failed)|✔ Test run|✘|error:|TEST (SUCCEEDED|FAILED)" "$ROOT/logs/ext_test_full_$UPTO.txt" | tail -30
  fi
  echo "== done"
} 2>&1 | tee "$LOG"
