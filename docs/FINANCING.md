# Tagihan & cicilan — MoneyFlow

Manual record, not a PayLater integration, payment initiation, or provider price quote. Use the exact contractual terms supplied by the user. Provider names are only labels.

## Calculation

Principal = price - down payment + financed fee. Monthly rate = entered monthly percent / 100, or nominal annual percent / 1200. Flat = original principal × monthly rate every month; annuity = interest on remaining principal with approximately level installments. Rounding is to whole rupiah and remaining principal is reconciled in the last installment. The calculator supports 1–120 months, 0–20% monthly equivalent, optional gold grams, and already-paid installment count. A single bill is 1 month; for an existing final payable amount use 0% rather than adding estimated interest again. Fees not financed, penalties, daily interest, effective annual conversion, early settlement, irregular/partial payments and provider-specific schedules are not supported in this phase. Verify against the real contract.

## Persistence and accounting

Production stores plans at users/{uid}/financing/{id}. Payment confirmation increments the paid count transactionally; no provider is charged and no cash ledger transaction is generated. Record the actual cash outflow separately if needed, once only. Existing accounts, wallets and transactions are unchanged. A plan with zero paid installments can be edited; after payments it is read-only except recording the next payment or explicitly deleting the note. Preview is session-only with illustrative rates, not provider offers. The assistant answers exact installment-summary prompts locally; the financing collection is not attached to the Cloudflare payload.

## Firebase release requirement

The repository has no versioned production Firestore rules. Verify the existing deployed rules before enabling this collection. Only authenticated users may read/write their own financing documents; deny cross-account access. Integrate an owner-only match for the new subcollection in the existing rules, do not replace unrelated rules or broaden access:

```
match /users/{uid}/financing/{planId} {
  allow read, create, update, delete: if request.auth != null && request.auth.uid == uid;
}
```

This is a minimal ownership rule, not a complete production validation policy. Review existing recursive matches (allow rules are ORed), validate document schema and limits server-side in production rules, and test cross-user denial with the emulator before deploying. No rules were deployed or verified here. A permission error is displayed in the Tagihan screen instead of silently claiming storage works.

## UI and testing

Preview: `http://localhost:8082/?page=bills` for mobile; `?layout=tablet&page=bills&theme=dark` for tablet, `?layout=desktop&page=bills` for desktop. Open from Beranda or Jelajah on mobile, or sidebar on wide screens. Existing logo, card renderer, navigation and creator credit are retained. Check actual renders and physical Android/iOS before release.
