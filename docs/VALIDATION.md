# Validation — 2026-12-11

## 1.0.4 fresh phone APK

- Delivered `artifacts/Stocklogger.apk`, version 1.0.4, build 5, 51,451,116 bytes.
- Regenerated the web bundle from source and rebuilt the release APK.
- All 95 automated checks passed: 73 web/scheduler tests, 11 Flutter tests,
  and 11 Chrome browser cases. Flutter analysis found no issues.
- Added and passed an in-session rotation/resize check spanning portrait,
  landscape and narrow phone widths, checking canvas size, pixel ratio,
  navigation bounds and that the product cart remains usable afterward.
- Rechecked layout sizes from 320 through 844 CSS pixels, keyboard-sized
  viewports, idle rendering, camera movement and app background/resume behavior.
- The existing phone performance and responsive layout implementation is
  retained; no new performance improvement is claimed from rebuilding alone.
- Verified release manifest, minimum API 24, arm64-v8a/armeabi-v7a/x86_64 AOT
  code, matching earlier signing certificate, and all 36 UI assets byte-for-byte.
- Default release delivery now creates only `artifacts/Stocklogger.apk`.
- SHA-256: `D9B850168C15F4F57A306A30526350F3D4E1DC0570E44B14230256C418342A6A`.
- Physical OPPO Reno8T frame rates and live business workflows still require
  device validation. Browser checks do not establish smoothness on every phone.

## 1.0.3 debug/release feature audit and rebuild

- Delivered `artifacts/Stocklogger.apk`, version 1.0.3, build 4, 51,451,096 bytes.
- Compared the original debug APK's HTML controls with release: all 201 workspace,
  21 sign-in and 7 password recovery control IDs are retained (229 total).
- Debug and release public backend configuration is identical. No debug-only
  feature switches were found in app source, web source or Android app source.
- All 36 UI assets match the previously tested 1.0.2 bundle; its 94 passing
  automated checks remain applicable. No business logic or layout changed in
  this rebuild; those tests were not repeated for the version-only update.
- Release compilation succeeded; verified version 1.0.3/build 4, minimum API 24,
  no debuggable flag, all three release architectures, byte-for-byte UI bundle
  integrity and the matching original debug signing certificate.
- SHA-256: `B95B9A0C0FBC14BCC84413D4C85079D66EFB5AAFB2E67F05ABDB6EB10EC18CCF`.
- Physical OPPO Reno8T performance and live business workflows remain untested
  on this handset.

## 1.0.2 combined APK

- Delivered as `artifacts/Stocklogger.apk`, version 1.0.2, build 3.
- Includes the shared app features and all 1.0.1 performance/layout fixes.
- Rebuilt web assets; 73 web tests, 11 Flutter tests and 10 browser cases passed.
- Flutter analysis reported no issues; the release Android build succeeded.
- APK size: 51,451,096 bytes. Minimum Android API 24; arm64-v8a,
  armeabi-v7a and x86_64 release code included.
- Verified the signature matches the earlier debug APK and all 36 bundled UI
  assets match the freshly generated bundle byte-for-byte.
- SHA-256: `2CC06B77E9F1A644EDF25FCBDD4E5A21074A790F73EDE4AD19CA13DB75C71868`.
- Physical OPPO Reno8T testing remains outstanding.

## 1.0.1 phone performance update

- 73 web/scheduler tests and 11 Flutter tests passed.
- 10 browser cases passed across phone/tablet sizes, landscape, keyboard-sized
  viewports, admin/cashier navigation, populated carts and camera interaction.
- Verified zero additional draw calls when idle, hidden or backgrounded, and
  verified that orbit interaction resumes rendering.
- Flutter analysis reported no issues; the production web build passed.
- Release APK built successfully: 51,451,096 bytes, version 1.0.1, build 2.
- Verified the APK signature matches the previous debug APK for update installs.
- Verified every bundled UI file matches the final generated bundle and that
  release AOT code is present for arm64-v8a, armeabi-v7a and x86_64.
- The reported OPPO Reno8T was not connected, so physical-device responsiveness
  and authenticated business workflows still need handset verification.

## 1.0.0 baseline

- Web production build: passed with Vite 8.3.3.
- Upstream web/Auth/role/Edge Function tests: 68 passed.
- Flutter configuration, asset routing, HTTP server and setup-form tests:
  11 passed.
- Flutter static analysis: no issues.
- Pixel 6 Android emulator integration test: passed. Verified the real bundled
  sign-in page loads, runtime public configuration is present, empty sign-in
  submission produces the expected validation message, and reload clears the
  initial loading overlay.
- Dependency audit after the Vite patch: zero reported vulnerabilities.
- Public Supabase connectivity: Auth settings returned HTTP 200. Zero-row table
  probes reached all ten expected relations; deliveries correctly refused
  anonymous access. No business records were retrieved or modified.
- Android debug APK compilation: passed after disabling Kotlin incremental
  caches for the Windows C:/E: source-path mismatch.

The Android integration test deliberately does not sign in or submit a sale,
stock movement, return, delivery, product edit, or account change against the
existing database. Those workflows, both account roles, live RLS/RPC enforcement,
and hosted email recovery still need validation using authorized accounts in
staging before production distribution.

The app hosts the original UI in Android System WebView. It is not a native
Flutter rewrite of each screen. No database schema or records were cloned; the
application points to the existing Supabase project using its public settings.
