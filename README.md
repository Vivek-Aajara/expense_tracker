<p align="center">
  <img src="assets/branding/paiso-logo.png" width="86" alt="Paiso logo">
</p>
<h1 align="center">Paiso</h1>
<p align="center">A monthly spending journal in Indian rupees, built with Flutter for Android, iOS and the web.</p>
 
I built Paiso around two numbers I want to check quickly. How much of this month's income is left? How much can I still spend within my budget? They can be very different, so Home shows both.

<p align="center">
  <img src="docs/screenshots/home.png" width="24%" alt="Emerald and gold Home with a monthly balance of ₹27,200">
  <img src="docs/screenshots/night.png" width="24%" alt="The same Home screen in dark amethyst">
  <img src="docs/screenshots/analytics.png" width="24%" alt="Spending split between groceries and transport">
  <img src="docs/screenshots/appearance.png" width="24%" alt="Settings with a dark amethyst theme selected">
</p>

*These screens use sample transactions. With ₹32,000 earned and ₹4,800 spent, the balance is ₹27,200. A ₹12,000 budget leaves ₹7,200 to spend.*

## A month in Paiso

- **Home** shows income, spending, budget progress and recent entries. Use the arrows to look back at another month.
- **Add a transaction** with the plus button. Pick income or expense, enter an amount, choose a category and add a note if you need one.
- **Activity** lets you search for a payment, narrow the list by category or amount, and edit an entry.
- **Analytics** separates income from expenses. Tap a chart segment to see the amount for that category.
- **Settings → Appearance** offers System, Light and Dark modes. Choose from ten palettes or enter a custom hex value. Turn on **Flowing circles** for gentle movement on Home. The background, cards, navigation, forms and charts update together. Paiso remembers your choice.

## Run it locally

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and Git. I used Flutter 3.50.2 for the web build and tests. To try it in Chrome, run the following in a terminal.

```sh
git clone https://github.com/Vivek-Aajara/expense_tracker.git
cd expense_tracker
flutter pub get
flutter run -d chrome
```

If you already have the project, open a terminal in the folder containing `pubspec.yaml` and run the last two commands. Choose **Create one** to register, or sign in with an existing Paiso account.

**On Windows**, if PowerShell can't find Flutter, run `where.exe flutter`. The SDK's `bin` directory must be on your user PATH and contain `flutter.bat`. Reopen PowerShell or your IDE after changing PATH and check `flutter doctor -v`.

| Target | What you need | Command |
| --- | --- | --- |
| Chrome | Chrome installed | `flutter run -d chrome` |
| Android | Android SDK and a device or emulator listed by `flutter devices` | `flutter run -d <device-id>` |
| iOS simulator | macOS, Xcode and a running iOS 15+ simulator | `flutter run -d <simulator-id> --build-name=1.0.0` |

For a physical iPhone, open `ios/Runner.xcworkspace` in Xcode and select a signing team for Runner. Use a bundle identifier registered to your team.

## Where the data lives

The [Django API](https://github.com/Vivek-Aajara/expense-tracker-api) handles accounts, transactions, categories and monthly summaries. The app connects to `https://paisio.onrender.com/api/` by default. Sign-in and changes require a connection. Android and iOS keep a local SQLite cache of the last loaded list. The web app needs a connection to load transactions. Your budget and appearance settings stay on the device or browser.

To use a different backend from the first launch, supply its API address at startup.

```sh
flutter run -d chrome --dart-define=API_URL=https://example.com/api/
```

Replace the example with your own trusted server. For Chrome, allow the web app's origin in the backend's CORS configuration. A saved **Settings → Server address** overrides the startup address. Choose **Use default** to clear that override.

## Bring in a CSV

Open the import/export button on Home and paste rows in this format. Create matching categories first under **Settings → Categories**.

```csv
Title,Amount,Category,Date,Type
Sunday market,1240,Groceries,2026-11-22,expense
Metro pass,950,Transport,2026-11-18,expense
November salary,32000,Salary,2026-11-01,income
```

Each import creates entries, so importing the same rows twice creates duplicates. **Export CSV** shares the currently loaded list as a report. It omits transaction type, so keep the original file for re-imports.

## Development

```sh
flutter analyze
flutter test
flutter build web
```

The [theme](lib/core/theme/app_theme.dart) defines the colour palettes. [ThemeProvider](lib/providers/theme_provider.dart) restores your settings on startup. The [dashboard test](test/dashboard_test.dart) exercises the app with sample data on narrow phones and wide screens. To refresh the screenshots, set `FLUTTER_ROOT` to your SDK folder and run `flutter test --dart-define=CAPTURE=true test/dashboard_test.dart`.

On a Mac, run `flutter build ios --simulator --debug --build-name=1.0.0` to check the iOS simulator build.

---

Built by **Vivek M. Aajara** · [MIT licence](LICENSE)
