#!/bin/bash
# Runs the code snapshot of each chapter and records real output.
# Usage: scripts/run_chapters.sh [ch01 ch02 ...]   (no arguments = every chapter)
# For each chapter:
#   chapters/<tag>/script/*.swift  -> executed with `swift`, output saved to logs/<tag>.txt
#   chapters/<tag>/app/*.swift     -> copied over Shelf/Shelf, built, installed, launched, screenshot saved
ROOT="$HOME/Documents/shelf-swiftui-book"
SRC="$ROOT/Shelf/Shelf"
DEVICE_ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"   # iPhone 18 Pro, iOS 27.2 (24B8117), from simctl output
mkdir -p "$ROOT/logs" "$ROOT/screenshots"

# Takes a screenshot every 4 seconds until two consecutive shots are identical
# (so a slow first launch is not captured half-drawn), up to 8 attempts.
shoot() {
  local OUT="$1" PREV="" CUR="" i
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
    sleep 4
    xcrun simctl io "$DEVICE_ID" screenshot "$OUT" >/dev/null 2>&1
    CUR=$(md5 -q "$OUT")
    if [ "$CUR" = "$PREV" ] && [ "$(stat -f%z "$OUT")" -gt 100000 ]; then break; fi
    PREV="$CUR"
  done
  echo "== screenshot $(basename "$OUT"): stable after $i shot(s), $(stat -f%z "$OUT") bytes"
}
if [ $# -gt 0 ]; then CH=("$@"); else CH=($(cd "$ROOT/chapters" && ls -d ch* )); fi

xcrun simctl boot "$DEVICE_ID" >/dev/null 2>&1
xcrun simctl bootstatus "$DEVICE_ID" -b >/dev/null 2>&1

for TAG in "${CH[@]}"; do
  D="$ROOT/chapters/$TAG"
  {
    echo "== $TAG  $(date)"
    if [ -d "$D/script" ]; then
      for f in "$D"/script/*.swift; do
        echo "== swift script: $(basename "$f")"
        swift "$f" 2>&1
        echo "== exit code: $?"
      done
    fi
    if [ -d "$D/app" ]; then
      find "$SRC" -name '*.swift' -delete
      find "$SRC" -mindepth 1 -type d -empty -delete
      # A chapter with a no_common flag brings every file it needs (including folders).
      if [ ! -f "$D/no_common" ]; then cp "$ROOT/chapters/common/"*.swift "$SRC/"; fi
      cp -R "$D"/app/. "$SRC/"
      echo "== build"
      (cd "$ROOT/Shelf" && xcodebuild build -project Shelf.xcodeproj -scheme Shelf \
        -destination "id=$DEVICE_ID" -derivedDataPath "$ROOT/build" > "$ROOT/logs/${TAG}_xcodebuild_full.txt" 2>&1)
      grep -E "error:|warning:|BUILD (SUCCEEDED|FAILED)" "$ROOT/logs/${TAG}_xcodebuild_full.txt"
      APP="$ROOT/build/Build/Products/Debug-iphonesimulator/Shelf.app"
      BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
      xcrun simctl terminate "$DEVICE_ID" "$BID" >/dev/null 2>&1
      # A chapter with a clean_install flag starts from an empty app container.
      if [ -f "$D/clean_install" ]; then xcrun simctl uninstall "$DEVICE_ID" "$BID" >/dev/null 2>&1; echo "== uninstalled old copy (clean install)"; fi
      xcrun simctl install "$DEVICE_ID" "$APP" 2>&1
      xcrun simctl launch "$DEVICE_ID" "$BID" 2>&1
      shoot "$ROOT/screenshots/${TAG}.png"
      # A chapter with a relaunch flag is closed and opened again to prove the data survived.
      # A variants file lists extra screenshots: one line per variant, "name|launch arguments".
      if [ -f "$D/variants" ]; then
        while IFS='|' read -r VNAME VARGS; do
          [ -z "$VNAME" ] && continue
          echo "== variant: $VNAME ($VARGS)"
          xcrun simctl terminate "$DEVICE_ID" "$BID" >/dev/null 2>&1
          xcrun simctl launch "$DEVICE_ID" "$BID" $VARGS 2>&1
          shoot "$ROOT/screenshots/${TAG}_${VNAME}.png"
        done < "$D/variants"
      fi
      if [ -f "$D/relaunch" ]; then
        echo "== relaunch"
        xcrun simctl terminate "$DEVICE_ID" "$BID" 2>&1
        xcrun simctl launch "$DEVICE_ID" "$BID" 2>&1
        shoot "$ROOT/screenshots/${TAG}_relaunch.png"
      fi
    fi
    echo "== done $TAG"
  } 2>&1 | tee "$ROOT/logs/${TAG}.txt"
done
echo "All requested chapters finished."
