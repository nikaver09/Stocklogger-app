# Upstream and application structure

Source: https://github.com/nikaver09/Stock-logger

Imported commit: `fb8a44256b09422ef3f08d864c385ae84312d5c0` (main).

Last checked against a fresh `git fetch origin`: 2026-12-11. `origin/main`
still points to the imported commit; no newer upstream changes were available.
The current delivery remains `artifacts/Stocklogger.apk`, version 1.0.4/build 5.

The coverage audit confirmed all 29 upstream files under `src/`, `public/`,
`tests/` and `supabase/` are present in their corresponding local locations:
19 are byte-identical and 10 contain Android adaptations. The seven Supabase
files are unchanged. Three adapted tests differ only in relocated Supabase
paths; the other changes implement runtime configuration, hosted recovery,
bundled fonts and mobile rendering. All 229 upstream HTML control IDs are
retained across the workspace, sign-in and recovery pages. This is a source
coverage audit, not proof of every authenticated production workflow.

This is a Flutter Android app hosting a bundled copy of the original web UI in
Android System WebView, rather than a native-widget recreation. The original
Three.js warehouse scene, typography, colors, layouts, forms, role checks, POS,
inventory, returns, deliveries, suppliers, categories, user management, audit
logs, and account settings are preserved in `web_app/`.

`lib/` contains the native host, connection configuration, local asset server,
navigation, dialogs, and retry UI. `assets/web_app/` is compiled output from
`web_app/`; always rebuild it after web source changes. The local HTTP server
binds only to 127.0.0.1:18765. Keeping that origin stable preserves the existing
Supabase session and local rack arrangement across app launches.

Android cleartext traffic is permitted only to that loopback address. Supabase
traffic uses HTTPS. External HTTPS, phone and email navigation uses the device's
external apps; other origins cannot replace the bundled WebView document.

## Deliberate adaptations

- Added runtime public Supabase configuration, injected before application code.
- Added a hosted password recovery redirect. Email links cannot point to the
  app's local HTTP server.
- Relocated server functions and migration to the root `supabase/` folder and
  updated tests to read them there.
- Added native handling for JavaScript confirmation and alert dialogs.
- Added Android back navigation, a reload action, a loading indicator and retry.
- Disabled Android backup of app data, which includes WebView auth sessions.
- Disabled Kotlin incremental compilation to support the Windows workspace and
  Pub cache residing on different drive roots.

The Supabase database is the existing hosted project, not an offline clone. Its
rows are not in the GitHub repository. No migration has been run, no Edge
Function has been deployed, and no existing records have been changed by this
port. See `DATABASE.md` for the backend requirements.

The UI and fonts are bundled locally; authentication and data operations still
require a connection. Browser and Android WebView sessions are separate, so sign
in once in the Android app. Password reset completes on the existing hosted
website, then the user returns to the app and signs in with the new password.
