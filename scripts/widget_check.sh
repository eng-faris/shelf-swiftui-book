#!/bin/bash
# Step 39 check: builds the app with its widget, launches it, and prints what the app wrote into the shared App Group.
# Usage: scripts/widget_check.sh      (run scripts/run_ext.sh 39 first, so the scratch build exists)
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
APP="$ROOT/build_ext/Build/Products/Debug-iphonesimulator/Shelf.app"
BID=$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")
echo "app bundle id: $BID"
echo "widget inside the app:"
ls "$APP/PlugIns" 2>&1
echo "widget bundle id:"
plutil -extract CFBundleIdentifier raw "$APP/PlugIns/ShelfWidget.appex/Info.plist" 2>&1
echo "widget extension point:"
plutil -extract NSExtension.NSExtensionPointIdentifier raw "$APP/PlugIns/ShelfWidget.appex/Info.plist" 2>&1
xcrun simctl boot "$ID" >/dev/null 2>&1
xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
xcrun simctl uninstall "$ID" "$BID" >/dev/null 2>&1
xcrun simctl install "$ID" "$APP"
xcrun simctl launch "$ID" "$BID"
sleep 10
xcrun simctl terminate "$ID" "$BID" >/dev/null 2>&1
sleep 3
GROUP=$(xcrun simctl get_app_container "$ID" "$BID" group.devplaceholder.shelf 2>&1)
PLIST="$GROUP/Library/Preferences/group.devplaceholder.shelf.plist"
echo "shared file: $PLIST"
ls -l "$PLIST" 2>&1
echo "shared data written by the app:"
plutil -extract widgetSnapshot raw -o - "$PLIST" 2>&1 | base64 -D 2>&1
echo
