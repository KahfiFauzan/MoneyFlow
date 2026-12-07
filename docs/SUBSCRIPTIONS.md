# Subscription tracking and design preview

From the root of MoneyFlow, run:

```powershell
flutter pub get
flutter run -d chrome -t lib/preview_main.dart --web-port=8081
```

This entry point uses the real subscription UI with an isolated in-memory sample list. It does not initialize Firebase or call the AI Worker. Prices are fictional examples, not provider price quotes. Add/edit/pause/delete/confirm and light/dark mode work against the local preview; reload resets the examples. On mobile select the actual device instead of chrome.

Production: open Ringkasan > Langganan. Create a wallet first. The data is stored under users/{uid}/subscriptions/{id}; confirm payment manually to atomically create one expense entry in users/{uid}/transactions/sub_{id}_{YYYY-MM-DD} and advance the schedule. Existing transaction fields are retained. Edits/deletion of a subscription do not cancel a real service or delete previous ledger entries. Paid records use the date of manual confirmation. The date shown on the schedule is the planned due date.

Firestore: confirm deployed rules permit only the signed-in user's subscription documents and transaction documents, including the new deterministic IDs. No production rules were deployed. Test authorization, concurrent confirmation, paused subscriptions, and offline errors before release. Confirmed ledger entries should not be treated as actual bank payments. No push notifications or automatic debits are implemented.

iOS has a Cupertino-style wheel date picker; Android/web retain the Material calendar. All share the same business logic and layout. This feature does not implement a complete native iOS redesign.

```powershell
flutter analyze
flutter test
```

CI and real-device visual checks are required before releasing.
