# bookio_app

A book browser: a cover carousel on the home page, then a details page per book. The books come from
`lib/data/local_data.dart`, so the app runs with no key and no network.

![Home](docs/screenshots/home.png)

## Run it

```bash
flutter pub get
flutter run            # or: flutter run -d chrome
```

## Project layout

```
lib/main.dart                  app entry point
lib/routes/                    route table and generator
lib/presentation/home/         cover carousel, page counter, genre chips
lib/presentation/bookDetails/  details page
lib/data/                      the sample books
lib/models/                    book model
lib/shared/                    small shared helpers
test/                          widget test for the home page
web/                           web target, used for the screenshot above
```

## Verification

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | No issues found (9 before) |
| Widget test | `flutter test` | 1 test passed |
| Web build | `flutter build web --release` | Built `build/web` |
| Screenshot | headless Chrome at 390x844 against that build | `docs/screenshots/home.png` |
| Android APK | `flutter build apk --debug` | Run by GitHub Actions on every push and pull request |

What the branch changed to get there:

- The Material import moved to `material_ui` in nine files and `withOpacity` became `withValues(alpha:)`, so
  the analyzer is clean.
- Two real layout bugs fixed, both found by the widget test on a 390dp wide screen: the two genre chips sat in
  a `Row` that overflowed by 230 pixels (they are now a `Wrap`, so they go side by side when there is room),
  and the page column overflowed by 28 pixels at the bottom (it now scrolls).
- The minimum SDK constraint went from 2.19 to 3.0, which the current toolchain expects.
- The default counter test tapped a counter this app does not have, so it could never pass. Replaced with a
  widget test that opens the app on a phone-sized surface and checks the home page renders.
- Android was on the 2022 Gradle setup, which current Flutter refuses to build, so the APK step would have
  failed. Moved to Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with the same applicationId and namespace.
- MIT LICENSE, the CI workflow and a `.gitignore`.

## Known issues, visible in the screenshot

- **The sample data is wrong about the author.** The cover is Paulo Coelho's *The Alchemist*, but the byline
  under it reads "By William B. Irvine". That is the data in `lib/data/local_data.dart`, not a layout problem,
  and it was left as it is rather than quietly rewriting the sample books.
- There is a page indicator at the top of the home screen, but nothing on the page tells you the carousel
  swipes, and the two genre chips are labels with no filter behind them.

Not verified: the Android APK beyond what CI runs, and nothing was tested on a physical device.
