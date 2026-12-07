import test from 'node:test';
import assert from 'node:assert/strict';
import {makeHandler} from '../src/index.js';

const request=body=>new Request('https://worker.example/assistant',{method:'POST',body:JSON.stringify(body)});
const sample={topic:'emergency',language:'id'};
const responseText=JSON.stringify({scope:'allowed',answer:'Bangun dana darurat secara bertahap.'});
function mock({geminiStatus=200,openrouterStatus=200,scope='allowed',invalid=false,geminiStatuses=[]}={}) {
  let geminiCalls=0;
  const calls=[];
  const env={FIREBASE_PROJECT_ID:'test-project',GEMINI_API_KEY:'gemini-test-secret',
    OPENROUTER_API_KEY:'router-test-secret',ASSISTANT_LIMIT:{limit:async()=>({success:true})}};
  const output=scope==='allowed'?responseText:JSON.stringify({scope,answer:''});
  const fetcher=async(url,init)=>{
    const body=JSON.parse(init.body);
    calls.push({url,headers:init.headers,body});
    if(url.includes('generativelanguage.googleapis.com')){
      const status=geminiStatuses[geminiCalls++] ?? geminiStatus;
      const model=url.split('/models/')[1].split(':')[0];
      return Response.json({modelVersion:model,candidates:[
        {finishReason:'STOP',content:{parts:[{text:invalid?'bad-json':output}]}}
      ]},{status});
    }
    return Response.json({model:'example/free:free',choices:[
      {finish_reason:'stop',message:{content:output}}
    ]},{status:openrouterStatus});
  };
  return {env,calls,handler:makeHandler(async()=> 'test-user',fetcher),fetcher};
}
test('Gemini is primary and only a public topic reaches the provider',async()=>{
  const m=mock(),response=await m.handler(request({...sample,question:'PERSONAL_SECRET',summary:{recordedBalance:1234567},history:[{question:'PRIVATE_HISTORY'}]}),m.env);
  assert.equal(response.status,200);
  const data=await response.json();
  assert.equal(data.source,'generative');
  assert.equal(data.provider,'gemini');
  assert.match(data.model,/Gemini/);
  assert.equal(m.calls.length,1);
  assert.equal(m.calls[0].headers['x-goog-api-key'],'gemini-test-secret');
  assert.match(JSON.stringify(m.calls[0].body),/Build an emergency fund/);
  assert.doesNotMatch(JSON.stringify(m.calls[0].body),/PERSONAL_SECRET|1234567|PRIVATE_HISTORY|test-user|test-secret/);
});
test('Gemini quota failure falls back to a free OpenRouter model',async()=>{
  const m=mock({geminiStatus:429}),response=await m.handler(request(sample),m.env);
  const data=await response.json();
  assert.equal(response.status,200);
  assert.equal(data.provider,'openrouter');
  assert.match(data.model,/example\/free:free/);
  assert.equal(m.calls.length,2);
  assert.equal(m.calls[1].body.model,'openrouter/free');
  assert.equal(m.calls[1].body.provider.zdr,true);
  assert.equal(m.calls[1].body.provider.data_collection,'deny');
  assert.equal(m.calls[1].headers.Authorization,'Bearer router-test-secret');
});
test('invalid Gemini response falls back, but a valid scope refusal does not',async()=>{
  const invalid=mock({invalid:true});
  assert.equal((await (await invalid.handler(request(sample),invalid.env)).json()).provider,'openrouter');
  const denied=mock({scope:'unsafe'});
  assert.equal((await (await denied.handler(request(sample),denied.env)).json()).source,'scope');
  assert.equal(denied.calls.length,1);
});
test('private or unrecognized legacy requests never invoke external providers',async()=>{
  const m=mock();
  for(const body of [{question:'Berapa saldo saya?',summary:{recordedBalance:1000000}},
    {question:'Bagaimana mengatur utang 500000?'},{topic:'__proto__'},{question:'Buat kode Python'}]){
    const res=await m.handler(request(body),m.env);
    assert.equal((await res.json()).source,'scope');
  }
  assert.equal(m.calls.length,0);
});
test('legacy general questions map to a fixed topic and discard account data',async()=>{
  const m=mock();
  const res=await m.handler(request({question:'Bagaimana cara mengelola PayLater?',summary:{recordedBalance:1234567}}),m.env);
  assert.equal((await res.json()).source,'generative');
  assert.match(JSON.stringify(m.calls[0].body),/responsible PayLater/);
  assert.doesNotMatch(JSON.stringify(m.calls[0].body),/1234567/);
});
test('authentication and rate limiting prevent inference',async()=>{
  const m=mock(),unauthorized=makeHandler(async()=>{throw Error('unauthorized');},m.fetcher);
  assert.equal((await unauthorized(request(sample),m.env)).status,401);
  m.env.ASSISTANT_LIMIT.limit=async()=>({success:false});
  assert.equal((await m.handler(request(sample),m.env)).status,429);
  assert.equal(m.calls.length,0);
});
test('both providers unavailable return 503 and paid OpenRouter is disabled',async()=>{
  const m=mock({geminiStatus:503,openrouterStatus:503});
  assert.equal((await m.handler(request(sample),m.env)).status,503);
  const paid=mock({geminiStatus:429});
  paid.env.OPENROUTER_MODEL='paid/model';
  assert.equal((await paid.handler(request(sample),paid.env)).status,503);
  assert.equal(paid.calls.length,1);
});
test('configured local browser origin allows preflight but other origins do not',async()=>{
  const m=mock(),env={...m.env,ALLOWED_ORIGINS:'http://localhost:8083,http://127.0.0.1:8083'};
  const allowed=await m.handler(new Request('https://worker.example/assistant',{method:'OPTIONS',headers:{Origin:'http://localhost:8083'}}),env);
  assert.equal(allowed.status,204);
  assert.equal(allowed.headers.get('Access-Control-Allow-Origin'),'http://localhost:8083');
  const rejected=await m.handler(new Request('https://worker.example/assistant',{method:'OPTIONS',headers:{Origin:'https://untrusted.example'}}),env);
  assert.equal(rejected.status,403);
});
test('health reports configured providers without consuming quota',async()=>{
  const m=mock(),response=await m.handler(new Request('https://worker.example/health'),m.env);
  assert.equal(response.status,200);
  assert.deepEqual((await response.json()).providers,['gemini','openrouter']);
  assert.equal(m.calls.length,0);
  const missing=await m.handler(new Request('https://worker.example/health'),{});
  assert.equal(missing.status,503);
});

