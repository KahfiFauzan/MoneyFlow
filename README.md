# MoneyFlow

Personal finance tracker for Android, iOS and supported Flutter desktop/web targets. Flutter, Firebase Authentication, Cloud Firestore and shadcn_ui.

## Features
- Wallet-based transaction ledger, edit/delete/search/filter and paired internal transfers
- Monthly budgets, cash-flow and spending analysis
- Bank wallet card templates: Mandiri, BCA Xpresi, Paspor, and other issuers; selectable Blue, Black, Gold, Platinum, Titanium and more
- E-money card records with manual balance observations
- Android NFC tag association (not issuer balance reading or top-up)
- Local finance assistant and Cloudflare Workers AI backend (deploy and opt in to use live inference)
- Responsive navigation, light and dark mode

## Current UI preview (review branch)
The current UI is on `moneyflow-v3-financing-review`. The older main release does not include this redesign. [Run the interactive preview](docs/PREVIEW.md).

## Development
```bash
git clone --branch moneyflow-v3-financing-review https://github.com/KahfiFauzan/MoneyFlow.git
cd MoneyFlow
flutter pub get
flutter analyze
flutter test
flutter run
```
Configure Firebase for your own environment and ensure Firestore rules protect per-user data and allow the new subcollections. See the architecture document before configuring online AI.

## Generative assistant
[Deploy the AI backend](server/assistant/README.md). The model is scoped to MoneyFlow and personal finance; live inference requires a deployed HTTPS endpoint. The app defaults to the MoneyFlow Worker URL; override it using MONEYFLOW_AI_ENDPOINT if deploying your own backend. Users must explicitly enable online AI.

## Android download
[GitHub Releases](https://github.com/KahfiFauzan/MoneyFlow/releases) — look for `MoneyFlow 0.3.0 (r17 preview)` and download `moneyflow.apk` once the release build is published. The older [v0.2.0 APK](https://github.com/KahfiFauzan/MoneyFlow/releases/download/v0.2.0/MoneyFlow-v0.2.0.apk) does not include the redesign. The r17 APK is a debug-key-signed test/portfolio build, not production distribution; back up your data before replacing an APK with a different signing key.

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
