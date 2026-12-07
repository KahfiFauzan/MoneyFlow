import { verifyFirebase } from './auth.js';
import { refusal, systemPrompt } from './knowledge.js';
import { publicTopic, publicTopics } from './public_topics.js';
import { conversation, privacyReply } from './conversation.js';
import { configuredProviders, generatePublicAnswer, ProvidersUnavailable } from './providers.js';

function isLocalDevelopmentOrigin(origin) {
  try {
    const url = new URL(origin);
    return url.origin === origin &&
      ['http:', 'https:'].includes(url.protocol) &&
      ['localhost', '127.0.0.1', '[::1]'].includes(url.hostname) &&
      url.username === '' && url.password === '';
  } catch { return false; }
}
function cors(request, env) {
  const origin = request.headers.get('Origin');
  const allowed = (env.ALLOWED_ORIGINS ?? '').split(',').map(v=>v.trim()).filter(Boolean);
  const local = env.ALLOW_LOCAL_ORIGINS === 'true' && origin && isLocalDevelopmentOrigin(origin);
  if (origin && !allowed.includes(origin) && !local) return null;
  return {
    'Cache-Control':'no-store', 'Vary':'Origin',
    ...(origin ? {'Access-Control-Allow-Origin':origin,'Access-Control-Allow-Headers':'Authorization, Content-Type',
      'Access-Control-Allow-Methods':'GET, POST, OPTIONS'} : {}),
  };
}
async function readBody(request) {
  const reader = request.body?.getReader();
  if (!reader) throw Error('BAD_REQUEST');
  const chunks = []; let size = 0;
  while (true) {
    const {value,done} = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > 48000) { await reader.cancel(); throw Error('BODY_TOO_LARGE'); }
    chunks.push(value);
  }
  const bytes = new Uint8Array(size); let offset=0;
  for (const chunk of chunks) { bytes.set(chunk,offset); offset+=chunk.byteLength; }
  return JSON.parse(new TextDecoder().decode(bytes));
}

export function makeHandler(auth = verifyFirebase, fetcher = fetch) {
  return async (request, env) => {
    const headers = cors(request, env);
    if (headers === null) return Response.json({error:'ORIGIN_NOT_ALLOWED'},{status:403});
    const respond = (data,status=200) => Response.json(data,{status,headers});
    const path = new URL(request.url).pathname;
    if (path === '/health' && request.method === 'GET') {
      const providers = configuredProviders(env);
      const ready = Boolean(providers.length && env.ASSISTANT_LIMIT?.limit && env.FIREBASE_PROJECT_ID);
      return respond({service:'moneyflow-assistant',status:ready?'ok':'not_ready',apiVersion:2,providers,providerStatus:'configuration_only',diagnosticsVersion:1,conversationVersion:1,privacyMode:'general-chat-no-account-records'},ready?200:503);
    }
    if (path !== '/assistant') return respond({error:'NOT_FOUND'},404);
    if (request.method === 'OPTIONS') return new Response(null,{status:204,headers});
    if (request.method !== 'POST') return respond({error:'METHOD_NOT_ALLOWED'},405);
    let uid;
    try { uid = await auth(request,env.FIREBASE_PROJECT_ID); }
    catch { return respond({error:'UNAUTHORIZED'},401); }
    let topic, language, turns, conversational=false;
    try {
      const body = await readBody(request);
      if (!body || typeof body !== 'object' || Array.isArray(body)) throw Error('INVALID_INPUT');
      conversational = body.mode === 'conversation';
      if (conversational) turns = conversation(body);
      else topic = publicTopic(body);
      language = body.language === 'en' ? 'English' : 'Bahasa Indonesia';
    } catch { return respond({error:'INVALID_INPUT'},400); }
    try {
      const limit = await env.ASSISTANT_LIMIT.limit({key:uid});
      if (!limit.success) return respond({error:'RATE_LIMITED'},429);
      if (conversational && !turns) return respond({answer:privacyReply,source:'privacy',model:''});
      if (!conversational && !topic) return respond({answer:refusal,source:'scope',model:''});
      const prompt = conversational ? turns : publicTopics[topic];
      const {output,model,provider} = await generatePublicAnswer(env,fetcher,
        systemPrompt+'\nUse the language of the latest user message (fallback: '+language+'). Return JSON with scope and answer. Consider the previous public turns and resolve follow-up questions in context.',
        prompt);
      if (output.scope !== 'allowed') return respond({answer:refusal,source:'scope',model,provider});
      return respond({answer:output.answer,source:'generative',model,provider});
    } catch (error) {
      if (error instanceof ProvidersUnavailable) {
        // This response is accessible only after Firebase authentication and
        // rate limiting. It contains no user or provider credentials.
        console.warn('AI provider status', JSON.stringify(error.attempts));
        return respond({error:'AI_UNAVAILABLE',attempts:error.attempts},503);
      }
      return respond({error:'GATEWAY_UNAVAILABLE'},503);
    }
  };
}
export default {fetch:makeHandler()};
