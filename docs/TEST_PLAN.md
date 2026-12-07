# Release test plan

Automated: formatter tests, amount validation, transfer exclusion, wallet balances, date comparison, empty data and assistant budget calculations. These tests are source-level additions, not evidence that CI passed.

Manual checks:
- Existing account, existing transactions and wallet totals before/after upgrade.
- Register, sign in, password reset, profile editing and sign out.
- Add/edit/delete income and expenses; cancel editor; invalid amount.
- Transfer between two wallets; delete both legs; ensure cash flow unchanged.
- Create/edit/remove monthly budget; check over-budget indication.
- Create/edit/remove card; blank vs zero balance; duplicate NFC tag.
- Android NFC disabled, absent, timeout, cancellation, app backgrounding, supported card and unreadable card.
- iOS/web fallback for manual card tracking.
- Assistant local answers, empty data, matched comparison period; online opt-in, invalid endpoint, server timeout, fallback.
- Check user A cannot access user B documents with Firestore emulator.
- Light/dark on real Android and iOS screens; keyboard and long numbers.
- Build Android APK and iOS simulator; physical device install and regression.
- Verify existing release link still points to 0.2.0 until a new artifact is published.
