# Shelf: the code of "SwiftUI from Zero to Professional"

This repository holds the code that goes with the book **SwiftUI from Zero to Professional: A Structured, Step-by-Step Learning Path: Build, Test, and Prepare a Real iOS App for Release**, by Eng. Faris Aljohani. The book text is not part of this repository.

The book builds one small app, **Shelf**, a personal reading tracker, from the first line to an archive that is ready for the release steps. Every listing and screenshot in the book comes from a real run on one Mac. Where something was not run, the book says "not run".

## What is in this repository

| Folder | What it holds |
|---|---|
| `Shelf/` | The finished Xcode project at the end of Chapter 22. |
| `chapters/` | The source files of each step of Chapters 1 to 22 (`ch01` to `ch22`, plus `common`). |
| `ext/` | The files of Chapters 26 to 40. Each `ext/chNN` folder is applied **on top of a scratch copy** of `Shelf/`, so `Shelf/` itself is never changed. `ext/swift/` holds the Swift scripts of Chapters 24 and 25 and their solutions. |
| `scripts/` | The scripts that build the steps, run the tests, and take the screenshots. |

Git tags mark the end of each part of the first half: `part-1` to `part-6` (Chapters 1 to 22) and `final`.

## What it was run with

Xcode 27.2, Swift 6.4.2, iPhone 18 Pro simulator on iOS 27.2. The project's deployment target is iOS 17.0, but it was **not** run on an iOS 17 simulator. The book lists what was never run: a physical device, VoiceOver, Instruments, TestFlight, iCloud, the share sheet and file picker, and a native-speaker review of the Arabic translations.

## Try it

Open `Shelf/Shelf.xcodeproj` in Xcode and run on a simulator.

To run the tests of an extension step, from the repository root on a Mac with Xcode:

```bash
UNIT=1 scripts/run_ext.sh 37
```

This copies `Shelf/` to a scratch folder, applies the `ext/ch26` to `ext/ch37` overlays in order up to that step, builds, runs all the tests, and takes the screenshots listed in each step's `shots.txt`. The scripts contain the identifier of the author's simulator, so you will have to replace it with one from `xcrun simctl list devices`. Logs are written to `logs/`, which is not tracked.

## License

The code in this repository is released under the MIT License. See `LICENSE`.

Swift, SwiftUI, SwiftData, Xcode, iPhone, iPad, App Store, TestFlight, and Simulator are trademarks of Apple Inc. This is an independent work, not affiliated with or endorsed by Apple.
