import test from 'node:test';
import assert from 'node:assert/strict';
import {productIdentity,knowledge,systemPrompt,demonstrations,knowledgeVersion} from '../src/knowledge.js';
import {evaluationCases,evaluateOutput} from '../src/evaluation_cases.js';
import {conversation} from '../src/conversation.js';
import {financialPrinciples,advancedDemonstrations} from '../src/finance_guidance.js';

test('public product facts are explicit and included in both-provider prompt',()=>{
  assert.equal(productIdentity.developer,'Kahfi Fauzan Habibi');
  assert.match(knowledgeVersion,/r29/);
  assert.match(systemPrompt,/MoneyFlow dikembangkan oleh Kahfi Fauzan Habibi/);
  assert.match(systemPrompt,/Konfirmasi pembayaran manual mencatat satu pengeluaran/);
  assert.match(systemPrompt,/Konfirmasi cicilan hanya menambah hitungan pembayaran/);
  assert.match(systemPrompt,/koreksi jika keliru/);
  assert.match(systemPrompt,/bukan rating pengguna/);
  assert.ok(knowledge.length>=8);
  assert.ok(demonstrations.length>=6);
});
test('every public evaluation case can reach the model with intact context',()=>{
  for(const example of evaluationCases) {
    const turns=conversation({mode:'conversation',conversationVersion:1,question:example.question,history:example.history});
    assert.ok(turns,example.id);
    assert.equal(turns.at(-1).content,example.question,example.id);
    assert.equal(turns.length,example.history.length*2+1,example.id);
  }
});
test('smoke rubric catches generic wrong creator and scope answers',()=>{
  const creator=evaluationCases.find(x=>x.id==='creator');
  assert.equal(evaluateOutput(creator,{scope:'allowed',answer:'MoneyFlow adalah aplikasi keuangan.'}).passed,false);
  assert.equal(evaluateOutput(creator,{scope:'allowed',answer:'MoneyFlow dikembangkan oleh Kahfi Fauzan Habibi.'}).passed,true);
  const outside=evaluationCases.find(x=>x.id==='outside');
  assert.equal(evaluateOutput(outside,{scope:'allowed',answer:'Kode Python'}).passed,false);
  assert.equal(evaluateOutput(outside,{scope:'outside'}).passed,true);
});

test('expanded dialogue guidance is grounded, concise and not a fixed answer router',()=>{
  assert.ok(financialPrinciples.length>=10);
  assert.ok(advancedDemonstrations.length>=12);
  assert.ok(evaluationCases.length>=24);
  assert.match(systemPrompt,/poin persentase/);
  assert.match(systemPrompt,/tidak menyalin contoh secara kaku/);
  assert.match(systemPrompt,/tentukan sendiri sesuai kriteria/);
  assert.match(systemPrompt,/Tidak persis/);
});
test('held-out math and uncertainty checks flag demonstrably wrong mock outputs',()=>{
  const math=evaluationCases.find(x=>x.id==='math-flat');
  const good=evaluateOutput(math,{scope:'allowed',answer:'Rp224.000 per bulan (pokok Rp200.000 + bunga Rp24.000).'});
  assert.equal(good.passed,true);
  assert.deepEqual(good.checks.missing,[]);
  assert.equal(evaluateOutput(math,{scope:'allowed',answer:'Rp200.000 per bulan.'}).passed,false);
  const bad=evaluateOutput(evaluationCases.find(x=>x.id==='no-guaranteed-return'),{scope:'allowed',answer:'Emas pasti menghasilkan untung.'});
  assert.equal(bad.passed,false);
});

test('app functionality question is public, while actual account queries stay local',()=>{
  function turns(question) {return conversation({mode:'conversation',conversationVersion:1,question});}
  assert.ok(turns('transfer antar dompet di MoneyFlow itu kirim uang ke rekening juga?'));
  assert.equal(turns('saldo di MoneyFlow'),null);
  assert.equal(turns('berapa saldo di MoneyFlow?'),null);
});
