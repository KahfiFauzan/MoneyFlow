# MoneyFlow — DESIGN.md

Status: **Canonical product design specification.** This document defines the target experience and acceptance criteria, not a claim that all features are implemented. It applies to Android, iOS, and the browser preview. Use it before designing or changing any screen.

## 1. Product direction

MoneyFlow is a fast, reliable personal finance ledger for Indonesia. The experience is mobile-first, practical, compact, and calm. It is not a bank, payment processor, generic ERP dashboard, or landing page.

- **Functional reference:** SAVVR and the wallet, calendar, recurring payment, and navigation screenshots supplied by the project owner. Take interaction patterns, not visual assets, exact compositions, illustrations, logos, or proprietary artwork.
- **Visual identity:** original MoneyFlow, restrained navy and neutral surfaces. No copy of the reference application's lime-green identity.
- **Implementation:** Flutter, with `shadcn_ui` as the primary component library. The current development baseline is shadcn_ui 0.61.2, material_ui 1.12.0, and cupertino_ui 1.1.7. Verify package APIs against the installed versions. Use native/adaptive platform widgets for platform-specific capabilities. Do not install React shadcn/ui, Tailwind, or web-only UI dependencies into Flutter.
- One shared feature-first codebase; adaptive navigation, sheets, date pickers, focus, safe areas, back behavior, and haptics for iOS and Android. Do not produce separate business logic for each platform.

## 2. Rules against generic AI-generated UI

| Element | Required |
| --- | --- |
| Hierarchy | One dominant number or task per screen. Use whitespace and typography instead of repeated card grids. |
| Surfaces | Flat, functional, thin 1 logical-pixel borders or separators; no thick shadows, glowing outlines, or arbitrary decorative gradients; limited frosted surfaces as defined in the identity revision below. |
| Color | Navy accent, neutral backgrounds, semantic inflow/outflow and status colors. Color cannot be the only status indicator. |
| Typography | Native text scaling, short labels, sentence case, consistent Indonesian interface. No motivational marketing copy or decorative eyebrow labels. |
| Numbers | Tabular figures (`FontFeature.tabularFigures()` where supported), right-aligned comparable amounts, clear signs, Indonesian rupiah formatting. Use fitting/wrapping without shrinking to unreadable sizes. |
| Density | Prefer 48–60 logical-pixel transaction rows with two text lines; use thin dividers and limited padding. Increase height for accessibility. |
| Components | ShadButton, ShadInput, ShadSelect, ShadDialog, and other suitable supported shadcn_ui primitives. Reuse consistent states and shared wrappers. |
| Interaction | Meaningful movement only: slide, swipe, expand, focus, press feedback, state change. Respect reduced motion. |
| Icons | Consistent line icons; label unfamiliar or primary actions. Avoid emoji as permanent product icons. |
| Empty state | Say what is missing and provide the next relevant action. Never fabricate transaction amounts or progress. |

Avoid the following: KPI cards for every metric, huge hero banners, redundant breadcrumbs, excessive pill badges, giant gaps, arbitrary gradients, nonfunctional controls, and generic AI sparkle/mascot graphics.

## 3. Design tokens

Use the current development palette as the starting point. Centralize tokens in `lib/core/app_theme.dart`; reconcile the code when changing this specification.

| Token | Light | Dark |
| --- | --- | --- |
| Canvas | #F4F7FB | #0F172A |
| Surface | #FFFFFF | #162238 |
| Primary text | #172437 | #F0F5FC |
| Secondary text | #53657D | #A9B9D0 |
| Primary action | #245DC0 | #9AC8FF |
| Border | #D7E1EE | #35465F |
| Muted surface | #EAF0F7 | #202E45 |
| Inflow | #2459B8 | #9AC8FF |
| Outflow | #B43A3A | #F0A0A0 |

- Spacing scale: 4, 8, 12, 16, 20, 24, 32. Typical horizontal page inset 16–20 on mobile.
- Radius: 8–12 controls, 12–16 ordinary surfaces, 16–20 wallet cards, 24–30 only for the dock and activity sheet.
- Touch targets at least 48 logical px where feasible, even when visual elements are smaller; iOS minimum 44. Provide focus, semantic labels, disabled, pressed, loading, and error states.
- Text: 12–13 secondary labels, 14–16 body, 20–24 section/page heading, 30–36 key balance. Avoid overly bold type.
- Motion: 150–280 ms, ease-out, state-driven, no looping decoration. Haptics optional and platform-aware.

## 4. Information architecture

