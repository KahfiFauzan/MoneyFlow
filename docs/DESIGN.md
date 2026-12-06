# MoneyFlow design specification

## Visual system
- Use the Flutter port of shadcn/ui for inputs, buttons, cards and theme tokens. Material widgets provide platform navigation, accessibility and date selection.
- Light: cool white background, slate text, blue primary. Dark: navy surface, soft slate borders, light blue primary.
- 8px component radius; no gradients, glassmorphism, decorative badges or glow.
- Use one dominant balance figure; grouped rows and separators instead of tiled KPIs.
- Indonesian interface labels; use direct, functional wording.
- Mobile uses bottom navigation. Wide screens use a navigation rail.
- No fabricated charts, sample balances or AI claims. Loading, empty and failure states must be distinguishable.

## Main workflows
1. Sign in or register, then create a wallet before adding a transaction.
2. Add/edit/search/filter entries. Transfers are paired and committed atomically, and do not affect income/expense totals.
3. Set a calendar-month budget and compare recorded expense to its limit.
4. Add an e-money card, optionally link a tag using NFC on Android, and manually record observed balance.
5. Use the local assistant or explicitly enable a configured online endpoint.

## Acceptance criteria
- Every primary action is wired to an actual handler; no decorative action buttons.
- No card balance is included in the ledger total automatically.
- The app labels local analysis and external model output differently.
- Validate on narrow screens (320/360/390px), tablet and desktop, in both themes.
- Verify large rupiah values, long text, keyboard visibility and error handling before release.
