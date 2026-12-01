# Shelf: a SwiftUI reading-tracker app, built step by step

**Shelf** is a small iOS app for tracking the books you read: a library list with search and sorting, a detail page, progress in pages, reading sessions, charts, a daily goal and reminder, JSON backup, and English and Arabic (right-to-left) support. It is written in SwiftUI and SwiftData.

This repository is for learning. It does not need any book: the app is here in its finished form, and every step that led to it is here as a small set of source files you can read, run, and compare.

Part of the *SwiftUI from Zero to Professional* learning path by Eng. Faris Aljohani. The code is released under the MIT License.

## Run the app

1. Open `Shelf/Shelf.xcodeproj` in Xcode.
2. Pick an iPhone simulator and press Run.

`Shelf/` is the finished app at the end of step 22 (library, detail page, tabs, accessibility, animation, app icon, unit and UI tests, privacy manifest). Steps 26 to 38 add features on top of it.

## Folders

| Folder | What it holds |
|---|---|
| `Shelf/` | The Xcode project of the app at the end of step 22. It is never modified by the scripts. |
| `chapters/` | The source files of steps 1 to 22, one folder per step (`ch01` to `ch22`, plus `common`). Compare two neighbouring folders to see exactly what a step changed. |
| `ext/` | Steps 26 to 38. Each `ext/chNN` folder is applied **on top of a scratch copy** of `Shelf/`, together with the steps before it. `ext/swift/` holds the stand-alone Swift scripts of steps 24 and 25 and their solutions. |
| `scripts/` | Shell and Python scripts that build a step, run its tests, and take its screenshots. |

## The steps

| Step | Topic | Folder |
|---|---|---|
| 1 | Setting Up: Xcode, the Simulator, and Your First Project | `chapters/ch01` |
| 2 | Swift Essentials for SwiftUI | `chapters/ch02` |
| 3 | Views and Modifiers | `chapters/ch03` |
| 4 | Layout: Stacks and Lists | `chapters/ch04` |
| 5 | State and Bindings | `chapters/ch05` |
| 6 | Observation: Sharing Data Across Screens | `chapters/ch06` |
| 7 | Forms and Input | `chapters/ch07` |
| 8 | Persistence with SwiftData | `chapters/ch08` |
| 9 | Queries: Sorting, Filtering, and Searching | `chapters/ch09` |
| 10 | Navigation: From a List to a Detail Screen | `chapters/ch10` |
| 11 | Tabs and Sheets | `chapters/ch11` |
| 12 | Project Structure | `chapters/ch12` |
| 13 | Typography, Color, and Symbols | `chapters/ch13` |
| 14 | Accessibility: Large Text and VoiceOver Labels | `chapters/ch14` |
| 15 | Animation and Feedback | `chapters/ch15` |
| 16 | The App Icon | `chapters/ch16` |
| 17 | Unit Tests with Swift Testing | `chapters/ch17` |
| 18 | UI Tests | `chapters/ch18` |
| 19 | Doing Slow Work Without Freezing the Screen | `chapters/ch19` |
| 20 | The Privacy Manifest | `chapters/ch20` |
| 21 | Reading the App Review Guidelines | `chapters/ch21` |
| 22 | Archive, Validate, and Distribute | `chapters/ch22` |
| 24 | Swift in Depth: Protocols, Generics, Errors, and Closures | `ext/swift` |
| 25 | Concurrency in Depth: async let, Task Groups, Actors, and Cancellation | `ext/swift` |
| 26 | Scrolling and Grids | `ext/ch26` |
| 27 | Reusable Views, Modifiers, and the Environment | `ext/ch27` |
| 28 | Shapes, Gestures, and Swipe Actions | `ext/ch28` |
| 29 | Charts | `ext/ch29` |
| 30 | Relationships: Reading Sessions | `ext/ch30` |
| 31 | Changing the Model Later: Migrations | `ext/ch31` |
| 32 | Loading Data from a Server | `ext/ch32` |
| 33 | Loading States, Errors, and Trying Again | `ext/ch33` |
| 34 | Backing Up: Export and Import as JSON | `ext/ch34` |
| 35 | Many Languages: Arabic, Plurals, and Right-to-Left | `ext/ch35` |
| 36 | Settings: Appearance, Layout, and a Daily Goal | `ext/ch36` |
| 37 | Finding Problems: Logging and Crash Reports | `ext/ch37` |
| 38 | Daily reading reminder | `ext/ch38` |

## Run the tests of an extension step

On a Mac with Xcode, from the repository root:

```bash
UNIT=1 scripts/run_ext.sh 37
```

This copies `Shelf/` to a scratch folder, applies the overlays `ext/ch26` to `ext/ch37` in order, builds, runs all the unit and UI tests, and takes the screenshots listed in each step's `shots.txt`. The scripts contain the identifier of the author's simulator, so replace it with one from `xcrun simctl list devices`. Logs go to `logs/`, which is not tracked.

## Versions

Written and run with Xcode 27.2, Swift 6.4.2, and an iPhone 18 Pro simulator on iOS 27.2. The deployment target is iOS 17.0, but the app was **not** run on an iOS 17 simulator. It was also never run on a physical device, with VoiceOver, with Instruments, through TestFlight, or with iCloud, and the Arabic translations have not been reviewed by a native speaker.

## License

MIT. See `LICENSE`.

Swift, SwiftUI, SwiftData, Xcode, iPhone, iPad, App Store, TestFlight, and Simulator are trademarks of Apple Inc. This is an independent work, not affiliated with or endorsed by Apple.