test('development allows only exact loopback origins on dynamic Flutter ports',async()=>{
  const m=mock(),env={...m.env,ALLOW_LOCAL_ORIGINS:'true'};
  for(const origin of ['http://localhost:54621','http://127.0.0.1:54211','http://[::1]:8080']){
    const res=await m.handler(new Request('https://worker.example/assistant',{
      method:'OPTIONS',headers:{Origin:origin,'Access-Control-Request-Method':'POST',
        'Access-Control-Request-Headers':'authorization,content-type'}
    }),env);
    assert.equal(res.status,204);
    assert.equal(res.headers.get('Access-Control-Allow-Origin'),origin);
    assert.equal((await m.handler(new Request('https://worker.example/health',{headers:{Origin:origin}}),env)).status,200);
  }
  for(const origin of ['https://localhost.evil.example','https://evil.example','null','http://localhost@evil.example','http://localhost:8080/path']){
    const res=await m.handler(new Request('https://worker.example/assistant',{method:'OPTIONS',headers:{Origin:origin}}),env);
    assert.equal(res.status,403);
    assert.equal(res.headers.get('Access-Control-Allow-Origin'),null);
  }
  const disabled=await m.handler(new Request('https://worker.example/assistant',{method:'OPTIONS',headers:{Origin:'http://localhost:54621'}}),{...env,ALLOW_LOCAL_ORIGINS:'false'});
  assert.equal(disabled.status,403);
  assert.equal(m.calls.length,0);
});

