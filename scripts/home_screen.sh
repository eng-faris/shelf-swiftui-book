#!/bin/bash
# Takes a screenshot of the simulator Home Screen (shows the installed app icon).
ROOT="$HOME/Documents/shelf-swiftui-book"
DEVICE_ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
xcrun simctl launch "$DEVICE_ID" com.apple.springboard >/dev/null 2>&1
xcrun simctl ui "$DEVICE_ID" appearance light >/dev/null 2>&1
osascript -e 'tell application "Simulator" to activate' >/dev/null 2>&1
sleep 2
xcrun simctl io "$DEVICE_ID" screenshot "$ROOT/screenshots/ch16_home.png"
echo "saved ch16_home.png ($(stat -f%z "$ROOT/screenshots/ch16_home.png") bytes)"
