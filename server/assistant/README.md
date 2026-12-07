# MoneyFlow Assistant

Server-side generative inference with Cloudflare Workers AI and Firebase authentication. The existing model is prompted with an application knowledge base and examples; this is not fine-tuning. The server classifies the scope before generation, validates structured responses, recomputes financial aggregates, redacts obvious credentials, rate limits authenticated users and avoids logging request contents. Guardrails and model accuracy are not guaranteed; users should check important figures.

## Deploy
From repository root in PowerShell:
```powershell
cd server/assistant
npm install
npm test
npx wrangler login
npm run deploy
```
The default MoneyFlow endpoint is https://moneyflow-assistant.fauzankahfi28.workers.dev/assistant. For your own deployment, copy its HTTPS URL and append /assistant. The Worker uses the Firebase project ID already configured in MoneyFlow (moneyfliow). Update the project ID if using a different Firebase project. No AI API key is embedded in Flutter.

From repository root:
```powershell
flutter pub get
flutter run --dart-define=MONEYFLOW_AI_ENDPOINT=https://YOUR-WORKER.YOUR-SUBDOMAIN.workers.dev/assistant
```
For the existing deployed endpoint on Android/iOS, simply run flutter run. For Flutter web, configure exact allowed origin(s) in ALLOWED_ORIGINS (comma-separated) and redeploy. For mobile no browser Origin header is normally present. Enable the online mode in the Asisten page after reading its data-sharing notice.

Workers AI has account-level free usage limits, and the per-user rate limiter is approximate by Cloudflare location. Keep the Workers Free plan if you do not want paid overage. Each online question can invoke the model twice. No direct bank access, automated payments, investments, or real-time card balance access.

## Tests
npm test runs validation and mocked handler tests. It does not establish that live inference, Firebase credentials, rate limiter or deployed endpoint work. After deployment, use an actual Firebase account to test allowed/outside/unsafe prompts and a provider failure. Only the deployed Worker URL can activate live inference.

## Browser and connection diagnostics
The demo entry point intentionally never initializes Firebase, so it cannot authenticate to Cloudflare AI. Use the real entry point for AI testing:
```powershell
flutter run -d chrome --web-port=8083
```
The exact localhost and 127.0.0.1 origins for port 8083 are permitted in wrangler.jsonc; deploy this change to the existing Worker before testing. If using a different origin, add only that origin; preserve Firebase token verification. Sign in with a real MoneyFlow account and enable Cloudflare AI. Try a general financial-literacy question rather than a deterministic local balance query.
```powershell
Invoke-RestMethod 'https://moneyflow-assistant.fauzankahfi28.workers.dev/health'
```
A health response of ok indicates reachable service and configured bindings, not successful inference. If health fails, check the actual deployed URL in the Cloudflare dashboard. The client now reports HTTP status where available, network/CORS failures, and refreshes a rejected Firebase token once. Never paste tokens or API keys into chat.

## Routing and actual inference status
Selecting Cloudflare AI confirms the health endpoint only. The app shows "AI online aktif" after receiving a valid generative answer; provider failures are explicitly labelled as local fallback. Direct record lookups and explicit savings simulations remain on-device. Advice and explanation questions (e.g. "Bagaimana cara mengelola PayLater?") use the selected online model, without sending raw wallet or card records. A failed connection can be retried without clearing the transcript. The active financing-review branch also runs backend tests. Updating repository source does not automatically redeploy the Worker; run the deployment commands above with authorized Cloudflare access.