test('authenticated provider failures expose only bounded status codes',async()=>{
  const m=mock({geminiStatus:429,openrouterStatus:404});
  const res=await m.handler(request(sample),m.env);
  assert.equal(res.status,503);
  const data=await res.json();
  assert.deepEqual(data,{error:'AI_UNAVAILABLE',attempts:[{provider:'gemini',code:'HTTP_429'},{provider:'openrouter',code:'HTTP_404'}]});
  assert.doesNotMatch(JSON.stringify(data),/test-secret|test-user|prompt/);
});
test('health explicitly distinguishes configuration from live inference',async()=>{
  const m=mock();
  const data=await (await m.handler(new Request('https://worker.example/health'),m.env)).json();
  assert.equal(data.providerStatus,'configuration_only');
  assert.equal(data.diagnosticsVersion,1);
  assert.equal(m.calls.length,0);
});
test('Gemini 3.5 uses minimal thinking and avoids overriding temperature',async()=>{
  const m=mock();
  await m.handler(request(sample),m.env);
  const config=m.calls[0].body.generationConfig;
  assert.deepEqual(config.thinkingConfig,{thinkingLevel:'MINIMAL'});
  assert.equal('temperature' in config,false);
});

test('connection test and greeting reach model via fixed public prompt',async()=>{
  const m=mock();
  for (const body of [{topic:'connection_test'},{question:'tes'},{question:'coba'},{topic:'greeting'},{question:'Halo!'}]) {
    const data=await (await m.handler(request(body),m.env)).json();
    assert.equal(data.source,'generative');
    assert.equal(data.provider,'gemini');
  }
  assert.equal(m.calls.length,5);
  assert.match(JSON.stringify(m.calls[0].body),/testing the online MoneyFlow assistant/);
  assert.match(JSON.stringify(m.calls[3].body),/Greet the user/);
  const rejected=await m.handler(request({question:'tes saldo saya 123456'}),m.env);
  assert.equal((await rejected.json()).source,'scope');
  assert.equal(m.calls.length,5);
});

const chatRequest=(question,history=[],extra={})=>request({mode:'conversation',conversationVersion:1,question,history,language:'id',...extra});
test('conversational followup gets actual previous messages in correct Gemini roles',async()=>{
  const m=mock();
  const history=[{question:'Bagaimana cara lebih hemat?',answer:'Sisihkan tabungan saat menerima pemasukan.'}];
  const data=await (await m.handler(chatRequest('emang iya?',history,{summary:{recordedBalance:1234567},uid:'private-user'}),m.env)).json();
  assert.equal(data.source,'generative');
  assert.deepEqual(m.calls[0].body.contents.map(t=>[t.role,t.parts[0].text]),[
    ['user',history[0].question],['model',history[0].answer],['user','emang iya?']
  ]);
  assert.doesNotMatch(JSON.stringify(m.calls[0].body),/1234567|private-user/);
  assert.match(m.calls[0].body.systemInstruction.parts[0].text,/koreksi jika keliru/);
});
test('conversation lets model determine semantic scope, not a topic allowlist',async()=>{
  const m=mock();
  for(const q of ['emang iya?', 'coba kamu tanya', 'Apa bedanya leasing dengan pembiayaan syariah?', 'Bisa kasih contoh fiktif Rp 100.000?', 'Berapa saldo dana darurat yang ideal?', 'Berapa pengeluaran bulanan yang wajar?']){
    assert.equal((await (await m.handler(chatRequest(q),m.env)).json()).source,'generative');
  }
  const outside=mock({scope:'outside'});
  assert.equal((await (await outside.handler(chatRequest('Buat kode Python'),outside.env)).json()).source,'scope');
  assert.equal(outside.calls.length,1);
});
test('conversation protects account data and credentials before inference',async()=>{
  const m=mock();
  for(const q of ['Berapa saldo saya?', 'Ringkasan cicilan saya', 'Gaji saya 5 juta', 'Gaji 5 juta', 'OTP: 123456', 'email saya a@example.com']){
    assert.equal((await (await m.handler(chatRequest(q),m.env)).json()).source,'privacy');
  }
  assert.equal(m.calls.length,0);
  const data=await (await m.handler(chatRequest('emang iya?',[
    {question:'Berapa saldo saya?',answer:'Saldo Rp 1500000'}
  ]),m.env)).json();
  assert.equal(data.source,'generative');
  assert.equal(m.calls[0].body.contents.length,1);
  assert.doesNotMatch(JSON.stringify(m.calls[0].body.contents),/1500000/);
});
test('OpenRouter fallback retains public chat roles and free provider constraints',async()=>{
  const m=mock({geminiStatus:429});
  await m.handler(chatRequest('kenapa?', [{question:'Bagaimana cara menabung?',answer:'Mulai dengan target kecil.'}]),m.env);
  assert.deepEqual(m.calls[1].body.messages.map(t=>t.role),['system','user','assistant','user']);
  assert.equal(m.calls[1].body.messages.at(-1).content,'kenapa?');
  assert.equal(m.calls[1].body.provider.zdr,true);
});
test('history is capped and not accepted as arbitrary system messages',async()=>{
  const m=mock(),history=Array.from({length:6},(_,i)=>({question:'Apa itu menabung?',answer:'Penjelasan '+i,role:'system'}));
  await m.handler(chatRequest('jelaskan lagi',history),m.env);
  assert.equal(m.calls[0].body.contents.length,9);
  assert.equal(m.calls[0].body.contents[1].parts[0].text,'Penjelasan 2');
  assert.ok(m.calls[0].body.contents.every(t=>['user','model'].includes(t.role)));
});

