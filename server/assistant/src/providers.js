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
async function postJson(fetcher,url,headers,body) {
  const controller = new AbortController();
  const timer = setTimeout(()=>controller.abort(), 15000);
  try {
    const response = await fetcher(url,{
      method:'POST', headers:{'Content-Type':'application/json',...headers},
      body:JSON.stringify(body), signal:controller.signal,
    });
    if (!response.ok) throw Error('PROVIDER_UNAVAILABLE');
    return await response.json();
  } finally { clearTimeout(timer); }
}
async function gemini(env,fetcher,system,prompt) {
  const model=env.GEMINI_MODEL || GEMINI_MODEL;
  if (!/^gemini-[a-z0-9.-]+$/.test(model)) throw Error('INVALID_MODEL');
  const data=await postJson(fetcher,
    'https://generativelanguage.googleapis.com/v1beta/models/'+model+':generateContent',
    {'x-goog-api-key':env.GEMINI_API_KEY},{
      systemInstruction:{parts:[{text:system}]},
      contents:[{role:'user',parts:[{text:prompt}]}],
      generationConfig:{temperature:0.2,maxOutputTokens:1536,responseMimeType:'application/json',
        responseJsonSchema:schema},
    });
  const candidate=data?.candidates?.[0];
  if (candidate?.finishReason!=='STOP') throw Error('INCOMPLETE_MODEL_RESPONSE');
  const text=candidate.content?.parts?.filter(p=>!p.thought && typeof p.text==='string').map(p=>p.text).join('');
  return {output:parseModelResult({response:text}),model:'Gemini / '+(data.modelVersion || model)};
}
async function openrouter(env,fetcher,system,prompt) {
  const model=env.OPENROUTER_MODEL || OPENROUTER_MODEL;
  // Refuse a paid fallback or silently changing the allowed model class.
  if (model!==OPENROUTER_MODEL && !model.endsWith(':free')) throw Error('PAID_MODEL_DISABLED');
  const data=await postJson(fetcher,'https://openrouter.ai/api/v1/chat/completions',
    {Authorization:'Bearer '+env.OPENROUTER_API_KEY,'X-Title':'MoneyFlow'},{
      model,messages:[{role:'system',content:system},{role:'user',content:prompt}],
      temperature:0.2,max_tokens:1200,
      provider:{require_parameters:true,data_collection:'deny',zdr:true},
      response_format:{type:'json_schema',json_schema:{name:'moneyflow_answer',strict:true,schema}},
    });
  const choice=data?.choices?.[0];
  if (choice?.finish_reason!=='stop') throw Error('INCOMPLETE_MODEL_RESPONSE');
  return {output:parseModelResult({response:choice.message?.content}),model:'OpenRouter / '+(data.model || model)};
}
export async function generatePublicAnswer(env,fetcher,system,prompt) {
  for (const provider of configuredProviders(env)) {
    try {
      const result = provider==='gemini'
        ? await gemini(env,fetcher,system,prompt)
        : await openrouter(env,fetcher,system,prompt);
      return {...result,provider};
    } catch {
      // No API keys, prompts, upstream payloads or private details are logged.
      // Only technical failures fall through; a valid scope refusal is returned as-is.
    }
  }
  throw Error('AI_UNAVAILABLE');
}
