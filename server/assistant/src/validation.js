const categoriesAllowed = new Set(['Makanan','Transportasi','Belanja','Tagihan','Hiburan','Kesehatan','Lainnya','Other']);
const clean = (value, max) => typeof value === 'string' ? value.trim().slice(0, max) : '';
const amount = (value, signed = false) => typeof value === 'number' && Number.isFinite(value) &&
  Math.abs(value) <= 1e15 && (signed || value >= 0) ? Math.round(value) : null;
const count = value => Number.isSafeInteger(value) && value >= 0 && value <= 1e7 ? value : null;
const date = value => typeof value === 'string' && /^\d{1,2} (Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agu|Sep|Okt|Nov|Des) \d{4}$/.test(value) ? value : null;

export function redact(value) {
  return value.replace(/(?:\d[ -]?){12,19}/g, '[nomor disembunyikan]')
    .replace(/(?:\b(?:PIN|OTP|CVV|CVC|password|kata sandi)\b\s*[:=]\s*)\S+/gi, '[kredensial disembunyikan]')
    .replace(/\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/gi, '[email disembunyikan]');
}

export function validate(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw Error('BAD_REQUEST');
  const question = clean(body.question, 1001);
  if (!question || question.length > 1000) throw Error('BAD_QUESTION');
  const s = body.summary;
  if (!s || typeof s !== 'object' || Array.isArray(s)) throw Error('BAD_SUMMARY');
  const summary = {
    periodStart: date(s.periodStart), periodEnd: date(s.periodEnd),
    recordedBalance: amount(s.recordedBalance, true),
    income: amount(s.income), expense: amount(s.expense),
    budget: s.budget == null ? null : amount(s.budget),
    expenseCount: count(s.expenseCount),
    previousComparableExpense: amount(s.previousComparableExpense),
    previousComparableCount: count(s.previousComparableCount),
  };
  if (['periodStart','periodEnd','recordedBalance','income','expense','expenseCount','previousComparableExpense','previousComparableCount'].some(k => summary[k] === null) ||
    (s.budget != null && summary.budget === null)) throw Error('BAD_SUMMARY');
  if (!s.categories || typeof s.categories !== 'object' || Array.isArray(s.categories) || Object.keys(s.categories).length > 80) throw Error('BAD_CATEGORIES');
  const totals = new Map();
  for (const [key, value] of Object.entries(s.categories)) {
    const n = amount(value);
    if (n === null) throw Error('BAD_CATEGORIES');
    const label = categoriesAllowed.has(key) ? key : 'Lainnya';
    totals.set(label, (totals.get(label) ?? 0) + n);
  }
  summary.categories = Object.fromEntries([...totals].sort((a,b) => b[1] - a[1]));
  summary.net = summary.income - summary.expense;
  summary.remainingBudget = summary.budget === null ? null : summary.budget - summary.expense;
  summary.expenseIncomePercent = summary.income > 0 ? Math.round(1000 * summary.expense / summary.income) / 10 : null;
  summary.expenseChangePercent = summary.previousComparableExpense > 0
    ? Math.round(1000 * (summary.expense - summary.previousComparableExpense) / summary.previousComparableExpense) / 10 : null;
  const largest = [...totals].sort((a,b) => b[1] - a[1])[0];
  summary.topCategory = largest && summary.expense > 0 ? {
    category: largest[0], amount: largest[1], percent: Math.round(1000 * largest[1] / summary.expense) / 10,
    savingsSimulation10Percent: Math.round(largest[1] * .1),
  } : null;
  const history = Array.isArray(body.history) ? body.history.slice(-4).map(turn => ({
    question: redact(clean(turn?.question, 1000)),
    answer: redact(clean(turn?.answer, 1200)),
  })).filter(turn => turn.question && turn.answer) : [];
  return {question: redact(question), summary, history};
}

export function parseModelResult(result) {
  const raw = result?.response;
  let parsed;
  try {
    // Workers AI JSON mode can return an object; plain text adapters return JSON text.
    parsed = typeof raw === 'string'
      ? JSON.parse(raw.trim().replace(/^```(?:json)?\s*/i,'').replace(/\s*```$/,''))
      : raw;
  } catch { throw Error('INVALID_MODEL_RESPONSE'); }
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) throw Error('INVALID_MODEL_RESPONSE');
  if (!['allowed','outside','unsafe'].includes(parsed.scope)) throw Error('INVALID_MODEL_RESPONSE');
  if (parsed.scope !== 'allowed') return {scope: parsed.scope};
  const answer = clean(parsed.answer, 4001);
  if (!answer || answer.length > 4000) throw Error('INVALID_MODEL_RESPONSE');
  return {scope:'allowed',answer:redact(answer)};
}
