# MoneyFlow Assistant — Gemini and OpenRouter

The existing Cloudflare Worker remains the authenticated HTTPS gateway. Workers AI is no longer used for inference. Gemini 3.5 Flash-Lite is primary, OpenRouter Free is a fallback on technical failure, and Flutter retains on-device financial calculations and record lookups. Only fixed public educational topics reach external providers; no chat text, account aggregates, transaction amounts, identifiers or previous messages are sent by the new app. Legacy r25 clients may still send aggregates to the gateway; the gateway discards them and maps eligible generic questions to fixed public topics. This means arbitrary personal advice and conversational history are intentionally not sent to free models. The actual model name is displayed on an AI answer. Local fallback is explicitly labelled.

Google's unpaid services are not appropriate for personal/sensitive information; see https://ai.google.dev/gemini-api/terms. Keep the Gemini project on the unpaid tier if avoiding charges. OpenRouter is restricted to the free router or a :free model, with data_collection deny and ZDR enabled; if no eligible free endpoint is available, it fails closed and the app falls back locally. Quotas vary and are shared by the configured API account/project, not unlimited. Restrict the keys' permissions and review usage.

## Setup the two secrets in PowerShell

From the MoneyFlow repository root:
```powershell
git switch main
git pull --ff-only origin main
cd server/assistant
npm install
npm test
npx wrangler login
npx wrangler secret put GEMINI_API_KEY
npx wrangler secret put OPENROUTER_API_KEY
npm run deploy
```
Paste each key only into Wrangler's interactive secret prompt, not the command itself, source control or chat. These secrets are encrypted and not compiled into Flutter. Existing Firebase project ID is moneyfliow. The default endpoint remains https://moneyflow-assistant.fauzankahfi28.workers.dev/assistant. The Cloudflare account must own that Worker. Confirm the actual Worker URL returned by Wrangler. Do not add payment billing just to enable the free keys. Gemini 3.5 Flash-Lite can be configured by GEMINI_MODEL and OpenRouter Free by OPENROUTER_MODEL in wrangler.jsonc.

```powershell
Invoke-RestMethod 'https://moneyflow-assistant.fauzankahfi28.workers.dev/health'
```
Expected apiVersion 2, status ok, providers gemini and openrouter, and privacyMode public-topics-only. Health verifies configuration, not actual inference or provider quota.

From server/assistant return to the root:
```powershell
cd ../..
flutter pub get
flutter run
```
Or use the authenticated web entry point on the allowed browser port:
```powershell
flutter run -d chrome --web-port=8083
```
Sign into MoneyFlow, select AI Online and try "Bagaimana membangun dana darurat?" or "Bagaimana cara mengelola PayLater?". Verify that the response shows the actual provider/model and that "Berapa saldo saya?" stays local. The isolated Chrome preview never contacts the gateway. For another deployment override MONEYFLOW_AI_ENDPOINT with a valid HTTPS /assistant URL and configure exact ALLOWED_ORIGINS.

## Tests and limitations

npm test runs mocked provider responses, authentication, quota fallback, fail-closed routing and public-topic privacy tests. It does not prove live keys, deployment, Firebase authentication, provider quota or regional eligibility. No credentials are stored in Git. Updating source code does not redeploy the Worker; run the deployment commands with authorized access. If both online providers fail, the app provides labelled on-device fallback. Do not treat general model guidance as financial advice or assume bank access. The fixed public-topic mapping deliberately sacrifices some question specificity to avoid forwarding private free text.

## Troubleshoot browser connectivity

The gateway supports Flutter's dynamically allocated localhost ports when ALLOW_LOCAL_ORIGINS is "true". It accepts only exact localhost, 127.0.0.1 and [::1] origins, not arbitrary websites or lookalike hostnames. Firebase ID tokens and rate limiting are still required for inference. Set ALLOW_LOCAL_ORIGINS to "false" for strict production deployment and keep only exact approved origins in ALLOWED_ORIGINS. Redeploy after changing this setting.

First compare the actual deployed Worker URL with the Flutter endpoint. From server/assistant, run:

```powershell
npx wrangler whoami
npx wrangler secret list
npm run deploy
```

Then test the actual deployed base URL in PowerShell. Substitute the hostname printed by Wrangler if it differs from the default.

```powershell
$worker = 'https://moneyflow-assistant.fauzankahfi28.workers.dev'
curl.exe -i "$worker/health"
curl.exe -i -X OPTIONS "$worker/assistant" -H "Origin: http://localhost:8083" -H "Access-Control-Request-Method: POST" -H "Access-Control-Request-Headers: authorization, content-type"
```

Health should return HTTP 200 with apiVersion 2 and status ok. OPTIONS should return HTTP 204 and Access-Control-Allow-Origin matching the browser origin. If the health URL is unavailable, check the deployed hostname and workers.dev route rather than changing provider keys. If the hostname differs from the default, use `flutter run -d chrome --web-port=8083 --dart-define=MONEYFLOW_AI_ENDPOINT=https://ACTUAL-HOST/assistant`. A deployed Worker on another domain needs a corresponding build-time endpoint override. Never share secrets or tokens.
