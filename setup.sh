#!/usr/bin/env bash
# One-time setup: generates the Android platform folder around the source in lib/.
set -e
flutter create --org com.vivek --project-name expense_tracker --platforms android .
rm -f test/widget_test.dart
# Friendly app name on the launcher
sed -i.bak 's/android:label="[^"]*"/android:label="Expense Tracker"/' android/app/src/main/AndroidManifest.xml
rm -f android/app/src/main/AndroidManifest.xml.bak
flutter pub get
echo "Done. Run: flutter run"
