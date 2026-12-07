# MoneyFlow interactive preview — UI r10

The redesign is maintained on **moneyflow-v3-financing-review**. Do not start an old checkout or an older downloaded APK. Check the active branch and stop any old Flutter run before starting.

```powershell
git fetch origin
git switch moneyflow-v3-financing-review
git pull --ff-only origin moneyflow-v3-financing-review
git log -1 --oneline
flutter pub get
flutter run -d chrome -t lib/preview_main.dart --web-port=8084
```

The default URL http://localhost:8084/ now opens a 393 logical-pixel mobile layout in light mode. The desktop/phone icon switches layouts without restarting the app. Open http://localhost:8084/?page=subscriptions&theme=light&guide=off&layout=mobile in Chrome. The header must show **Mode demo · UI r11** and **Langganan**. If not, check the active checkout, terminate the old server and open a fresh browser window. Do not delete local changes or force reset.

## Actual interactive screens
- Home: `?page=home`
- Wallets: `?page=wallets`
- Subscription tab: `?page=subscriptions`
- Bills: `?page=bills`
- Installments: `?page=installments`
- Reports: `?page=reports`
- Transactions: `?page=transactions`
- Assistant: `?page=assistant`
- NFC: `?page=nfc`

Append `&theme=light&guide=off&layout=mobile` or `&theme=dark&guide=off&layout=desktop`.

Swipe subscription cards with touch or click-drag with a mouse, or use the arrow buttons. Tap the card for its real payment/edit controls. Wallet filtering applies to the carousel and list. New records require selecting a wallet and transaction type. Subscriptions and financing share tabs; installment records are manual and not automatic bank debits.

The preview uses isolated in-memory examples, not Firebase account data. For the authenticated app use `flutter run -d chrome -t lib/main.dart --web-port=8083`. Live AI requires authentication and its deployed Worker. NFC balance reading requires supported physical hardware; compatible Mandiri e-money reading is experimental.

## CI
GitHub Actions builds the real Flutter preview and captures actual screenshots and video. The artifact `moneyflow-mobile-preview` includes `moneyflow-revision.txt` containing the exact build commit. The current Chrome screenshot artifact is `moneyflow-chrome-screenshots`. Use the newest successful run for this branch, not older artifacts. Visual approval still requires inspecting the rendered UI.

## Chrome debug connection fallback (Windows)
If Flutter reports AppConnectionException or a failed websocket connection, stop the old run with Ctrl+C. To review the same Flutter app without Chrome's managed debug connection, run:

```powershell
flutter run -d web-server -t lib/preview_main.dart --web-hostname=127.0.0.1 --web-port=8085
```
Open http://localhost:8085/?page=home&layout=mobile&theme=light&guide=off manually in Chrome. This is an alternative development server, not a separate design. Chrome debugger features may be unavailable. For a static release preview, build with `flutter build web --release --target=lib/preview_main.dart`, then run `python -m http.server 8085 --bind 127.0.0.1 --directory build/web` from the project root after stopping the other server. Reload after rebuilding. Never disable the firewall as a blanket workaround.

## Dashboard wallet artwork
The dashboard reuses the actual BankCardPreview, CardCatalog and saved wallet finishes. Swipe the card or use its previous/next controls; tap it to open the matching wallet details. The balance and cardholder name use the selected account and saved records. The artwork is illustrative and is not a bank-issued card image. Dashboard privacy removes the card deck and amounts.

## UI r10
Separate routes: Tagihan `?page=bills`, Langganan `?page=subscriptions`, Cicilan `?page=installments`, Dompet `?page=wallets`. Wallet card artwork has locally bundled SVG provider marks, the selected ledger balance and existing animated reflection. The workspace has a separate ambient background light, enabled by default; disable via Jelajah settings or `motion=off`. Navigation uses local Lucide outline vectors and platform interface typography. Preview data is isolated demo data; issuer cards are illustrative, not official payment-card replicas. Brand asset license and attribution: docs/BRAND-ASSETS.md.


## UI r10
Card Page is a dedicated wallet route: full-size swipeable card first, matching mini-card strip, selected account activity and quick actions. Card selection during transfer reuses saved artwork in two horizontal strips. Source and destination cannot match. The fixed bottom dock has Beranda, Dompet, Catat, Jelajah and Asisten. Tabler thin-outline icons sit on glass surfaces. Superbank retains its original colored SVG symbol. BCA GPN and Mandiri GPN/Visa variants are illustrative MoneyFlow designs based on product names; see https://www.bca.co.id/individu/produk/simpanan/Tahapan/pasporBCAGPN and https://www.bankmandiri.co.id/mandiri-debit. Existing wallet design editing is restricted to its issuer. These are not bank-issued card replicas. Full UI verification requires the latest successful Flutter web and device builds.

