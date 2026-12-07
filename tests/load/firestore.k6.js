import http from 'k6/http';
import { check, sleep, fail } from 'k6';
import { Rate } from 'k6/metrics';
import exec from 'k6/execution';

// Hard-coded loopback and demo project: cannot target production.
const project='demo-moneyflow-load';
const auth='http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts';
const root='http://127.0.0.1:8080/v1/projects/'+project+'/databases/(default)/documents';
const unexpected=new Rate('unexpected_response');
const PROFILE=__ENV.PROFILE||'smoke';
const plans={
  smoke:{executor:'constant-vus',vus:1,duration:'15s'},
  load:{executor:'ramping-vus',startVUs:1,stages:[
    {duration:'20s',target:10},{duration:'40s',target:25},
    {duration:'40s',target:50},{duration:'20s',target:0}]},
  stress:{executor:'ramping-vus',startVUs:1,stages:[
    {duration:'30s',target:25},{duration:'45s',target:50},
    {duration:'45s',target:100},{duration:'30s',target:0}]},
};
if(!plans[PROFILE])throw new Error('Unknown PROFILE');
export const options={
  scenarios:{ledger:plans[PROFILE]},
  thresholds:{
    unexpected_response:['rate<0.01'],
    checks:['rate>0.99'],
    'http_req_duration{op:list}':['p(95)<1000'],
    'http_req_duration{op:write}':['p(95)<1000'],
  },
};
let session;
const runId=String(Date.now());
const params=(op,token)=>({headers:{'Content-Type':'application/json',
  ...(token?{Authorization:'Bearer '+token}:{})},tags:{op},timeout:'10s'});
function expectStatus(res,status,label){
  const ok=check(res,{[label]:r=>r.status===status});
  unexpected.add(!ok);return ok;
}
function account(){
  if(session)return session;
  const email='load-'+runId+'-'+exec.vu.idInTest+'@example.invalid';
  const r=http.post(auth+':signUp?key=demo',JSON.stringify({
    email,password:'emulator-only-password',returnSecureToken:true}),params('auth'));
  if(!expectStatus(r,200,'auth succeeds'))fail('Local Auth emulator failed: '+r.status);
  session={uid:r.json('localId'),token:r.json('idToken')};
  if(!session.uid||!session.token)fail('No emulator session');
  // Verify the fixture denies reading another user's documents.
  const denied=http.get(root+'/users/other-user/transactions',params('isolation',session.token));
  if(!expectStatus(denied,403,'cross-user read denied'))fail('Fixture isolation failed');
  const deniedWrite=http.patch(root+'/users/other-user/transactions/forbidden',
    JSON.stringify({fields:{amount:{integerValue:'1'}}}),params('isolation',session.token));
  if(!expectStatus(deniedWrite,403,'cross-user write denied'))fail('Fixture isolation failed');
  return session;
}
export default function(){
  const s=account(),base=root+'/users/'+s.uid+'/transactions';
  const id='load-'+runId+'-'+exec.vu.idInTest+'-'+exec.vu.iterationInScenario;
  const data={fields:{title:{stringValue:'Synthetic transaction'},
    amount:{integerValue:'-25000'},wallet:{stringValue:'Test wallet'},
    category:{stringValue:'Makanan'},date:{timestampValue:new Date().toISOString()}}};
  const write=http.patch(base+'/'+id,JSON.stringify(data),params('write',s.token));
  if(expectStatus(write,200,'transaction saved')){
    const read=http.get(base+'/'+id,params('read',s.token));
    if(expectStatus(read,200,'transaction readable')){
      const same=check(read,{'amount unchanged':r=>String(r.json('fields.amount.integerValue'))==='-25000'});
      unexpected.add(!same);
    }
  }
  // Mirrors the current unbounded ledger, following REST pagination to completion.
  let next='',pages=0,docs=0;
  do{
    const url=base+'?pageSize=100'+(next?'&pageToken='+encodeURIComponent(next):'');
    const list=http.get(url,params('list',s.token));
    if(!expectStatus(list,200,'ledger page readable'))break;
    const response=list.json();
    docs+=(response.documents||[]).length;
    next=response.nextPageToken||'';
    pages++;
    if(pages>=100&&next){unexpected.add(true);fail('Synthetic history exceeded safety cap');}
  }while(next);
  if(docs===0){unexpected.add(true);}
  sleep(1);
}
