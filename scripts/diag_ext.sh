#!/bin/bash
# Finds out why a step shows a blank screen: launches the built app with its console output attached
# and prints any crash report written in the last minutes.
# Usage: scripts/diag_ext.sh      (run right after scripts/run_ext.sh left the step-28 build in build_ext)
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
APP="$ROOT/build_ext/Build/Products/Debug-iphonesimulator/Shelf.app"
BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
OUT="$ROOT/logs/diag_ext.txt"
{
  echo "== date: $(date)"
  xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
  xcrun simctl uninstall "$ID" "$BID" >/dev/null 2>&1
  xcrun simctl install "$ID" "$APP"
  ( xcrun simctl launch --console "$ID" "$BID" -layout grid 2>&1 & echo $! > /tmp/diag_pid ) | head -60 &
  sleep 10
  kill "$(cat /tmp/diag_pid)" 2>/dev/null
  echo "== log lines from the app process (last 2 minutes)"
  xcrun simctl spawn "$ID" log show --last 2m --style compact --predicate 'process == "Shelf"' 2>&1 | tail -40
  echo "== crash reports"
  ls -t ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i shelf | head -3
  f=$(ls -t ~/Library/Logs/DiagnosticReports/Shelf*.ips 2>/dev/null | head -1)
  [ -n "$f" ] && python3 - "$f" <<'PY'
import json,sys
txt=open(sys.argv[1]).read().split('\n',1)
try:
    body=json.loads(txt[1])
    print(body.get('exception'),body.get('termination'))
    for t in body.get('threads',[]):
        if t.get('triggered'):
            for fr in t['frames'][:12]: print(fr.get('symbol'), fr.get('sourceFile'), fr.get('sourceLine'))
except Exception as e: print('could not parse', e)
PY
  echo "== done"
} 2>&1 | tee "$OUT"
