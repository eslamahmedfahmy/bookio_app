# bookio_app

A book browser: a cover carousel on the home page, then a details page per book. The books come from
`lib/data/local_data.dart`, so the app runs with no key and no network.

![Home](docs/screenshots/home.png)

The screenshot predates the correction to the author displayed for *The Alchemist*. Swipe the covers to browse the sample collection.

## Run it

```bash
flutter pub get
flutter run            # or: flutter run -d chrome
```

## Project layout

```
lib/main.dart                  app entry point
lib/routes/                    route table and generator
lib/presentation/home/         cover carousel and genre labels
lib/presentation/bookDetails/  details page
lib/data/                      the sample books
lib/models/                    book model
lib/shared/                    small shared helpers
test/                          widget test for the home page
web/                           web target, used for the screenshot above
```

## Verification

```sh
flutter analyze
flutter test
```

Tests check the home screen and the cover transforms while swiping. CI also checks the Android debug build.
