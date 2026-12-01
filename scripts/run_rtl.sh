#!/bin/bash
# Appendix C experiment: how the final Shelf app looks with an Arabic system language and with a forced
# right-to-left layout. Nothing in the app is changed. Usage: scripts/run_rtl.sh
set -u
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"   # iPhone 18 Pro, iOS 27.2
APP="$ROOT/build/Build/Products/Debug-iphonesimulator/Shelf.app"
LOG="$ROOT/logs/rtl_run.txt"
shoot() { # name, then launch args
  local name="$1"; shift
  xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
  sleep 1
  xcrun simctl launch "$ID" "$BID" "$@" >/dev/null 2>&1
  sleep 6
  xcrun simctl io "$ID" screenshot "$ROOT/screenshots/${name}.png" >/dev/null 2>&1
  echo "$name: $(stat -f%z "$ROOT/screenshots/${name}.png") bytes  args: $*"
}
{
  echo "== date: $(date)"
  [ -d "$APP" ] || { echo "app not built: run scripts/run_extras.sh first"; exit 1; }
  xcrun simctl boot "$ID" 2>&1 || true
  xcrun simctl bootstatus "$ID" -b 2>&1 | tail -1
  xcrun simctl install "$ID" "$APP" 2>&1
  BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
  echo "== supported localizations in the built app (CFBundleLocalizations / development region):"
  plutil -p "$APP/Info.plist" | grep -i -E "Localizations|DevelopmentRegion" || echo "(none listed)"
  ls "$APP" | grep -i "lproj" || echo "(no .lproj folders in the app)"
  shoot rtl_a_arabic_language -uiTesting 1 -AppleLanguages "(ar)" -AppleLocale ar_SA
  shoot rtl_b_forced_list -uiTesting 1 -AppleTextDirection YES -NSForceRightToLeftWritingDirection YES
  shoot rtl_c_forced_sheet -uiTesting 1 -demoRoute sheet -AppleTextDirection YES -NSForceRightToLeftWritingDirection YES
  shoot rtl_d_normal_after -uiTesting 1
  echo "== done"
} 2>&1 | tee "$LOG"