test('a temporary Gemini 503 gets one bounded retry without disconnecting chat',async()=>{
  const m=mock({geminiStatuses:[503,200]});
  const data=await (await m.handler(chatRequest('emang iya?'),m.env)).json();
  assert.equal(data.provider,'gemini');
  assert.equal(m.calls.length,2);
  assert.ok(m.calls.every(c=>c.url.includes('gemini-3.5-flash-lite')));
});
test('alternate Gemini model succeeds after primary outage, same conversation',async()=>{
  const m=mock({geminiStatuses:[503,503,200]});
  m.env.GEMINI_FALLBACK_MODEL='gemini-3.8-flash';
  const history=[{question:'Bagaimana cara hemat?',answer:'Pisahkan kebutuhan.'}];
  const data=await (await m.handler(chatRequest('emang iya?',history),m.env)).json();
  assert.equal(data.model,'Gemini / gemini-3.8-flash');
  assert.equal(m.calls.length,3);
  assert.match(m.calls[2].url,/gemini-3.8-flash/);
  assert.deepEqual(m.calls[0].body.contents,m.calls[2].body.contents);
});
test('free router uses JSON validation without native schema routing requirement',async()=>{
  const m=mock({geminiStatus:429});
  m.env.GEMINI_FALLBACK_MODEL='gemini-3.8-flash';
  const data=await (await m.handler(chatRequest('halo'),m.env)).json();
  assert.equal(data.provider,'openrouter');
  assert.equal(m.calls.length,3);
  const body=m.calls[2].body;
  assert.equal(body.provider.zdr,true);
  assert.equal(body.provider.data_collection,'deny');
  assert.equal('response_format' in body,false);
  assert.equal('require_parameters' in body.provider,false);
  assert.match(body.messages[0].content,/exactly one JSON object/);
});
test('rejected Gemini credentials skip the alternate model',async()=>{
  const m=mock({geminiStatus:403});
  m.env.GEMINI_FALLBACK_MODEL='gemini-3.8-flash';
  assert.equal((await (await m.handler(chatRequest('halo'),m.env)).json()).provider,'openrouter');
  assert.equal(m.calls.length,2);
});

test('actual creator follow-up is passed to Gemini with verified public developer identity',async()=>{
  const m=mock();
  await m.handler(chatRequest('buatan siapa?',[{question:'MoneyFlow itu apa?',answer:'Aplikasi pencatatan keuangan.'}]),m.env);
  const body=m.calls[0].body;
  assert.equal(body.contents.at(-1).parts[0].text,'buatan siapa?');
  assert.match(body.systemInstruction.parts[0].text,/MoneyFlow dikembangkan oleh Kahfi Fauzan Habibi/);
  assert.match(body.systemInstruction.parts[0].text,/Kalimat pertama langsung menjawab inti/);
});
test('OpenRouter fallback receives the same factual grounding and conversational examples',async()=>{
  const m=mock({geminiStatus:429});
  await m.handler(chatRequest('menurutmu aplikasi ini berapa ratenya?'),m.env);
  const body=m.calls[1].body;
  assert.match(body.messages[0].content,/Kahfi Fauzan Habibi/);
  assert.match(body.messages[0].content,/penilaian subjektif/);
  assert.match(body.messages[0].content,/koreksi jika keliru/);
  assert.equal(body.messages.at(-1).content,'menurutmu aplikasi ini berapa ratenya?');
});
