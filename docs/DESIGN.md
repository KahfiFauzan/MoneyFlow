# MoneyFlow — design system

## Direction
A personal finance ledger, not a bank or an enterprise dashboard. Use a compact editorial layout, restrained financial colors, clear typography, and purposeful interaction. The Flutter app uses shadcn_ui 0.61.2 with material_ui 1.12.0 and cupertino_ui 1.1.7 for adaptive controls. Do not add React or Tailwind dependencies to the Flutter app.

## References and what to take from them
- [Radix UI](https://www.radix-ui.com/primitives), [Base UI](https://base-ui.com/), [React Aria](https://react-spectrum.adobe.com/react-aria/): accessible component behavior, keyboard focus, labels, states, composition; principles only.
- [Mantine](https://mantine.dev/), [MUI](https://mui.com/): consistent spacing, dense lists, filter patterns and forms for complex data.
- [HeroUI](https://www.heroui.com/): deliberate interaction states and modern visual rhythm; not a Flutter dependency.
- [daisyUI](https://daisyui.com/), [Flowbite](https://flowbite.com/), [Preline](https://preline.co/): examples of simple, repeatable component structure. No Tailwind in the mobile build.
- [Magic UI](https://magicui.design/), [Aceternity UI](https://ui.aceternity.com/): references for restrained transitions only. Do not use their landing-page effects in a finance ledger.
- [Wallet by BudgetBakers](https://budgetbakers.com/), [Money Manager](https://realbyteapps.com/), [Revolut](https://www.revolut.com/): ledger readability, clear account organization, card hierarchy, and spending breakdowns. Not replicas.
- [Flutter Shadcn UI](https://pub.dev/packages/shadcn_ui), [Flutter responsive and adaptive design](https://docs.flutter.dev/ui/adaptive-responsive): implementation references.

## Identity
- Brand mark: original geometric MF monogram; white M and pale blue F on a deep navy square.
- SVG source: assets/images/moneyflow_mark.svg. The app uses the matching PNG; native icons are generated with dart run flutter_launcher_icons.
- No coin, wallet, leaf, arrow-chart or sparkle logo. No gradient, glow, glass effect or neon green.
- Main navy #142A50, primary light #254A91, background #F8FAFC, light border #DCE3ED.
- Dark background #101C30, surface #17263D, text #E8EEF8, accent #93C5FD, border #354863.
- Inflow blue #2453A6 / #93C5FD; outflow muted red #B43A3A / #F0A0A0. Green may appear only in a user-selected bank card style; it is not a MoneyFlow brand or default.
- Use bundled shadcn typography and native text scaling. Amounts should be easy to compare. Avoid all-caps headings and unnecessary font weights.
- Component radius 8; dialog 12. Prefer flat surfaces, 16px narrow-screen padding, 32px wider-screen padding, and 8/12/16/24/32 spacing increments.

## Layout
- Ringkasan: dominant recorded balance, hide/reveal control, monthly income/outflow and net, action row, monthly budget, recent transactions. No repeated KPI grid. Transfer is disabled until two wallets exist.
- Transaksi: search, filters, clean chronological rows with menu actions.
- Dompet: bank cards and wallet ledger are related but not duplicated. E-money observations are separate. Clearly label all card illustrations, not official bank artwork.
- Analitik: readable chart and real ledger figures; distinguish inflow/outflow with labels as well as color.
- Asisten: conversational thread, unobtrusive source labels and actual calculation evidence; no AI mascot or sparkle.
- Responsive: bottom navigation for compact screens; extended rail for wide screens.
- Login: compact wordmark and accessible form labels. No marketing slogans.

## Workflow and integrity
1. Sign in or register, then create a wallet and record transactions.
2. Add/edit/search/filter entries. Transfers are paired and atomic; exclude them from cash flow.
3. Set monthly budget and compare it to recorded spending.
4. Add a bank card template without requiring sensitive card data.
5. Add e-money observation, optionally associate a physical NFC tag on Android; no issuer balance read.
6. Use local assistant or explicitly opt in to the online assistant.

## Acceptance
- All actions are implemented, with clear disabled, loading, empty and error states.
- No fabricated sample balances or demo charts in real accounts.
- Check 320/360/390px, tablet and desktop, text scaling, both themes, keyboard navigation and contrast.
- Verify amount formatting, long labels, real transaction records and icon rendering.
- Regenerate launcher icon assets after brand changes: flutter pub get, dart run flutter_launcher_icons.
- Review platform build, widget tests and real device screenshots before release.

## Native product refinement
- Replace repeated web-style tiles with one focused action flow, a lean mobile tab bar, and full-screen mobile transaction entry with a persistent save action.
- Transactions: date groups, kind/period/wallet filters, per-selection totals, and tap-to-open details. Keep transfer pairs atomic.
- Ringkasan: interactive 7/30/90-day recorded-balance line, wallet shortcuts, and real ledger-only amounts. The trend ends today; total recorded balance may include future-dated records.
- Analitik: select 3/6/12 months and tap bars to inspect the selected month, then tap a category to see its entries.
- Card templates: different restrained, original geometric patterns for Mandiri and BCA-inspired cards; never copy issuer security elements or imply real payment functionality. Open wallet history from the card or list.
- Assistant: conversational answer surface with copy action and collapsible calculation evidence. No decorative AI avatar.
- Verify screen sizes and actual device behavior before claiming design completion. Do not call a code-only review a visual test.

## Recurring payments experiment
Reference: [SAVVR recurring payments](https://savvr.app/help/catat/transaksi-rutin), [Savr Finance](https://www.savrfinance.com/) and platform date pickers. Use one clear monthly equivalent, upcoming due amount, date-sorted services and explicit confirmation. Catalog entries supply service names only; users enter their actual prices. The feature does not pay providers or cancel real subscriptions. Avoid copying brand artwork or presenting sample prices as official. iOS uses a wheel date picker; Android/web use a calendar. Keep the preview entry point separate from production Firebase data. The shared Threads post was not accessible; its visual design has not been reproduced.

## Mobile-first visual direction (user-provided screenshots)
- Wallets use a navy canvas, swipeable bank/wallet card deck with adjacent cards visible, total balance visibility and a continuous rounded activity panel. Activity follows the selected wallet. Catat and Transfer preselect the wallet. Illustrations do not represent real issuer cards or credit limits.
- Floating-style dock: Beranda, Dompet, central Catat, Laporan, Jelajah. Secondary actions live in a bottom sheet; wide production layouts retain a rail.
- Calendar combines actual ledger dates and the next scheduled subscription occurrences. Select a day to inspect totals, entries and bills, or record an entry with that date prefilled.
- Subscription cards use restrained service-specific colors above the full list. The feature tracks recurring expenses, not loan installments or automatic provider debits.
- In-app brand is a text wordmark while the permanent app icon is reconsidered. Native launcher assets remain unchanged in this iteration.
- Do not replicate the reference app's lime green, illustrations, exact card artwork, logo or brand.
- Preview: `flutter run -d chrome -t lib/preview_main.dart --web-port=8082`. The isolated sample shell now opens the actual wallet showcase, with local ledger, subscription and calendar interactions. Preview changes reset on restart and never touch Firebase. The preview is not a substitute for real-device visual testing.

## Mobile installation refinement
- Default to the wallet page after sign-in; keep Ringkasan one tap away.
- Use a navy identity header and one rounded sign-in surface, with password visibility, autofill and explicit error states.
- Share the balance overview and circular quick actions with the preview. No decorative drag handle on a non-draggable section.
- Keep Android application ID and Firebase project unchanged for in-place upgrade compatibility.

The current branch uses standalone design widget packages. Do not reintroduce deprecated Flutter Material/Cupertino imports. Run strict `flutter analyze` and `flutter test` before building the APK.

## Interactive mobile iteration
Use the user-provided screens as interaction references, not visual assets: independently designed card art, neutral light canvas, restrained navy accent, actual draggable activity panel and a labelled shadcn button dock. Login and reset use ShadInput and ShadButton variants. The same wallet editor is used for preview and production. Use platform components only for native functionality. Review rendered screens before accepting the design; a code change is not visual approval.

## Chat experience
The assistant has a direct toolbar entry point, a readable conversation layout, a shadcn composer, guided prompts, copy and retry, clear conversation, and a separate opt-in cloud mode. Keep known wallet and subscription calculations local. Do not send new local-only context fields to the existing Worker API. Preview uses the same chat UI with mock ledger data and no network calls. Chat history is in memory for the active session, not persisted to Firestore. Use the existing cloud endpoint with the user's explicit opt-in and valid Firebase token; real inference and production Firestore permissions require device tests. Explore now uses a concise menu of labelled actions rather than generic tiles.
