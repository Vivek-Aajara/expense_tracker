# Expense Tracker (Flutter, Android)

A clean, offline-first personal expense tracker. Track income and expenses, set a monthly budget, and see where your money goes, with all data stored locally on the device.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

- Add, edit and delete income and expense transactions
- Swipe to delete with an **Undo** option
- Categories with icons and colours (8 expense, 4 income)
- Month-by-month navigation with income, expense and balance summary
- Monthly budget with a progress bar and over-budget warning
- Search by title, category or note
- Insights screen: category pie chart and 6-month spending bar chart
- Offline storage with SQLite, no account or internet needed
- Material 3 design with automatic light and dark theme
- Indian Rupee (₹) formatting

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter (Dart) |
| State management | Provider (`ChangeNotifier`) |
| Local database | sqflite (SQLite) |
| Charts | fl_chart |
| Formatting | intl |
| CI | GitHub Actions (analyze, test, build APK) |

## Project structure

```
lib/
  main.dart                 App entry, theme, provider setup
  models/                   TransactionModel, categories
  services/                 DatabaseService (SQLite CRUD, budget setting)
  providers/                ExpenseProvider (state + calculations)
  screens/                  Home, Add/Edit, Insights
  widgets/                  SummaryCard, TransactionTile
  utils/                    Currency and date formatters
test/                       Unit tests for model and provider logic
```

## Getting started

Requirements: [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable) and an Android device or emulator.

```bash
git clone <your-repo-url>
cd expense_tracker

# One-time: generates the android/ folder around the source code
./setup.sh        # on Windows, run the same commands manually (see below)

flutter run
```

Manual setup (Windows or if the script does not run):

```bash
flutter create --org com.vivek --project-name expense_tracker --platforms android .
# delete test/widget_test.dart (a generated sample that does not match this app)
flutter pub get
flutter run
```

## Build a release APK

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

For Play Store publishing, create a keystore and configure signing as described in the
[Flutter deployment guide](https://docs.flutter.dev/deployment/android), and use `flutter build appbundle`.

## Run tests

```bash
flutter analyze
flutter test
```

## Roadmap

- CSV export and import
- Recurring transactions
- Custom categories
- Per-category budgets

## License

MIT, see [LICENSE](LICENSE).
