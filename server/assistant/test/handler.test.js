import test from 'node:test';
import assert from 'node:assert/strict';
import {makeHandler} from '../src/index.js';
const body={question:'Berapa anggaran saya?',summary:{periodStart:'1 Des 2026',periodEnd:'6 Des 2026',recordedBalance:400000,income:500000,expense:100000,budget:200000,expenseCount:2,previousComparableExpense:50000,previousComparableCount:1,categories:{Makanan:100000}}};
const request=()=>new Request('https://worker.example/assistant',{method:'POST',body:JSON.stringify(body)});
const handler=makeHandler(async()=> 'test-user');
function env(scope='allowed'){
  let calls=0;
  return {ASSISTANT_LIMIT:{limit:async()=>({success:true})}, AI:{run:async()=>{
    calls++; return {response:JSON.stringify({scope,answer:calls===1?'':'Sisa anggaran Rp100.000.'})};
  }},get calls(){return calls;}};
}
test('authorized and in-scope calls use the model twice',async()=>{
  const e=env(),response=await handler(request(),e);
  assert.equal(response.status,200); assert.equal((await response.json()).source,'generative'); assert.equal(e.calls,2);
});
test('outside-scope request stops before answer generation',async()=>{
  const e=env('outside'),response=await handler(request(),e);
  assert.equal((await response.json()).source,'scope'); assert.equal(e.calls,1);
});
test('authentication and rate limiting prevent inference',async()=>{
  const e=env(),unauthorized=makeHandler(async()=>{throw Error('unauthorized');});
  assert.equal((await unauthorized(request(),e)).status,401);
  e.ASSISTANT_LIMIT.limit=async()=>({success:false});
  assert.equal((await handler(request(),e)).status,429); assert.equal(e.calls,0);
});
test('model failure returns unavailable',async()=>{
  const e=env(); e.AI.run=async()=>{throw Error('offline');};
  assert.equal((await handler(request(),e)).status,503);
});
