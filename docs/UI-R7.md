# MoneyFlow UI r7 — mobile-first
References: Savrr (Daniel Adeeri's documented dashboard hierarchy, https://danieladeeri.com/projects/savrr), Copilot Money (https://help.copilot.money/en/articles/6045480-dashboard-tab-overview), Apple Wallet (https://support.apple.com/guide/iphone/iphbea35dbc4/ios). This is an adaptation of their UX principles, not an exact copy of their artwork or branding.

Phone home: a short balance summary, selected actual wallet card, four primary actions, compact budget, upcoming obligations, history/explore links. Cash flow opens reports. Full chart, category list, transactions and subscription/installment management remain on their existing routes. Simulation remains in Explore. The desktop overview keeps its larger analysis layout. On small-height phones some scrolling remains for accessibility.

Card lighting: clipped diagonal specular highlight on actual BankCardPreview. Seven-second cycle, with a pause; respects existing motion preference, reduce motion, route visibility and app lifecycle. No fake bank data, real data from the existing ledger, no payment behavior change.

Preview uses exactly the same Flutter widgets as the authenticated dashboard, but isolated demo data. A hosted URL requires a deployed Flutter web build. CI artifacts are not a live web host.
