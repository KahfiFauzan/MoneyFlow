# MoneyFlow

Personal finance tracker for Android, iOS and supported Flutter desktop/web targets. Flutter, Firebase Authentication, Cloud Firestore and shadcn_ui.

## Features
- Wallet-based transaction ledger, edit/delete/search/filter and paired internal transfers
- Monthly budgets, cash-flow and spending analysis
- E-money card records with manual balance observations
- Android NFC tag association (not issuer balance reading or top-up)
- Local finance assistant and optional authenticated AI endpoint
- Responsive navigation, light and dark mode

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

## Android download
[Published v0.2.0 APK](https://github.com/KahfiFauzan/MoneyFlow/releases/download/v0.2.0/MoneyFlow-v0.2.0.apk) — older release; does not contain the v0.3.0 changes until a new APK is built and published.

## Documentation
[Design](docs/DESIGN.md) · [Architecture](docs/ARCHITECTURE.md) · [Test plan](docs/TEST_PLAN.md)

[Portfolio](https://kahfifauzan.github.io/) · [ListNote](https://github.com/KahfiFauzan/ListNote)
