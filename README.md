# csv_user_filter_app

Simple Flutter Android app that loads user data from a CSV asset, parses it into Dart objects, and filters results in real time.

## Features

- Loads CSV from `assets/users.csv`
- Parses rows into `User` model objects
- Displays data in a scrollable `DataTable`
- Filters by:
	- Name search (`first_name` or `last_name`)
	- `city_title`
	- `country_title`
	- minimum `followers_count`
	- `byear`

## Project Structure

- `lib/main.dart` entry point
- `lib/models/user.dart` data model
- `lib/services/csv_service.dart` CSV loader/parser
- `lib/screens/home_screen.dart` UI and filtering logic
- `assets/users.csv` sample CSV data

## Run The App

```bash
cd csv_user_filter_app
flutter pub get
flutter run
```

## Build APK

```bash
cd csv_user_filter_app
flutter build apk
```

Generated APK (default debug/release location):

- `build/app/outputs/flutter-apk/`