## UI r11
Navigation, four dashboard actions, wallet actions, desktop sidebar and Explore now share Flutter CupertinoIcons. Active home/wallet/navigation states use filled variants. The Apple-inspired icon font is MIT-licensed `cupertino_icons`, not Apple's proprietary SF Symbols font. Glass surfaces, card pages, logos and wallet selectors remain unchanged.

## UI r12
Transactions use a compact cash-flow summary, single search field, segmented control and optional filter sheet. The app header exposes ID/EN on mobile and desktop. Preview supports `lang=en` or `lang=id`; UI settings remain stored separately from data. User-entered transaction titles and wallet names are never translated or rewritten. Language coverage is incremental, not a claim of full localization.

## UI r13
A unified steel-navy dark palette (background #142638, balance and cards #20364B, muted #294258) replaces charcoal panels on a blue canvas. Material and Shad surfaces agree in dark mode; header and dock use the same palette. Ambient background lighting is still animated but lower-contrast. The existing bank artwork remains unchanged. Cupertino Icons now also cover the dashboard balance, header, card navigation, transaction rows, and key assistant/entry controls. Some secondary controls may still use Material; the app does not bundle Apple's proprietary SF Symbols.

## UI r14
Dark mode uses muted midnight slate (#141B25 canvas, #222D3A card, #2B3746 secondary), with subtle animated steel-blue light. The main balance is 39 logical pixels, supporting amounts 19, and the existing swipeable home card expands to up to 340 pixels rather than 258. The mobile browser preview allows up to 430 logical pixels; smaller screens still use their actual available width. No bank artwork, storage, transaction logic, theme setting, or navigation changes. On short screens, the lower shortcuts may require a short scroll.

## UI r15 — approved midnight glass reference
Mobile home uses a large translucent balance hero with real clipped backdrop blur, animated curved reflections, colored income/expense glyph tiles and a 42px total. The selected wallet is a full-size branded card, with separate glass action panel on its dedicated page. The dark workspace paints two moving curved ribbons behind content; active glass heroes and cards repaint independently. Motion remains controllable, lifecycle-aware and respects reduce-motion/high-contrast settings. The central dock action uses the Cupertino plus symbol. Actual MoneyFlow brand, profile, data, and feature routes are preserved. Figtree is bundled locally for non-Apple platforms (SIL OFL); native Apple uses its system font. This is a Flutter approximation of the approved reference, not Apple's native Liquid Glass API. No invented status bar, avatar, or notification count.

The wallet hero now follows the drag displacement in real time and eases back when released, in addition to existing touch/mouse swipe and arrow navigation. The mobile wallet header keeps a compact aggregate balance and privacy action rather than a second oversized summary.

## UI r16 — matched glass modes and lighter rendering
Both light and dark use the same curved reflection composition. Light mode uses pearl-white glass with pale blue refracted edges. The dark palette and original bank artwork are preserved. Live backdrop blur is opt-in only for the native dock at sigma 6; web uses inexpensive tint and bevel. Repeated tiles, bubbles and heroes have no live blur. Static hero reflections are independently cached; the slow background painter is sampled at roughly 20 updates/s and the selected card sweep at 30 updates/s. Interactive gestures retain the normal frame clock. Reduced motion and lifecycle gates remain. These are rendering-cost reductions, not measured device FPS claims.

Assistant r16: the conversation is now a separate visual layout, with an editorial greeting, one featured prompt, quiet question rows, an inline local/cloud disclosure, glass answer surfaces with true source labels, and a multiline fixed composer. Voice drafts, copy, retry, data calculations, Worker opt-in and credential filtering are preserved. UI labels follow the language setting, but stored prompts and generated answers are not automatically translated.

## UI r17 — legible glass and compact transaction detail
Glass gradients now alpha-blend highlights over the requested base tint rather than exposing the underlying page at clear gradient stops. Transaction details use an opaque tinted glass sheet capped at 420 logical pixels (400 inner width) and 82% of the viewport height, with compact rows, a close action and a dimmed background. Explore also uses a solid glass panel. Phone/desktop preview switching is in Jelajah > Akun & pengaturan on sufficiently wide browsers, not a standalone monitor in the app header. The normal app layout continues to adapt automatically. No transaction behavior changed.

## UI r18 — card-first wallet management
Mobile Wallets uses a single large swipeable card, a compact control row (list, privacy, archive, add), a selected-account menu and action row, and activity below. The duplicate aggregate balance and miniature card strip are removed; the aggregate remains on Home. `Hapus dompet` archives the wallet reversibly rather than deleting financial records. Archiving requires a fresh online check for a zero recorded balance and no linked subscriptions (including paused). Archived wallets are excluded from active card, record and subscription pickers. Historical entries and report totals remain intact, and names are reserved for restore. Archive/restore are also available in the isolated demo. The current client performs checks before archive; older app versions do not understand archived state and concurrent writes through older versions or stale screens are not fully prevented. Production Firestore rules were not available for verification. No new APK/IPA release is published automatically by this commit.

## UI r19 — adaptive single-wallet home and explicit archive/delete
On mobile with exactly one active wallet whose balance equals the full ledger total, the saved bank/manual card becomes the only balance hero. Income, expenses and net monthly cash flow remain in a compact separate panel. Privacy masks both the card and monthly metrics, and the disabled one-card carousel arrows/counter are removed. Multi-wallet and inconsistent legacy/orphan balances retain an aggregate overview. Archive and permanent deletion are separate: archive preserves ledger history; only an archived wallet without any transactions or subscriptions can be permanently deleted. The repository rechecks server data and deletes only the wallet document. The archived list blocks deletion where history is present. Cross-device concurrent writes and outdated clients remain a limitation of this client-side implementation; production Firestore rules have not been verified.

## UI r20 — manual wallet contrast
New manual wallets use a brushed silver finish, and existing manual Navy cards render a brighter steel-blue rather than merging into the midnight app background. Titanium is a distinct mid-gray. Only the custom/manual palette is changed; issuer-specific presets and stored wallet names, styles, balances and transactions are preserved. Manual cards show the actual wallet name on the card face and use an engraved curve motif. Manual wallets can choose Silver, Titanium, Navy, Green, Cream or Indigo in the card editor. This applies to the same card widget in Home, Wallets and entry selectors.

## UI r21 — illustrated manual wallet
The manual/default card has a dedicated layout and an original vector savings mascot. The name and recorded balance are separate from the artwork; the amount scales to fit its own column. The mascot uses a single 1.25-second entrance (a gold coin falls into a small piggy bank, followed by a soft bounce and blink). It is static in pickers, with reduced motion or when the workspace's color motion is disabled; hidden routes, inactive tabs and backgrounded apps stop the controller. The painter is isolated in a repaint boundary and does not use an extra shader blur, GIF, network asset or repeating ticker. Existing bank card designs, stored wallet style, ledger values and archive policy are unchanged.

## UI r22 — consistent Cupertino Explore menu
The actual app and isolated preview now explicitly select Cupertino icons for every Explore action, including distinct bill, transaction, installment, calculator, report, review, language and motion symbols. The menu uses a quiet grouped surface, small 32px icon tiles, 21px symbols, readable wrapping and 55px minimum tap targets, with single-column fallback for narrow width or large text. The existing modal close/route behavior and all feature callbacks are preserved. No new icon dependency, live blur or animation controller was added.

## UI r23 — discoverable wallet archive controls
Selected cards display two explicit actions directly beneath the card: Archive card and View archive (count). The existing Manage menu remains labelled and contains the archive action as well. Empty archive shows instructions and a return button instead of an unexplained blank list. The double-layer bottom sheet is replaced with a single opaque glass surface. When no active wallet exists the archive remains accessible beside Add wallet. No changes to balance, history, Firebase data or permanent deletion safeguards.

## UI r24 — transaction and subscription feedback
Recorded balances appear on every transaction wallet selector, with a before/estimated-after summary. Subscription payments display the actual last recorded payment and a receipt for the scheduled occurrence, with the next due date separate. New entries, edits, transfers (one notification), recorded subscriptions and installment status changes trigger private, local device notifications only after the successful explicit write. Enable/disable transaction notifications or test the sound in Notifications & review. OS permissions, Focus, silent mode and notification channel settings remain authoritative; no push from other devices or fabricated bank events. Cloud connection checks can be cancelled and bounded; live Cloudflare inference still needs a working deployed Worker and Firebase login. NFC distinguishes missing native bridge and signing permission failure; actual iOS NFC still requires authorized provisioning and physical compatible cards.
