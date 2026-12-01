#!/bin/bash
# Saves a screenshot of whatever the simulator shows now, as screenshots/ext_NAME.png.
# Usage: scripts/screen_shot.sh ch40_shortcut_result
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
name="${1:?name, for example ch40_shortcut_result}"
xcrun simctl io "$ID" screenshot "$ROOT/screenshots/ext_$name.png" >/dev/null 2>&1
echo "saved ext_$name.png ($(stat -f%z "$ROOT/screenshots/ext_$name.png") bytes)"
