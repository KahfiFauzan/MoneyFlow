# MoneyFlow Assistant — Gemini and OpenRouter

The authenticated HTTPS Worker uses Gemini 3.5 Flash-Lite with OpenRouter Free fallback. Current clients send general conversational text and at most four consecutive previous online message/answer pairs only after the user selects AI Online and sees the privacy notice. There is no financial-topic keyword allowlist in conversational mode: the model decides semantic scope and handles contextual followups. Account summaries, Firestore records and local replies are never serialized. Obvious sensitive or real/ambiguous personal financial inputs stay on the device; checks are conservative, not foolproof. Never send confidential or personal information to free external providers. Older clients retain the fixed public-topic protocol.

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
Expected apiVersion 2, status ok, providers gemini and openrouter, and privacyMode general-chat-no-account-records and conversationVersion 1. Health verifies configuration, not actual inference or provider quota.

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

## Gateway and provider troubleshooting (diagnostics v1)

A health check does not call Gemini or OpenRouter. HTTP 200 means the Worker has the required bindings and at least one configured key, not that inference works. The new health response contains `diagnosticsVersion:1` and `providerStatus:configuration_only`. From the repository root:

```powershell
cd server/assistant
npm test
npx wrangler secret list
npm run deploy
curl.exe -i --connect-timeout 5 --max-time 12 "https://moneyflow-assistant.fauzankahfi28.workers.dev/health"
```

Confirm the deployment URL matches the client. If it differs, use the actual hostname in the health check and rebuild with the appropriate MONEYFLOW_AI_ENDPOINT. Then sign into MoneyFlow, choose AI Online, and ask a supported public topic such as "Bagaimana membangun dana darurat?". If inference fails, the authenticated response exposes only safe provider status codes: HTTP_401/403 for authentication/access, HTTP_429 for rate limits or quota, HTTP_404 for unavailable model or routing, HTTP_400 for rejected request, TIMEOUT, or INVALID_MODEL_RESPONSE. No keys, raw provider errors, account data or raw messages are returned. For the deployed Worker, run `npx wrangler tail --format pretty` while testing and inspect only the AI provider status event. Do not share unfiltered logs or credentials.

Gemini 3.5 Flash-Lite uses minimal thinking and the default sampling settings. OpenRouter fallback retains the same free-only and strict privacy/routing constraints; if no matching endpoint is available, inference fails safely and the client falls back to local guidance. No authenticated production inference can be established by mocks or the public health endpoint alone.

## Short chat and real connection tests (r28)
Select AI Online and send "tes", "coba", "halo", or "Bagaimana membangun dana darurat?". Short greetings, connection tests, help and selected exact educational topics now map to fixed public prompts. A model label on a generated answer verifies that a model was actually called; selecting the mode alone does not. The gateway must be redeployed to add these topic IDs. Arbitrary private messages and history still do not go to free providers. Unsupported inputs receive an honest scope explanation rather than unrelated financial analysis.

## Conversational mode (r29)
The API version remains 2 for old clients; new clients require conversationVersion 1 in health. Redeploy the Worker before running the new app. New requests use mode: conversation, conversationVersion: 1, question, and up to four public online question/answer pairs. No raw local account data is attached. The client and gateway both perform privacy checks, but users must avoid entering sensitive or identifying details. General fictitious examples are supported. The semantic system prompt contains instructions for followups, explanation, self-correction, uncertainty, and finance-only scope. Gemini and OpenRouter receive real alternating user/model messages. No external fact-checking or model fine-tuning is performed. The local ledger remains deterministic; a short verification followup after a local account lookup rechecks local data. Failed network requests are labelled as connection errors, never fabricated AI answers. The previous fixed-topic path is only for legacy clients. 

## Provider outage resilience
Gemini 3.5 Flash-Lite remains primary; GEMINI_FALLBACK_MODEL is configured as gemini-3.8-flash in wrangler.jsonc. On a fast 502/503/504 the primary gets one 700ms backoff retry; then an alternate model and OpenRouter may be tried, with at most four attempts and a shared 44-second inference budget. A quota/auth failure does not trigger a repeated retry on the same model. OpenRouter stays free-only with ZDR and data_collection deny, but prompts for JSON instead of requiring native schema support, and the gateway validates the returned JSON before using it. No privacy constraint is disabled. If no eligible endpoint exists it can still fail. Gemini's free tier and availability depend on the actual project's settings; verify quota and do not enable billing if free-only usage is required. An outage does not switch the app to local mode or discard the last successful conversation. The Worker must be redeployed to apply these changes.

## Knowledge and response quality (r29.2)

The same versioned product facts, concise behavior instructions, and seven few-shot examples are used for Gemini and OpenRouter. Public creator information is grounded in [the developer's portfolio](https://kahfifauzan.github.io/) and repository; feature facts are reviewed against docs/FINANCING.md, docs/MONEYFLOW-FINANCING-UPGRADE.md, docs/SUBSCRIPTIONS.md, docs/MONEYFLOW-NFC.md, docs/MONEYFLOW-SPENDING-REVIEWS.md and current Dart domain models. Update src/knowledge.js when features change. No private account records or secrets belong in this knowledge file.

npm test runs deterministic privacy, routing, prompt and mock-response tests, including eight public evaluation case inputs. For actual model quality, an optional manual smoke evaluation uses synthetic conversations only. Set the relevant key securely in the local process environment (not in Git or chat), then run one case:

```powershell
npm run eval:live -- gemini --run creator-followup
npm run eval:live -- openrouter --run context
```

Omit the case ID only when intentionally running all eight cases. The evaluation makes live provider calls and consumes quota; charges may depend on provider account configuration. It checks simple expected answer markers and scope and prints the actual response for manual review. These are not fine-tuning, a model accuracy guarantee, or external fact-checking. No live evaluations run automatically in CI. Deploy the Worker to apply the prompt updates; no app rebuild is required for this server-only change.

## Expanded learning examples (r29.3)

The new finance_guidance.js provides ten general educational principles and twelve additional conversational demonstrations. Both providers use these in the same system prompt. These are public or fictional examples, not user data, model fine-tuning, current market quotes or investment guarantees. The prompt emphasizes assumptions, financial arithmetic, correcting mistakes, uncertainty, informal/English language switching, direct answers and app limitations rather than rote replies.

There are now 24 synthetic evaluation cases, including deliberately different wording/numbers for flat interest, correcting previous arithmetic, zero-denominator growth, realistic budgeting, debt strategies, subjective vs public ratings, scope changes and NFC failures. The optional live runner now validates each case through the same server conversation/privacy path and reports which simple rubric checks fail. It never stores keys or user data. List cases offline using `npm run eval:live -- --list`; run one case with `npm run eval:live -- gemini --run math-correction` only with the corresponding local key and intentional quota use. All-case evaluation consumes provider requests; quality still requires human review. CI runs deterministic regression checks, not live inference.
