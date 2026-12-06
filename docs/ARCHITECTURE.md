# MoneyFlow architecture

Feature-first Flutter layout: app composition, core theme/formatting, shared UI, then individual features.

- app: bootstrap, authentication gate, responsive workspace
- core: visual tokens and formatting
- features/auth: Firebase auth and profile operations
- features/finance: ledger models, repository, calculations and editors
- features/wallets: wallet model and presentation
- features/cards: card records, Android NFC bridge, presentation
- features/dashboard: monthly budget and summary
- features/analytics: cash-flow charts and categories
- features/assistant: deterministic calculations, optional authenticated HTTP client, chat interface

Existing Firestore paths and fields users/{uid}/transactions and users/{uid}/wallets are preserved. Existing wallets continue to be keyed by name in transaction records. Renaming wallets is deliberately not offered until a safe ID migration exists. New transfers add transferId and peerId and are written/deleted together. New collections are users/{uid}/budgets/{YYYY-MM} and users/{uid}/emoneyCards/{id}. Bank wallets may include cardPreset and cardStyle; these are display metadata, not payment credentials. Card illustrations share their wallet balance; no duplicate ledger entries.

Ledger balance includes all recorded entries, including future-dated records; monthly summary stops at the current calendar day. Card balance is a separate observation, not a ledger entry. Amount inputs accept integer rupiah. Legacy double records remain readable.

## NFC
Android uses native reader mode with a 20-second timeout and cancellation. SHA-256 of the tag UID is stored as a pseudonymous association, not authentication or a card number. Some cards randomize UIDs or are not readable. The app does not read protected sectors, write cards, emulate payment cards or perform top-ups. No iOS NFC entitlement is configured yet.

## Assistant endpoint
Local analysis requires no external provider. Optional HTTPS endpoint is supplied at build time:
flutter run --dart-define=MONEYFLOW_AI_ENDPOINT=https://your-server.example/assistant

POST JSON: question (string), summary (aggregate values, categories and date range).
Authorization: Bearer Firebase ID token.
Response: {"answer":"..."}

The backend must verify Firebase ID tokens for the correct project, rate limit by UID, validate inputs, enforce request size, use a server-side provider key, and avoid logging financial data or credentials. Treat question and summary as untrusted data. System policy should require evidence-based answers, no fabricated transactions, no autonomous financial actions, and explicit uncertainty. Backend source is included under server/assistant; deployment and activation are still required. No provider credentials are bundled. For web deployments configure narrowly scoped CORS.

## Security and release
Review deployed Firestore rules; all access must be constrained to the authenticated UID. Verify new collections are covered before deployment. Do not replace production rules blindly. Run flutter pub get, dart format lib test, flutter analyze, flutter test and target platform builds. Test real accounts, permissions, offline errors and physical NFC cards before shipping.
