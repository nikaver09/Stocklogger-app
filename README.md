# StockLogger Android

StockLogger is an Android app for managing warehouse inventory and daily sales.
It helps staff track stock, process purchases and returns, and monitor deliveries
through a mobile interface with an interactive 3D warehouse view.

Based on [nikaver09/Stock-logger](https://github.com/nikaver09/Stock-logger).

<!--
After saving the two screenshots to docs/images/, remove this comment's
opening and closing markers to display them.

## App screenshots

<p>
  <img src="docs/images/sign-in.png" alt="StockLogger sign-in screen" width="280">
  <img src="docs/images/dashboard.png" alt="StockLogger 3D warehouse dashboard" width="280">
</p>
-->

## Main features

- **Inventory:** manage products, track stock-in and stock-out, and identify low stock.
- **3D warehouse:** view and interact with the warehouse rack.
- **Sales:** process POS checkout, view sales history, and handle returns.
- **Operations:** manage deliveries, suppliers, and categories.
- **Access control:** sign in with administrator or employee permissions.
- **Account management:** manage users, review audit logs, and recover passwords.

## Technology

Flutter provides the Android app shell. The bundled interface uses TypeScript,
Vite, and Three.js inside Android System WebView. Supabase provides authentication
and the existing hosted database. Internet access is required for sign-in and data.

Phone layouts adapt to the available screen size. Mobile 3D rendering limits
resolution and pauses when idle or hidden to reduce processing load.

## Run the app

Requirements: Android 7 or later with an up-to-date Android System WebView,
Flutter with Dart 3.13.4 or newer, and the Android SDK. Node.js 22.14 or newer
is also required to rebuild the web interface.

Enter your connection settings on the app's first launch, then sign in with an
existing active warehouse account. No project API key is bundled in the source
configuration. Keep API keys out of the README and commits.

```powershell
flutter pub get
flutter run --release
```

## Build the APK

Run the build script from the project root to rebuild the interface, run app
tests, and create a release APK:

```powershell
.\tool\build_android.ps1
```

Output: **`artifacts/Stocklogger.apk`**.

Edit web screens in `web_app/src/` and the HTML entrypoints in `web_app/`.
The build script regenerates the bundled files in `assets/web_app/`.
Release builds currently use the development signing key; configure a private
release keystore before publishing to an app store.

## Project details

- [Architecture and original repository](docs/UPSTREAM.md)
- [Database configuration](docs/DATABASE.md)
- [Mobile layout and 3D performance](docs/PERFORMANCE.md)
- [Validation results](docs/VALIDATION.md)
