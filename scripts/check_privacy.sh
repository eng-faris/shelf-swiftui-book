#!/bin/bash
# Builds ch20 and shows whether PrivacyInfo.xcprivacy ended up inside the built app.
ROOT="$HOME/Documents/shelf-swiftui-book"
cd "$ROOT" && ./scripts/run_chapters.sh ch20 | grep -E "BUILD|screenshot"
echo "== privacy manifest inside the built app:"
find "$ROOT/build/Build/Products" -name "PrivacyInfo.xcprivacy" -path "*Shelf.app*" -exec ls -l {} \;
plutil -p "$(find "$ROOT/build/Build/Products" -name PrivacyInfo.xcprivacy -path '*Shelf.app*' | head -1)"
