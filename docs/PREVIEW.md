# MoneyFlow interactive preview — UI r5

The redesign is maintained on **moneyflow-v3-financing-review**. Do not start an old checkout or an older downloaded APK. Check the active branch and stop any old Flutter run before starting.

```powershell
git fetch origin
git switch moneyflow-v3-financing-review
git pull --ff-only origin moneyflow-v3-financing-review
git log -1 --oneline
flutter pub get
flutter run -d chrome -t lib/preview_main.dart --web-port=8084
```

The default URL http://localhost:8084/ now opens a 393 logical-pixel mobile layout in light mode. The desktop/phone icon switches layouts without restarting the app. Open http://localhost:8084/?page=subscriptions&theme=light&guide=off&layout=mobile in Chrome. The header must show **Mode demo · UI r5** and **Langganan & cicilan**. If not, check the active checkout, terminate the old server and open a fresh browser window. Do not delete local changes or force reset.

## Actual interactive screens
- Home: `?page=home`
- Wallets: `?page=wallets`
- Subscription tab: `?page=subscriptions`
- Installment tab: `?page=bills`
- Reports: `?page=reports`
- Transactions: `?page=transactions`
- Assistant: `?page=assistant`
- NFC: `?page=nfc`

Append `&theme=light&guide=off&layout=mobile` or `&theme=dark&guide=off&layout=desktop`.

Swipe subscription cards with touch or click-drag with a mouse, or use the arrow buttons. Tap the card for its real payment/edit controls. Wallet filtering applies to the carousel and list. New records require selecting a wallet and transaction type. Subscriptions and financing share tabs; installment records are manual and not automatic bank debits.

The preview uses isolated in-memory examples, not Firebase account data. For the authenticated app use `flutter run -d chrome -t lib/main.dart --web-port=8083`. Live AI requires authentication and its deployed Worker. NFC balance reading requires supported physical hardware; compatible Mandiri e-money reading is experimental.

## CI
GitHub Actions builds the real Flutter preview and captures actual screenshots and video. The artifact `moneyflow-mobile-preview` includes `moneyflow-revision.txt` containing the exact build commit. The current Chrome screenshot artifact is `moneyflow-chrome-screenshots`. Use the newest successful run for this branch, not older artifacts. Visual approval still requires inspecting the rendered UI.
