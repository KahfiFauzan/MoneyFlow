import {parseModelResult} from './validation.js';

export const GEMINI_MODEL = 'gemini-3.5-flash-lite';
export const OPENROUTER_MODEL = 'openrouter/free';
const schema = {
  type:'object', properties:{
    scope:{type:'string',enum:['allowed','outside','unsafe']},
    answer:{type:'string'},
  },required:['scope','answer'],additionalProperties:false,
};
const available = value => typeof value === 'string' && value.trim().length > 0;
export function configuredProviders(env) {
  return [
    ...(available(env.GEMINI_API_KEY) ? ['gemini'] : []),
    ...(available(env.OPENROUTER_API_KEY) ? ['openrouter'] : []),
  ];
}
class ProviderFailure extends Error {
  constructor(code) { super(code); this.code=code; }
}
export class ProvidersUnavailable extends Error {
  constructor(attempts) { super('AI_UNAVAILABLE'); this.attempts=attempts; }
}
function safeCode(error) {
  if (error instanceof ProviderFailure) return error.code;
  if (['INVALID_MODEL','PAID_MODEL_DISABLED','INCOMPLETE_MODEL_RESPONSE','INVALID_MODEL_RESPONSE'].includes(error?.message)) return error.message;
  return 'NETWORK_OR_RESPONSE_ERROR';
}
async function postJson(fetcher,url,headers,body,timeoutMs) {
  const controller = new AbortController();
  const timer = setTimeout(()=>controller.abort(), timeoutMs);
  try {
    const response = await fetcher(url,{
      method:'POST', headers:{'Content-Type':'application/json',...headers},
      body:JSON.stringify(body), signal:controller.signal,
    });
    if (!response.ok) throw new ProviderFailure('HTTP_'+response.status);
    return await response.json();
  } catch (error) {
    if (controller.signal.aborted) throw new ProviderFailure('TIMEOUT');
    throw error;
  } finally { clearTimeout(timer); }
}
function conversationTurns(prompt) {
  return typeof prompt === 'string' ? [{role:'user',content:prompt}] : prompt;
}
async function gemini(env,fetcher,system,prompt,model,timeoutMs) {
  if (!/^gemini-[a-z0-9.-]+$/.test(model)) throw Error('INVALID_MODEL');
  const data=await postJson(fetcher,
    'https://generativelanguage.googleapis.com/v1beta/models/'+model+':generateContent',
    {'x-goog-api-key':env.GEMINI_API_KEY},{
      systemInstruction:{parts:[{text:system}]},
      contents:conversationTurns(prompt).map(turn=>({role:turn.role==='assistant'?'model':'user',parts:[{text:turn.content}]})),
      generationConfig:{maxOutputTokens:1536,responseMimeType:'application/json',
        ...(model==='gemini-3.5-flash-lite' ? {thinkingConfig:{thinkingLevel:'MINIMAL'}} : {}),
        responseJsonSchema:schema},
    },timeoutMs);
  const candidate=data?.candidates?.[0];
  if (candidate?.finishReason!=='STOP') throw Error('INCOMPLETE_MODEL_RESPONSE');
  const text=candidate.content?.parts?.filter(p=>!p.thought && typeof p.text==='string').map(p=>p.text).join('');
  return {output:parseModelResult({response:text}),model:'Gemini / '+(data.modelVersion || model)};
}
async function openrouter(env,fetcher,system,prompt,timeoutMs) {
  const model=env.OPENROUTER_MODEL || OPENROUTER_MODEL;
  // Refuse a paid fallback or silently changing the allowed model class.
  if (model!==OPENROUTER_MODEL && !model.endsWith(':free')) throw Error('PAID_MODEL_DISABLED');
  const data=await postJson(fetcher,'https://openrouter.ai/api/v1/chat/completions',
    {Authorization:'Bearer '+env.OPENROUTER_API_KEY,'X-Title':'MoneyFlow'},{
      model,messages:[{role:'system',content:system+'\nReturn exactly one JSON object with keys scope ("allowed", "outside" or "unsafe") and answer (a string). No surrounding prose or code fences.'},...conversationTurns(prompt)],
      max_tokens:1536,
      // Keep privacy requirements. Avoid demanding native JSON-schema support
      // from the free router; locally validate the returned JSON instead.
      provider:{data_collection:'deny',zdr:true},
    },timeoutMs);
  const choice=data?.choices?.[0];
  if (choice?.finish_reason!=='stop') throw Error('INCOMPLETE_MODEL_RESPONSE');
  return {output:parseModelResult({response:choice.message?.content}),model:'OpenRouter / '+(data.model || model)};
}
// A single user message may use at most four provider attempts, under a
// shared wall-clock budget. Never retry a quota/auth error on the same model.
const transient = code => ['HTTP_502','HTTP_503','HTTP_504'].includes(code);
const delay = ms => new Promise(resolve=>setTimeout(resolve,ms));
export async function generatePublicAnswer(env,fetcher,system,prompt) {
  const attempts=[];
  const deadline=Date.now()+44000;
  const primary=env.GEMINI_MODEL || GEMINI_MODEL;
  const fallback=env.GEMINI_FALLBACK_MODEL;
  const plan=[];
  if (available(env.GEMINI_API_KEY)) {
    plan.push({provider:'gemini',model:primary,primary:true});
    if (available(fallback) && fallback!==primary) plan.push({provider:'gemini',model:fallback});
  }
  if (available(env.OPENROUTER_API_KEY)) plan.push({provider:'openrouter',model:env.OPENROUTER_MODEL || OPENROUTER_MODEL});
  for (let i=0;i<plan.length && i<4;i++) {
    const entry=plan[i];
    const remaining=deadline-Date.now();
    if (remaining<3000) break;
    const started=Date.now();
    try {
      const result=entry.provider==='gemini'
        ? await gemini(env,fetcher,system,prompt,entry.model,Math.min(14000,remaining))
        : await openrouter(env,fetcher,system,prompt,Math.min(14000,remaining));
      return {...result,provider:entry.provider};
    } catch (error) {
      const code=safeCode(error);
      // Only fixed codes and known model labels. Never log keys or payloads.
      attempts.push({provider:entry.provider,code});
      // Fast temporary failure: one short backoff retry before changing models.
      // No repeated retry loop and no retry for 429, 401, or 403.
      if (entry.primary && transient(code) && Date.now()-started<2500 &&
          deadline-Date.now()>30000) {
        await delay(700);
        plan.splice(i+1,0,{provider:'gemini',model:entry.model});
      }
      // A shared Gemini key rejected by authentication need not be tried on
      // a second model. OpenRouter remains independently available.
      if (entry.provider==='gemini' && ['HTTP_401','HTTP_403'].includes(code)) {
        while (plan[i+1]?.provider==='gemini') plan.splice(i+1,1);
      }
    }
  }
  throw new ProvidersUnavailable(attempts);
}
