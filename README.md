# MoneyFlow

Personal finance tracker for Android, iOS and supported Flutter desktop/web targets. Flutter, Firebase Authentication, Cloud Firestore and shadcn_ui.

## Features
- Wallet-based transaction ledger, edit/delete/search/filter and paired internal transfers
- Monthly budgets, cash-flow and spending analysis
- Bank wallet card templates: Mandiri, BCA Xpresi, Paspor, and other issuers; selectable Blue, Black, Gold, Platinum, Titanium and more
- E-money card records with manual balance observations
- Android experimental read-only NFC balance adapters for Mandiri, Flazz, BRIZZI and TapCash; tag association and optional saved-balance refresh (no top-up)
- Local finance assistant and Gemini / OpenRouter online education gateway (deploy and opt in to use live inference)
- Responsive navigation, light and dark mode

## Current UI preview (review branch)
The current MoneyFlow source and UI are on `main`. The older development branch remains in the repository history. [Run the interactive preview](docs/PREVIEW.md).

## Development
```bash
git clone https://github.com/KahfiFauzan/MoneyFlow.git
cd MoneyFlow
flutter pub get
flutter analyze
flutter test
flutter run
```
Configure Firebase for your own environment and ensure Firestore rules protect per-user data and allow the new subcollections. See the architecture document before configuring online AI.

## Generative assistant
[Deploy the AI backend](server/assistant/README.md). Gemini 3.5 Flash-Lite is primary and OpenRouter Free is the fallback. Online mode sends general conversational text and up to four prior online exchanges after opt-in; account records stay local. Do not enter sensitive information. Versioned product knowledge and evaluation cases are maintained in the AI backend. Live inference requires a deployed HTTPS endpoint. The app defaults to the MoneyFlow Worker URL; override it using MONEYFLOW_AI_ENDPOINT if deploying your own backend. Users must explicitly enable online AI.

## Android and iPhone downloads
[GitHub Releases](https://github.com/KahfiFauzan/MoneyFlow/releases) — download the APK and unsigned IPA from the newest published portfolio prerelease. The requested r29 release is built from main and published only when backend, Flutter, native NFC and APK signing checks pass and the IPA is packaged successfully. Android uses the permanent owner signing key for the signed release; iPhone requires Sideloadly or valid Apple signing. The previous [r27 preview](https://github.com/KahfiFauzan/MoneyFlow/releases/tag/v0.3.0-preview.27) remains available with its debug-signed APK. Verify data sync and backups before changing signing identity. See [Android signing guide](docs/ANDROID-RELEASE-SIGNING.md). Deploy the matching assistant Worker separately to activate the latest online AI behavior.

## Documentation
[Design](docs/DESIGN.md) · [Architecture](docs/ARCHITECTURE.md) · [Test plan](docs/TEST_PLAN.md)

[Portfolio](https://kahfifauzan.github.io/) · [ListNote](https://github.com/KahfiFauzan/ListNote)

## Windows build diagnostics

Run `flutter analyze --no-fatal-infos`, `flutter test` and `flutter build windows --debug`.
The precompiled Firebase C++ libraries may not ship their original PDB debug
symbols. In MSVC Debug builds the app target suppresses only LNK4099; this
does not repair or restore vendor symbols. All other warnings and errors
remain visible. To inspect LNK4099 again, configure CMake with
`MONEYFLOW_SUPPRESS_VENDOR_PDB_WARNINGS=OFF` (or set its default to OFF in
windows/runner/CMakeLists.txt), and reconfigure the build.
If the app actually fails to build, keep the first error and final build
summary. See the Windows build workflow for CI results.

### iPhone / iPad
See [iOS build and signing guide](docs/IOS.md). The development branch produces an unsigned device IPA artifact through GitHub Actions; Apple signing is required for installation.
