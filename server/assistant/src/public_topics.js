// Only these pre-authored, non-personal prompts may reach external models.
// No raw chat, financial aggregates, account identifiers or history are forwarded.
export const publicTopics = Object.freeze({
  "emergency": "Build an emergency fund and decide a suitable general target.",
  "paylater": "Explain responsible PayLater use, risks and general repayment strategies.",
  "interest": "Explain flat, effective and compound interest and the importance of total cost.",
  "installments": "Explain how to plan installment payments, compare total costs and avoid overborrowing.",
  "debt": "Explain debt repayment methods and common borrowing risks in general.",
  "subscriptions": "Explain how to review recurring subscriptions and payment schedules.",
  "nfc": "Explain MoneyFlow's read-only NFC card features and known compatibility limitations.",
  "cards": "Explain the general differences between debit, credit and prepaid cards and safe use.",
  "transfer": "Explain how to record a transfer between wallets in MoneyFlow.",
  "wallet": "Explain how to organize wallets and distinguish a recorded balance from a real bank balance.",
  "transactions": "Explain how to record and categorize transactions in MoneyFlow.",
  "cashflow": "Explain cash flow, income, expenses and the meaning of net cash flow.",
  "budget": "Explain practical budgeting methods and how to monitor a budget.",
  "saving": "Explain practical money-saving habits and planning savings goals.",
  "investment": "Explain general investment risks, diversification and differences between saving and investing without recommending a specific investment.",
  "inflation": "Explain the effect of inflation on purchasing power and household budgeting.",
  "security": "Explain safe financial account practices and prevention of phishing and fraud without requesting credentials.",
  "app": "Explain how to use MoneyFlow's finance-tracking features and its limitations."
});
const aliases = {
  "emergency": "dana darurat|emergency fund",
  "paylater": "paylater|pay later|spaylater|gopaylater|buy now pay later",
  "interest": "bunga|interest|persentase|percentage",
  "installments": "cicilan|angsuran|installment",
  "debt": "utang|hutang|pinjaman|debt|loan|borrowing",
  "subscriptions": "langganan|subscription|recurring payment",
  "nfc": "nfc|e-money|emoney|flazz|brizzi|tapcash",
  "cards": "kartu kredit|kartu debit|credit card|debit card|prepaid card|kartu bank",
  "transfer": "transfer",
  "wallet": "dompet|wallet",
  "transactions": "transaksi|transaction|pencatatan|record keeping",
  "cashflow": "arus kas|cash flow|cashflow|pemasukan|income|pengeluaran|expense",
  "budget": "anggaran|budget|budgeting|alokasi",
  "saving": "hemat|menabung|tabungan|saving|savings|nabung",
  "investment": "investasi|investment|saham|stock|reksa dana|emas|gold",
  "inflation": "inflasi|inflation",
  "security": "keamanan|security|penipuan|fraud|phishing|scam",
  "app": "moneyflow|fitur aplikasi|app features"
};

export function publicTopic(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw Error('INVALID_INPUT');
  if (typeof body.topic === 'string') {
    return Object.hasOwn(publicTopics,body.topic) ? body.topic : null;
  }
  // Older builds send a question plus account data. Never use their summary or history.
  const q = typeof body.question === 'string' ? body.question.trim().toLowerCase() : '';
  if (!q || q.length > 1000) throw Error('INVALID_INPUT');
  if (/\d|@|\b(saya|aku|gue|gw|pribadi|rekeningku|saldoku|my|mine|password|otp|cvv|cvc|pin)\b/i.test(q)) return null;
  if (!/\b(bagaimana|gimana|cara|tips|strategi|saran|jelaskan|mengapa|kenapa|apakah|rekomendasi|how|why|explain|advice|suggest|should|what|compare)\b|\bapa (itu|bedanya|perbedaan|manfaat|risiko)\b/i.test(q)) return null;
  return Object.entries(aliases).find(([,pattern])=>new RegExp(pattern,'i').test(q))?.[0] ?? null;
}
