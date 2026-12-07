# MoneyFlow UI refinement

- Keep the existing logo and bank card artwork. Standard Material icons replace custom navigation artwork. Quiet neutral light/dark colors with restrained glass navigation and composer.
- Horizontal swipes and previous/next controls select mobile wallets. Desktop keeps the account list and activity side by side. Four visible wallet actions: record, transfer, subscriptions, reports.
- Wallet-originated subscriptions and reports open scoped to the selected wallet. Global views retain the all-wallet option. Subscription scope applies to estimates, upcoming dues, active/paused rows and the new subscription editor's default wallet.
- Reports support 1, 3, 6, 12 month ranges, animated bars and wallet scope. Unallocated financing obligations appear only in the all-wallet report.
- Transaction picker adds wallet icon and clear empty selection. AI keeps the local/cloud modes, privacy disclosure and financial calculations.
- No database migration, new dependencies or bank payment integration. Glass is a Flutter approximation, not Apple's native Liquid Glass API.

## Verification
Regression tests added for wallet swipe and scoped reports/subscriptions. The branch's existing CI runs Flutter analyze, tests, Android build and Chrome preview. The editing environment did not have Flutter or a direct GitHub network connection; inspect CI and actual screenshots before merging.
