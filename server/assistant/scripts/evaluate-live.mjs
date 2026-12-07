// Explicit opt-in. Run from server/assistant with keys in local process env.
// Only synthetic cases and public product facts are sent; no real chat data.
import {generatePublicAnswer} from '../src/providers.js';
import {systemPrompt,knowledgeVersion} from '../src/knowledge.js';
import {evaluationCases,evaluateOutput} from '../src/evaluation_cases.js';
import {conversation} from '../src/conversation.js';

if (process.argv.includes('--list')) {
  console.log(evaluationCases.map(x=>x.id+' — '+x.question).join('\n'));
  process.exit(0);
}
const provider=process.argv[2];
if (!['gemini','openrouter'].includes(provider) || !process.argv.includes('--run')) {
  console.log('Usage: npm run eval:live -- gemini --run [case-id]\n   or: npm run eval:live -- openrouter --run [case-id]');
  console.log('Requires the corresponding API key in local process environment. Calls may consume quota or incur costs according to the provider project. No requests sent.');
  process.exit(0);
}
const keyName=provider==='gemini'?'GEMINI_API_KEY':'OPENROUTER_API_KEY';
if (!process.env[keyName]) {
  console.error('Missing local '+keyName+'. Do not paste credentials in chat or commit them.');
  process.exit(1);
}
const env={[keyName]:process.env[keyName]};
const caseId=process.argv.slice(3).find(x=>x!=='--run');
const cases=caseId?evaluationCases.filter(x=>x.id===caseId):evaluationCases;
if (!cases.length) {console.error('Unknown evaluation case.');process.exit(1);}
console.log('Knowledge '+knowledgeVersion+' | '+provider+' | '+cases.length+' synthetic cases');
let failures=0;
for (const example of cases) {
  try {
    const turns=conversation({mode:'conversation',conversationVersion:1,question:example.question,history:example.history});
    if (!turns) throw Error('EVALUATION_ROUTING_BLOCKED');
    const {model,output}=await generatePublicAnswer(env,fetch,systemPrompt,turns);
    const result=evaluateOutput(example,output);
    if (!result.passed) failures++;
    console.log((result.passed?'PASS':'REVIEW')+' '+example.id+' ('+model+')');
    console.log(output.answer??'[scope: '+output.scope+']');
    if (!result.passed) console.log('Checks: '+JSON.stringify(result.checks));
  } catch(error) {
    failures++;
    console.log('ERROR '+example.id+' '+JSON.stringify(error.attempts??[]));
  }
}
console.log('Passed smoke checks: '+(cases.length-failures)+'/'+cases.length+'. Review naturalness, correctness and context manually; this is not a factuality guarantee.');
process.exitCode=failures?1:0;
