# Phone performance and layout — 1.0.1

The Android app now defaults to a release APK for normal phone use. The previous
download was a debug build, which is intended for development.

The warehouse previously redrew continuously, including while hidden behind
other sections, at a forced pixel ratio between 2 and 3 and with 2048px shadows.
It now draws on demand, stops when stock/camera motion settles, and pauses when
hidden, scrolled off-screen or backgrounded. Mobile motion is limited to 30 FPS.
Touch devices use a maximum 1.25 drawing-buffer pixel ratio, disable expensive
shadows/antialiasing, and skip hover hit-testing during touch drags. Desktop
rendering retains shadows at 1024px. CSS size follows the available viewport;
the phone's physical display resolution is not changed.

Content-hashed UI assets are cached in the WebView and in a bounded native
asset cache. HTML and public project configuration remain uncached. Fonts are
bundled in the APK, removing the external Google Fonts startup dependency.
Their licenses accompany the bundle under `assets/OFL-*.txt`.

Phone layouts use the dynamic viewport height, a four-column navigation grid,
scrollable constrained dialogs, stacked cart lines and full-width form fields.
Wide data tables scroll inside their own containers. Short landscape screens
and keyboard-sized viewports remain scrollable. Mobile blur effects are removed
and controls receive larger touch targets.

Verification includes 73 web/scheduler tests, 11 Flutter tests, and 11 Chrome
browser cases spanning 320, 360, 393, 412, 600, 800 and 844 CSS-pixel widths, plus
a short keyboard viewport, cashier navigation and camera/background lifecycle
interaction, including rotation without reloading the workspace. Browser fixtures do not
contact the production database. The tests check page/navigation bounds, cart
width, capped canvas resolution, and zero additional draw calls while idle or
hidden. These are functional checks, not physical-device frame-time benchmarks.

The reported phone is an OPPO Reno8T. That physical handset is not connected to
this workspace, so final responsiveness should also be checked on the device.
The app supports the Android versions allowed by the Flutter/plugin minimum SDK
and requires an up-to-date Android System WebView. No claim is made that every
Android handset, OS version, accessibility configuration or inventory size has
been tested.

The current combined release APK is `artifacts/Stocklogger.apk` (version 1.0.4,
build 5, minimum Android API 24). Debug and release use the same app source;
this release includes all existing features and the 1.0.1 phone fixes.
Its signature was verified against the earlier
debug APK and matches, so it can be installed as an update. The APK contains
release AOT code for arm64-v8a, armeabi-v7a and x86_64. All 36 bundled UI assets
were compared byte-for-byte with the final generated bundle.
