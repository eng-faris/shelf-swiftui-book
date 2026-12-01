#!/bin/bash
# Step 40 check: prints the App Intents that the build found in the app (read from the build's own metadata).
# Run scripts/run_ext.sh 40 first.
ROOT="$HOME/Documents/shelf-swiftui-book"
APP="$ROOT/build_ext/Build/Products/Debug-iphonesimulator/Shelf.app"
echo "metadata folder:"
ls "$APP/Metadata.appintents" 2>&1
python3 - "$APP/Metadata.appintents" <<'PY'
import json, sys, glob, os
base = sys.argv[1]
files = glob.glob(os.path.join(base, "*.actionsdata"))
if not files:
    print("no .actionsdata file found")
for f in files:
    d = json.load(open(f))
    print("file:", os.path.basename(f))
    actions = d.get("actions", {})
    for name, a in actions.items():
        title = a.get("title", {})
        print("intent:", name, "| title:", title.get("key") if isinstance(title, dict) else title)
        for p in a.get("parameters", []):
            print("   parameter:", p.get("name"))
    for s in d.get("autoShortcuts", []):
        print("shortcut:", s.get("actionIdentifier"), "| phrases:", [ph.get("key") if isinstance(ph, dict) else ph for ph in s.get("phrases", [])])
PY
