# MoneyFlow — visual direction r16

The approved r15 dark appearance is the baseline, not another redesign from scratch. The product is a daily financial ledger, not a promotional site.

**Signature interaction:** the real saved bank card follows the user's swipe and settles in place; its reflection moves with a quiet glass language. This is tied to MoneyFlow's actual wallet model.

**Art direction:** keep midnight navy in dark mode and pearl white with blue refracted edges in light mode. Let bank artwork carry its own color. Use Figtree on non-Apple platforms, native system typography on Apple, and Cupertino icons. The primary balance gets typographic hierarchy instead of more decoration. Use tabular figures, legible labels, and explicit navigation.

**Different layouts, same system**
- Home: one balance hero, wallet carousel, compact shortcuts. Not a feed.
- Wallet: large branded card, swipe navigation, actions and selected-account activity.
- Transactions: ledger rows and filters, not a grid of glass boxes.
- AI: open conversation, one suggested action and quiet question rows; glass on the answer and composer. Visible source and data-sharing mode.
- Bills, installments, subscriptions, calendar, reports: existing dedicated functional routes.

**Motion:** settle, not spectacle. Finite press, slide, and selection feedback uses the existing Flutter motion components. Background curves sample ~20 paint updates/s; card sweep ~30. Static reflections and bevels provide depth without per-tile live filters. A single low-radius dock blur is opt-in on native; browser uses tinted approximation. No WebGL, parallax, or loading choreography. No numeric performance guarantees without device measurements.

**References, used as principles rather than copied designs**
- https://github.com/juliobsz/skills/tree/main/awwwards — read SKILL.md, references/art-direction.md, references/motion.md. One meaningful signature, restrained motion and page-specific compositions.
- https://rickcreates.com/r/2026-09-24-moto-finance — award-site review, physical-card focus as inspiration, not its heavy 3D implementation.
- https://pwa-book.awwwards.com/chapter-5 — easy-to-reach mobile navigation.

Awwwards direct gallery was unavailable to the review environment; source repository and indexed reviews were available. No external skill installed or website assets copied. Visual QA remains actual Flutter screenshots, not generated mockups.