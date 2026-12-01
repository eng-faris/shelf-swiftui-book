# SwiftUI from Zero to Professional

Source code, scripts, and manuscript of the book **SwiftUI from Zero to Professional: A Structured, Step-by-Step Learning Path: Build, Test, and Prepare a Real iOS App for Release**, by Eng. Faris Aljohani.

The book builds one small app, **Shelf**, a personal reading tracker, from the first line to an archive that is ready for the release steps. Every listing and screenshot in the book comes from a real run on one Mac. Where something was not run, the book says "not run".

## What is in this repository

| Folder or file | What it holds |
|---|---|
| `Shelf/` | The finished Xcode project (end of Chapter 22). |
| `chapters/` | The source files of each step, Chapters 1 to 22 (`ch01` to `ch22`, plus `common`). |
| `ext/` | Files for Chapters 26 to 37. Each `ext/chNN` folder is applied **on top of a scratch copy** of `Shelf/`, so `Shelf/` itself is never changed. `ext/swift/` holds the Swift scripts of Chapters 24 and 25 and their solutions. |
| `manuscript/src/` | The chapters as Markdown. Directives such as `{{code PATH LANG}}` pull code and program output from the real files, so listings are never retyped. |
| `manuscript/figures/`, `screenshots/` | Screenshots from the iOS Simulator. |
| `scripts/` | The scripts used to build, run, and photograph each step, and to assemble the book. |
| `package/Shelf_SwiftUI_book.docx` | The book as a Word file. |
| `outline_stage4.md`, `references_stage3.md`, `verification_stage6.md`, `proposal_stage7.md`, `kdp_package_stage8.md` | Planning notes, sources, and publishing notes. |

## What it was run with

Xcode 27.2, Swift 6.4.2, iPhone 18 Pro simulator on iOS 27.2. The project's deployment target is iOS 17.0, but it was **not** run on an iOS 17 simulator. Appendix A of the book lists the versions and everything that was never run (physical device, VoiceOver, Instruments, TestFlight, iCloud, the share sheet and file picker, a native review of the Arabic translations).

## Try it

Open `Shelf/Shelf.xcodeproj` in Xcode and run on a simulator.

To run the unit and UI tests of an extension step, from the repository root on a Mac with Xcode:

```bash
UNIT=1 scripts/run_ext.sh 37
```

This copies `Shelf/` to a scratch folder, applies the `ext/ch26` to `ext/ch37` overlays in order up to that step, builds, runs the tests, and takes the screenshots listed in each step's `shots.txt`. The scripts assume the author's simulator, so you may have to change the device name or identifier inside them. Logs are written to `logs/`, which is not tracked.

To rebuild the Word file you need Python 3, Pandoc, and LibreOffice:

```bash
python3 scripts/assemble_md.py
bash scripts/make_book.sh
```

## License

The source code in this repository (`Shelf/`, `chapters/`, `ext/`, `scripts/`) is released under the MIT License. See `LICENSE`.

The book text (`manuscript/`), the screenshots, and the Word file in `package/` are © 2026 Faris Aljohani, all rights reserved. Do not republish them without written permission.

Swift, SwiftUI, SwiftData, Xcode, iPhone, iPad, App Store, TestFlight, and Simulator are trademarks of Apple Inc. This is an independent work, not affiliated with or endorsed by Apple.
