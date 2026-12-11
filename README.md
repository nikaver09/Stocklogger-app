# StockLogger Android

Flutter Android app preserving the UI and Supabase integration from
[nikaver09/Stock-logger](https://github.com/nikaver09/Stock-logger).
The original web interface is bundled inside Android System WebView, including
the interactive Three.js rack, inventory, POS, returns, deliveries, suppliers,
categories, user management, audit logs and account settings.

## Run

Requirements: Flutter with Dart 3.13.4 or newer, Node.js 22.14 or newer, Android
SDK and a physical Android device or emulator with a current System WebView.

The supplied public Supabase project settings are already configured in
`assets/config/project.json`. Sign in with an existing active warehouse account.
No demo account or local replacement database is created.

```powershell
flutter pub get
flutter run --release
```

The compiled web bundle is included, so Node.js is needed only when rebuilding
web changes. To rebuild everything, run tests, and create an installable APK:

```powershell
.\tool\build_android.ps1
```

Output: `artifacts/Stocklogger.apk` (also available under
`build/app/outputs/flutter-apk/app-release.apk`).

For a development debug build, use `-BuildMode debug`. Use the release APK for
normal phone use and performance checks. The inherited Android project
currently signs release builds with a debug key. Configure a private upload
keystore and your final application ID before store distribution. Do not commit
keystore passwords or service-role keys.

Version 1.0.4 (build 5) packages the complete shared app and the latest phone
performance and responsive layout fixes in one release APK. Debug and release
use the same source; there are no separate feature updates to merge.

## Development checks

```powershell
cd web_app
npm.cmd ci
npm.cmd test
npm.cmd run build
npm.cmd run test:browser
cd ..
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter test integration_test/app_test.dart -d emulator-5554
node tool/check_backend.mjs
```

Web source changes require `npm.cmd run build` before a Flutter build or run.
`assets/web_app/` is generated; edit `web_app/src/` and its HTML entrypoints.
Public project settings can be edited in `assets/config/project.json`, or
supplied using `--dart-define=SUPABASE_URL=...` and
`--dart-define=SUPABASE_PUBLISHABLE_KEY=...`. Both defines must be valid to
override the bundled settings. No rebuild of the web assets is needed when only
the native public configuration changes.

The app uses the existing hosted database and requires internet access for
sign-in and data. It does not depend on the Vercel site to load the workspace;
password recovery uses the hosted recovery page. Sessions and local rack layout
persist separately from desktop browser storage.

[Architecture and upstream provenance](docs/UPSTREAM.md) describes the port.
[Database requirements](docs/DATABASE.md) records the schema limitations,
existing RPCs and recovery URL configuration.

[Phone layout and rendering changes](docs/PERFORMANCE.md) describes the 1.0.1
performance update and its verification scope.