Primary mobile dock: **Beranda · Dompet · Laporan · Jelajah · Catat**. Catat is a distinct trailing action, not a centered floating plus. Active destinations have a thin underline.

- Catat opens a transaction entry surface from every main destination without requiring navigation to a dedicated list.
- Dompet is the default destination in the current development build. Beranda remains one tap away.
- Asisten is directly reachable from the toolbar and Jelajah; it must not be hidden behind multiple menus.
- Jelajah contains Transaksi, Langganan, Kalender, Asisten, settings and later supported features. Prefer a concise labeled list over a generic tile grid.
- Wide layouts may use a rail while preserving the same tasks and routes.
- Preserve selected wallet, filters, scroll position and draft input where appropriate. Never double-submit or navigate away silently during a save.
- A workspace switcher belongs near the top-level title only after real workspace isolation is implemented (see section 10). Do not show fictitious selectable workspaces.

## 5. Dompet and cards

Read [CARD_SYSTEM.md](CARD_SYSTEM.md) for the detailed card anatomy, provider-specific artwork, motion, gallery workflow, persistence, and visual acceptance criteria. It refines this section without changing the product's data/privacy rules.

- Present the total recorded balance once with an eye control.
- A swipeable card deck shows adjacent cards and a subtle page indicator; selected card, balance, and activity stay synchronized.
- A genuinely draggable activity sheet reveals the selected wallet's transactions and quick actions. Its handle must work, including a tap alternative; avoid obscuring essential controls on small screens.
- Provide previous/next controls for keyboard and desktop accessibility. Use short, interruptible transitions and optional selection haptics.
- Support original Indonesian-bank-inspired card illustrations: BCA (Paspor/Xpresi), Mandiri (including Livin'-inspired virtual style), BNI, BRI (BritAma), blu, and other available presets. Different artwork per issuer/model; allow live color/finish preview.
- Card imagery is an illustration, not issuer artwork. Do not reproduce security features, real card numbers, CVV, or imply the card can pay.
- Allow bank, cash, e-wallet, e-money, and other recorded wallet types. Investments (gold, stock, crypto) require a defined asset model, quantity/valuation rules, timestamps, and source disclosure before they are added.
- NFC on supported Android devices may identify a registered e-money tag. Never claim actual issuer balance access, automatic top-up, or bank synchronization without an implemented integration.
- When hide-balance is active, mask the total, card amounts and activity amounts; do not reveal hidden amounts through an animation's outgoing state, chart or accessibility label.

## 6. Fast-action transaction entry

Target flow: tap Catat → enter amount → choose category/wallet → save. Use the currently selected wallet when entered from Dompet.

- The primary nominal input is the dominant element, with a responsive numeric keypad and optional calculator (`+`, `−`, `×`, `÷`, backspace, clear). Use a restricted arithmetic evaluator; never execute user-supplied expressions as code. Validate overflow, division by zero, positive integer rupiah amount, and rounding.
- Default to Pengeluaran for a new entry; permit Pemasukan and Transfer. Preserve existing values for edits.
- Recent categories should be ranked from actual recent entries in the active scope; one tap to select, with a full category picker. Never display fake recent activity.
- Select the source wallet, and for transfers the destination wallet; forbid transfer to the same wallet. Do not confuse transfer with income/expense.
- Default date to today or the date selected from Kalender. Preserve date during save. Keep optional notes and other secondary fields behind deliberate disclosure when compatible with existing validation.
- Show the persistent save action and a clear in-progress state. Save only on user confirmation, prevent duplicate records, show actionable failures, and retain draft on failure.
- Fast confirmation from notifications, voice entry, and photo/receipt OCR are future enhancements: request permissions only as needed, show extracted fields, allow edits, and require explicit confirmation before a ledger write. No placeholder buttons that pretend these integrations exist.

## 7. Transactions, calendar and recurring bills

- Group actual transactions chronologically by date. Each row shows title, category, source wallet, signed amount, and date when useful. Keep amounts aligned and distinguish transfers clearly.
- Provide search and filters by period, wallet and kind. Show totals only for the selected dataset; never count both sides of an internal transfer as cash flow.
- Tap a row for details, edit or delete; confirm destructive actions. Paired transfers remain atomic.
- Calendar uses ledger dates and the next recorded recurring occurrence. Mark days with activity; selecting a day shows actual income, spending and due items, plus a prefilled Catat action.
- Langganan includes a service catalog (YouTube Premium, Spotify, Netflix, ChatGPT, iCloud+, Google One, internet, custom). Amounts are entered by the user, not fictional provider prices.
- Display the next due date, frequency, wallet, active/paused state, monthly equivalent and upcoming total. Define weekly/monthly/yearly calculation and month-end handling consistently.
- Confirm payment before recording an expense, then atomically advance the schedule and create an idempotent ledger entry. No real bank debit or cancellation of provider subscriptions.
- Actual installments/debts require an installment schedule, outstanding amount, payment allocation and separate paid/overdue states; do not disguise subscription tracking as full loan management.

## 8. Beranda, budgeting and goals

- One meaningful balance overview with monthly income, expense and net; then quick actions and a chronological transaction list. Avoid repeating the same figure in multiple cards.
- Trend chart is tied to real entries, period controls and selected time range. Clearly define the cutoff and distinguish projected from recorded balances.
- Monthly budget must display spending, limit, remaining amount and a progress indicator based on recorded expenses, excluding transfers. Clamp visual fill to 0–100%; display the actual over-budget amount separately.
- Never display a progress percentage for an unset or zero budget. Use a clear setup state and prevent division by zero.
- Daily allowance and a 50/30/20 allocation are proposed budgeting modes, not hardcoded defaults. Define user-editable targets, eligible income/expense categories, period and rounding before implementation.
- Savings goals must use real linked contributions and withdrawals. Show target, current amount, remaining amount and completion progress. Do not produce a fictional financial health score; introduce one only with transparent calculation and user-understandable inputs.

## 9. MoneyFlow Assistant

- Chat is a first-class destination with a compact shadcn composer, relevant quick questions, readable conversation, loading, retry, copy, and clear-session controls.
- Ground exact calculations in the current recorded ledger, budget, wallet balances, and available recurring bills. Differentiate unavailable data from a real zero.
- Answer known financial calculations locally. Cloud AI is optional, requires explicit consent, and uses the existing authenticated Worker endpoint. Label sources and disclose unavailable online responses.
- Never claim bank access, invent transactions, accept credentials or initiate payments from a chat response. Avoid logging sensitive financial content. Chat may suggest actions but must not silently mutate the ledger.
- Preview is local-only. It cannot contact production Firebase, real OAuth, send password reset emails, or invoke the cloud AI.
- Session chat history is currently in-memory; do not claim persistent multi-device chat until a real scoped storage and deletion policy exists.

## 10. Workspaces, permissions and privacy

Future architecture: Personal, Couple, Business. Do not implement a visual-only workspace switcher.

- Personal: private user ledger; retain current Firebase UID isolation and existing data.
- Couple: explicit invitation/acceptance, individual identities, shared ledger scope, defined owner/member roles, removal and data ownership behavior.
- Business: separate ledger, roles and permissions (owner/admin, recorder, reviewer), explicit approval lifecycle (draft, submitted, approved/rejected), audit trail and server-enforced permissions. Approvals must not become balance-changing entries before approval. No client-only security.
- Define migration, membership, queries, storage paths, security rules and tests before adding workspace selection. Scope wallets, budgets, recurring records, goals, assistant context and exports consistently; no cross-workspace data leakage.
- Quick privacy toggle should hide financial values without changing data. Future PIN/app lock needs platform-secure storage, retry limits, lifecycle relock, recovery and optional biometric support; never store a plaintext PIN in Firestore or logs.
- Preserve Firebase project, package ID, signing compatibility, account UID and existing ledger schema during upgrades unless an explicit reviewed migration is required.

## 11. Authentication and state handling

- Compact original wordmark; no oversized branding or marketing panel. Use accessible labels, email/password, password visibility and dedicated reset state.
- Use real Google authentication only after provider, OAuth and actual Android signing SHA (or iOS configuration) are correct. Do not hide configuration failures behind generic messages.
- Password reset success and error are separate state values; do not report a successful request as failed because of a toast or navigation error. Use privacy-preserving reset responses.
- All screens must handle loading, empty, success, error, disabled, offline, and long-content conditions as relevant. Distinguish a genuine zero from missing data.

## 12. Implementation and acceptance gates

Apply changes in small feature slices, not another unverified full rewrite.

1. **Stability first:** strict `flutter analyze`, `flutter test`, fix the first rendering exception. A passing analyzer does not prove the UI works.
2. **Responsive verification:** 320, 360, 390, 430 logical px, tablet/desktop, landscape, keyboard open, long names/amounts, large text, both themes and reduced motion.
3. **Interaction tests:** tap and swipe wallet selection, drag sheet, hide/reveal, open Catat, save/edit/transfer, change card preset, calendar, confirm recurring payment, assistant prompts, authentication/reset, menu navigation, empty states.
4. **Shadcn layout safety:** never put an unconstrained Row with Expanded inside a button child. Use supported leading/trailing slots, expanding bounded content, explicit constraints and responsive labels. Do not suppress Flutter assertions, analyzer warnings or test failures.
5. **Real data and security:** verify Firestore access rules, no duplicate transactions, no leaked workspace/UID data, no fabricated progress, no network calls in isolated preview. Test real sign-in and reset with a configured account separately from fakes.
6. **Preview gate:** render and inspect actual Flutter pages; screenshots of both themes and at least one real Android device. iOS visual test separately. Distinguish illustrative mockups from real screenshots.
7. **Release gate:** successful web preview, Android APK, applicable platform CI, and device smoke tests. Install an update only with matching package ID, signing key and increasing version code. Do not uninstall the existing app to work around a mismatch.

## 13. Implementation priorities

| Priority | Scope | Current distinction |
| --- | --- | --- |
| P0 | Fix rendering, auth and APK build regressions; protect existing data | Recent fixes exist in development; results must be verified before release. |
| P1 | Shared quick-entry UI, numeric keypad/calculator, recent categories, dense rows, tabular amounts | Shared quick-entry page, restricted calculator, and recent categories implemented in development; verify CI and device behavior. |
| P2 | Refine wallet deck, activity sheet, calendar, recurring bills, chatbot and budget visualizations | Development implementations exist; budget uses a shared real-data progress view. Visual and behavioral validation still required. |
| P3 | Savings goals, allocation budgets, daily allowance, privacy across destinations | Additional data models and controls required. |
| P4 | Scoped workspaces and business approvals, app lock, receipt/voice input, notification actions | Future work; security and permission design precede UI. |

Do not mark a target as delivered just because it appears in DESIGN.md. Keep the spec synchronized with verified implementation and document limitations.

## 14. References

- Project owner's SAVVR UX brief and supplied wallet, navigation, calendar and recurring-payment screenshots (functional references only).
- [SAVVR](https://savvr.app/) — quick recording, recurring-expense and personal finance patterns; not an open-source design system.
- [Flutter shadcn_ui](https://pub.dev/packages/shadcn_ui) — component implementation.
- [Flutter adaptive and responsive design](https://docs.flutter.dev/ui/adaptive-responsive) — platform layouts.
- [Radix UI](https://www.radix-ui.com/primitives), [React Aria](https://react-spectrum.adobe.com/react-aria/) — accessibility and composition principles, not Flutter dependencies.
- [Wallet](https://budgetbakers.com/), [Money Manager](https://realbyteapps.com/) — readable financial lists and account organization, not visual clones.

## Wallet composition revision
The owner rejected the pale, isolated single-card screen in the actual Chrome screenshot. The wallet view now targets one continuous navy upper canvas, a visibly peeking card deck sized from its available width, original bank-specific card faces with the selected recorded balance outside the card, and a contrasting activity panel. The activity panel shows the selected wallet's real current-month inflow and outflow, not invented data. The dock uses a larger primary action and contrast sufficient in both themes. Avoid blank padding just to create visual hierarchy. The next visual acceptance gate is the actual Chrome screenshot artifact at 320/390/430 logical px, in both themes. Automated screenshots are evidence to inspect, not automatic aesthetic approval.

## Provider gallery and cloud mode refinement
Wallet creation opens a full-screen, searchable visual catalog. Select a wallet type and a provider-specific card illustration; show the selected card live at the top. Bank, e-wallet, e-money, cash and custom types all support saved cardPreset/cardStyle. Keep legacy wallet names and types unchanged when restyling, since ledger documents reference the name. The old generic grey cash design is replaced by an illustrated cash wallet. Existing wallets without a preset infer a matching provider where available, otherwise use their type-specific fallback; no migration or reset required. Card designs are original illustrations identified by provider/product names, not official issuer artwork or payment instruments. In Asisten, remove the modal opt-in. Present the short sharing disclosure inline before an explicit Cloud AI activation button, with local mode as default and health/error states retained. Preview stays offline; authenticated production is required for cloud inference.

## Identity and restrained glass revision

The project owner requested a deeper navy/blue palette, soft blur, the short demo account name Kahfi, and a visible creator credit. Use **Created by Kahfi Fauzan** in the sign-in screen, Beranda footer, Jelajah and the About screen. The About screen also states that MoneyFlow is a ledger, not a bank or payment service. Account greetings and the physical card's display label use the current authenticated profile name, never the creator name by default. Preview alone uses Kahfi. No account name is added to AI request payloads or persisted as card credentials. Keep the wallet identity and ledger unchanged.

Visual exception: use the reusable NavyAtmosphere and FrostedSurface only in the wallet backdrop, dock, balance overview and selected assistant surfaces. Use a clipped BackdropFilter at sigma 16 with readable tinted surfaces and a high-contrast solid fallback. Do not blur the entire page, transaction rows, or financial values. No animated glow or continuous blur animation. The wallet backdrop may use one restrained navy gradient and soft blue lighting; other content remains flat. Provider-specific colors and material finishes remain intact. Prefer shared widgets and actual Chrome renders. Check Home, Dompet, Asisten, About, login and card editor on narrow screens and both themes before release.

## Original MoneyFlow identity revision

The supplied three-screen concept is a visual-quality reference, not an implementation blueprint. Do not reproduce SAVVR screen composition, visual assets, logo, mascot, wording or trade dress. The product uses an original two-fold ledger mark with a cutout and the moneyflow. wordmark. The same vector geometry is used in-app, in the web favicon and Android adaptive launcher foreground. Other raster platform icons are not yet regenerated. Creator credit remains Created by Kahfi Fauzan.

Use a trailing labeled Catat action and four underline-selected navigation destinations. Keep the actual wallet carousel and activity panel, but replace dots with a compact indexed searchable account picker. It lists only saved wallets and omits amounts to respect privacy. OVO and Superbank are present in demo data; production users explicitly create or choose their own wallets. Superbank defaults to deep sea green with warm gold arcs; OVO uses deep violet. Colors and motifs are original illustrations, not official assets; saved custom finishes remain valid.

The assistant uses the same ledger mark rather than a 3D robot, and provides a local interactive savings scenario based on the largest recorded expense category, 5–50% reduction, and an explicit action to discuss the calculation in chat. This is not an AI prediction or a budget write. Cloud AI remains opt-in and authenticated; no fake active status, fabricated numbers, or payment/lock/limit controls that cannot operate. Keep clipped blur on the previously approved limited surfaces and reserve colored accents for meaning. Review actual renders for distinction and usability, not just the mockup. This is a design differentiation effort, not a legal clearance or proof of non-infringement.

### Assistant mode discoverability
Expose Lokal and Cloudflare AI as persistent labeled choices in every assistant screen. Preview explicitly explains why cloud needs login and performs no network call. In the authenticated app, the cloud choice performs a health check after the inline disclosure, and the user can return to local mode. Show actual errors instead of silently hiding the option or claiming successful inference. Exact wallet/subscription facts and savings scenarios may still be local; include a general financial-literacy prompt to test cloud routing.

### Wallet refinement
Use one compact frosted rail below the card deck for the selected balance and previous/next/search controls. The account picker displays miniature card artwork instead of generic swatches. Place color choices above the gallery in a single horizontal row and use a focused navy preview display. Keep actual ledger amounts and a clear activity hierarchy; Maybank's yellow is an issuer-specific card accent, not a new global theme. No fake payment controls or changes to saved ledger data.

### Responsive workspace and assistant revision
Desktop must not show a narrow mobile column in a wide blank canvas. Use a consistent labeled desktop navigation, compact brand, and content-based breakpoints. Dompet has a featured card and wallet list on one side, activity on the other; mobile keeps swipe/drag. At 880 px available assistant width, place a financial-context panel alongside a framed conversation. Mobile puts tappable prompts directly under a short greeting, and collapses optional initial insights. Composer stays anchored; mode selection stays visible and source labels are truthful. Use limited navy atmosphere and frosted panels, not full-screen blur or ornamental glow. Profile name case is preserved in all owned card faces. Add actual 1440x900 Chrome screenshot cases in both themes. Review physical-device performance and visual results before release.

### Extension, not replacement: financing and calmer surfaces
Retain the existing logo, Indonesian card artwork, exact account-name casing, Shadcn controls, navigation order and creator credit. The supplied visual concepts are references only; do not copy their layouts, generate replacement images, or add neon/robot decoration. Reduce the navy atmosphere lighting and blur intensity to sigma 12, with more opaque readable surfaces. Wide Beranda uses the same sections in two columns, tablet uses a compact desktop rail where space permits; mobile keeps the existing navigation. Add Tagihan & cicilan through Beranda, Jelajah and the desktop menu. See [docs/FINANCING.md](docs/FINANCING.md) for calculation assumptions, persistence, limits and required Firestore checks. All financing calculations and sample rates are explicit estimates; the tracker never sends payment or automatically mutates the cash ledger. Exact installment summary stays local in Asisten. Keep existing Cloudflare mode. Actual renders and CI are release gates.
