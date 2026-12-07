# Performance audit and isolated load testing

## Current architecture
FirebaseFirestore.instance, default database, per-user subcollections. FinanceRepository.watchEntries subscribes to the whole transaction collection. Each snapshot decodes every document and FinanceSummary recalculates on the client. This is an unbounded memory, payload and read-cost risk as personal history grows. Wallet creation also reads the entire wallet collection and its uniqueness check is not atomic. Transfers use a batch; financing and subscription confirmations use transactions, including duplicate-payment guards. AI requests have a 45s HTTP timeout; provider throughput is separate from Firestore. No production Firestore rules are checked into this repository; live access rules, indexes, region, usage and billing remain unverified.

## Safe tests
The k6 script is limited to loopback ports 8080/9099 and demo-moneyflow-load. It creates synthetic emulator auth users, writes transaction-shaped documents, verifies readback, lists each user's full transaction history through REST, checks cross-user denial under the TEST-ONLY fixture rules, and uses thresholds for unexpected responses and p95. It does NOT test deployed security rules, native SDK listeners, Google login, UI frame rate, offline behavior, atomic transfer/financing contention, provider AI, or production capacity. Expected 403 responses are not application failures.

Windows PowerShell prerequisites: Node.js, Java 21, Firebase CLI and k6 installed. Run from repository root:
```powershell
npx firebase-tools emulators:start --only auth,firestore --project demo-moneyflow-load --config tests/load/firebase.emulator.json
```
In a second terminal:
```powershell
k6 run tests/load/firestore.k6.js
k6 run -e PROFILE=load tests/load/firestore.k6.js
k6 run -e PROFILE=stress tests/load/firestore.k6.js
```
Smoke 1 VU, load ramps to 50, stress ramps to 100. These are proposed test workloads, not supported capacity. Emulator results depend on the host CPU/RAM and are not production benchmarks. Do not deploy the fixture rules or run against real financial records. Test production-equivalent staging with verified rules, realistic distributions and budgets only after baseline profiling. Reinitialize the emulator for comparable runs.

## Recommended changes
1. Measure document reads and app frame timing with realistic large user histories.
2. Paginate history by date and document cursor; preserve accurate lifetime balances via verified server-maintained per-wallet aggregates and migration/reconciliation. Never just limit the existing listener and silently change balances.
3. Load rarely used feature data on demand; avoid unnecessary repeated subscriptions and recomputation.
4. Review rules and indexes in version control, prevent cross-user reads/writes, and validate idempotent requests and transaction conflicts.
5. Run a staging load test, spike, soak and controlled failure recovery test. Profile actual Flutter on Android/iOS with DevTools and test offline reconnect/permission errors. Never assert zero crashes from k6 alone.
