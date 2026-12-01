#!/bin/bash
# Takes the Home Screen screenshots of the widget. You add the widget by hand in the Simulator:
# long-press the Home Screen, tap the + button, choose Shelf, pick a size, tap Add Widget, then tap Done.
ROOT="$HOME/Documents/shelf-swiftui-book"
ID="A9AA4D8F-79D9-494A-84DC-FF58B09659F2"
xcrun simctl launch "$ID" com.apple.springboard >/dev/null 2>&1
xcrun simctl ui "$ID" appearance light >/dev/null 2>&1
for name in ch39_widget_small ch39_widget_medium; do
  read -r -p "Set up the Home Screen for '$name' (widget visible, edit mode finished), then press Return: "
  xcrun simctl io "$ID" screenshot "$ROOT/screenshots/ext_$name.png" >/dev/null 2>&1
  echo "saved ext_$name.png ($(stat -f%z "$ROOT/screenshots/ext_$name.png") bytes)"
done
