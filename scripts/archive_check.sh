#!/bin/bash
# ch22: tries two archives and records exactly what happens. Nothing is uploaded.
ROOT="$HOME/Documents/shelf-swiftui-book"
cd "$ROOT/Shelf" || exit 1
echo "== signing identities available on this Mac:"
security find-identity -v -p codesigning 2>&1 | tail -3
echo
echo "== A) archive WITH automatic signing (what a normal Archive does)"
xcodebuild archive -project Shelf.xcodeproj -scheme Shelf -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$ROOT/build/Shelf_signed.xcarchive" \
  -derivedDataPath "$ROOT/build" > "$ROOT/logs/ch22_archive_signed.txt" 2>&1
echo "exit code: $?"
grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)|requires a development team|No Account|Signing" "$ROOT/logs/ch22_archive_signed.txt" | head -8
echo
echo "== B) archive with signing DISABLED (unsigned, cannot be uploaded)"
xcodebuild archive -project Shelf.xcodeproj -scheme Shelf -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$ROOT/build/Shelf_unsigned.xcarchive" \
  -derivedDataPath "$ROOT/build" CODE_SIGNING_ALLOWED=NO > "$ROOT/logs/ch22_archive_unsigned.txt" 2>&1
echo "exit code: $?"
grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" "$ROOT/logs/ch22_archive_unsigned.txt" | head -5
echo
echo "== contents of the unsigned archive:"
ls "$ROOT/build/Shelf_unsigned.xcarchive" 2>&1
find "$ROOT/build/Shelf_unsigned.xcarchive" -maxdepth 4 -name "PrivacyInfo.xcprivacy" 2>&1 | sed "s|$HOME|~|"
plutil -p "$ROOT/build/Shelf_unsigned.xcarchive/Info.plist" 2>&1 | sed "s|$HOME|~|" | head -20
