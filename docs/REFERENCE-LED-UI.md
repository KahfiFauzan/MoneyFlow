# Reference-led MoneyFlow UI
- Dashboard separates recorded balance from monthly cash flow. Quick actions include NFC, recurring payments and installments.
- New transactions require a selected wallet and type before amount editing, except edits and transfers launched from an already selected wallet. Subscription shortcuts use that wallet; installment shortcuts open the existing flexible-interest editor.
- Subscriptions and installments share one workspace with animated tabs. Financing plans are grouped by provider (PayLater, Pegadaian gold, other). Plans do not yet have a wallet field and confirmation does not automatically debit a wallet.
- NFC compatibility is explicit. Compatible Mandiri e-money balance reading is experimental; other cards are manual records.
- The preview uses the actual transaction filter/edit/delete controls, on isolated in-memory sample data.
- Flutter uses system typography, restrained glass surfaces and bounded motion, not the native Apple Liquid Glass API.
- GitHub Actions is pinned to Ubuntu 24.04 for Playwright 1.56.1 FFmpeg compatibility. CI must verify the full final commit and screenshots before main is updated.
