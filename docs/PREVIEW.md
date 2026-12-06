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
- Drag the activity sheet upward or tap its handle; collapse it to see the cards.
- Add a bank wallet and choose the card model and finish; edit the selected bank card via Kartu.
- Jelajah > Preview login opens the same login screen with a simulated authentication adapter. No emails or OAuth requests are sent.
- Swipe the card deck or use the chevrons. Activity changes to match the selected wallet.
- Hide the amounts. The deck and activity panel do not expose amounts while hidden.
- Record a transaction or a transfer. The sample ledger and wallet totals update.
- Open Langganan and confirm a sample payment. The sample ledger and calendar update.
- Open Laporan > Kalender and select a day to inspect transactions and upcoming bills.
- Try light/dark mode.

Production has Firebase authentication, persistent transactions, the existing e-money/NFC and assistant features. The preview intentionally does not include every production feature, real bank artwork, actual card payments, installment or loan tracking, or live AI.

The in-app wordmark is text-only; native launcher art is not changed by this patch. The dock is separated from content to avoid covering scrollable rows. The activity panel is a DraggableScrollableSheet; drag the list or tap the handle to expand/collapse. Visual checks are still required on real Android/iOS devices. Google Sign-In and new Firestore rules require the existing configuration steps.

## Assistant
Tap Asisten in the toolbar or Jelajah. Try Arus kas bulan ini, Saldo per dompet, Jadwal langganan, and Sisa anggaran. Change a demo transaction or recurring bill and ask again to see updated calculations. No cloud request is issued from preview. The demo budget is Rp 2.500.000. Reset data clears the demo chat as well.

## Rendering regression
The chat suggestion and Explore action buttons use ShadButton leading/trailing slots and expands within bounded-width columns. Do not put an unconstrained Row with Expanded inside a ShadButton child. Long authentication labels use a bounded child. In debug mode, an initial layout failure can cascade into mouse_tracker assertions and null-size errors. Capture the first exception rather than modifying Flutter SDK assertions. Use flutter analyze, flutter test and a fresh browser run to verify the fix.

## Quick recording and budget
Production and local preview now share QuickEntryPage. Tap Catat (+), use the numeric keypad (including +, −, ×, ÷), select wallet/category, and save. The last categories come from matching recorded entries, not static suggestions. Title is optional; the selected category becomes the title when empty. Date and transfer destination are preserved. The preview stores transactions only in memory; no Firebase initialization. On Beranda the editable example budget uses the same BudgetProgress and editor as production. The assistant reads the changed demo budget. Full app/workspace isolation and notification/receipt/voice entry remain separate future work.

## Visual review and live AI
The web preview CI produces Chrome screenshots at 320x720, 390x844, and 430x932 in light and dark modes after a successful build. The screenshots are of the actual Flutter preview, not a design mockup. A browser screenshot is not a complete interaction test. Inspect the moneyflow-chrome-screenshots artifact for each successful run. For live Cloudflare AI use the separate authenticated application at port 8083 and deploy the exact CORS configuration described in server/assistant/README.md. No account data is transmitted from the isolated preview.

## Provider card gallery
From Dompet, press Tambah. Pick Bank, E-wallet, E-money, Tunai or Lainnya, search for a provider, tap a visual card, and change its finish. The selected preview updates immediately. Save to create a demo wallet; use Desain on any existing wallet to change appearance without renaming the wallet or changing its transaction history. The actual app uses the same gallery and stores preset/style fields in the existing wallet document. Asisten now uses inline opt-in instead of a confirmation modal; Cloud AI is available only in the authenticated app.

## Card system visual review

Run `flutter run -d chrome -t lib/preview_main.dart --web-port=8082`. To open the shared editor directly, navigate to `http://localhost:8082/?gallery=bsi`, `?gallery=mandiri-gold`, `?gallery=bri-tokopedia`, or any valid preset ID (optional `&theme=dark`). This is the actual Flutter editor with local demo storage. Save adds a demo wallet; production accounts are not accessed. Chrome CI captures six wallet viewport/theme images and eleven priority provider editor screenshots. Inspect actual artifacts before claiming visual approval.

## Build regression fixes
The first card system build failed because Dart parsed a compact ternary followed by a leading decimal point as the null-aware operator. Explicit numeric literals and spaced ternaries fix that syntax error. The 320 px transaction entry overflow was in the ShadButton internal row while secondary actions were visible. Use bounded, wrapping secondary action rows with the shadcn palette; keep the existing ShadButton keypad and primary save action. Test each calculator key and the optional title action before saving. Do not suppress rendering assertions or skip failing tests.

## Identity and glass review

Preview uses the demo display name Kahfi. From Beranda or Jelajah, see the creator credit; choose Tentang MoneyFlow to open the shared About page. Visit `http://localhost:8082/?page=home&theme=dark` or `?page=assistant&theme=dark` for direct visual review. CI now includes four additional Home/Assistant screenshots across light and dark mode. No real accounts are used by preview.

## Original identity review
The demo includes OVO and Superbank. Tap Daftar dompet below the carousel, search a provider, and select the saved demo wallet. In Asisten, adjust Simulasi hemat and use Bahas simulasi di chat to get a local explanation of the exact selected scenario. Direct editor URLs include `?gallery=superbank` and `?gallery=ovo`. These are original illustrative designs, not real linked bank accounts. The Chrome workflow also captures the Superbank editor.

## Assistant mode selection
Both Lokal and Cloudflare AI are now visible in preview. Cloudflare selection in the isolated demo explains that an authenticated app is required and never sends a request. For real cloud inference run `flutter run -d chrome -t lib/main.dart --web-port=8083`, sign in, select Cloudflare AI, and ask the suggested general financial-literacy question. The selected state means the health check succeeded, not that live inference is guaranteed. Some exact ledger questions and simulations intentionally remain local.

### Maybank preview
Open `http://localhost:8082/?gallery=maybank` to see the yellow-black design in the actual editor. The demo wallet picker includes Maybank; use Daftar below the carousel to search by provider. Test saving a Maybank preset, changing finishes and selecting existing wallets without exposing hidden amounts. The Chrome capture script includes Maybank.

### Desktop preview
Start the usual isolated demo on port 8082. Open `http://localhost:8082/?layout=desktop` at 1440x900 or wider; use `&page=assistant` or `&page=home` and `&theme=dark` to review other layouts. The default preview remains a mobile-sized viewport. Desktop uses the same wallet and assistant responsive components as production, without Firebase data. CI captures the desktop variants in both themes. The card face preserves the profile's exact letter case.

### Tagihan & cicilan
Visit `?page=bills`, `?layout=tablet&page=bills` or `?layout=desktop&page=bills`. The isolated preview has sample SPayLater, GoPayLater and gold installment records, with illustrative inputs. Add a plan, adjust terms, review its schedule, and mark a payment as recorded. Changes are in memory only. In the app, Firebase storage requires verified owner-scoped rules; see [FINANCING.md](FINANCING.md). Chrome captures bills at mobile/desktop and tablet sizes along with existing screens.
