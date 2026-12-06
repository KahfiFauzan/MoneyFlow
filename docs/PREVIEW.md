# Mobile preview

Run from the MoneyFlow repository root:

```powershell
git switch moneyflow-v3-refactor
git pull --ff-only origin moneyflow-v3-refactor
flutter pub get
flutter run -d chrome -t lib/preview_main.dart --web-port=8082
```

The preview opens a wallet-first mobile shell constrained to a maximum width of 460 logical pixels. It reuses the production wallet carousel, activity panel, calendar, subscription page, mobile dock and reports. It has a separate in-memory dataset, a local record/transfer editor and mock wallets; Firebase and the cloud assistant are never initialized. The reset action and a full restart restore examples.

Try:
- Swipe the card deck or use the chevrons. Activity changes to match the selected wallet.
- Hide the amounts. The deck and activity panel do not expose amounts while hidden.
- Record a transaction or a transfer. The sample ledger and wallet totals update.
- Open Langganan and confirm a sample payment. The sample ledger and calendar update.
- Open Laporan > Kalender and select a day to inspect transactions and upcoming bills.
- Try light/dark mode.

Production has Firebase authentication, persistent transactions, the existing e-money/NFC and assistant features. The preview intentionally does not include every production feature, real bank artwork, actual card payments, installment or loan tracking, or live AI.

The in-app wordmark is text-only; native launcher art is not changed by this patch. The dock is separated from content to avoid covering scrollable rows. The activity panel is a scrollable section, not a draggable overlay. Visual checks are still required on real Android/iOS devices. Google Sign-In and new Firestore rules require the existing configuration steps.
