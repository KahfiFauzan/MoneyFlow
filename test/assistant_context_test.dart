import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/assistant/domain/assistant_context.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/finance_summary.dart';
import 'package:moneyflow/features/subscriptions/domain/subscription.dart';
import 'package:moneyflow/features/wallets/domain/wallet.dart';

void main() {
  final now = DateTime(2026, 12, 6);
  final summary = FinanceSummary([
    FinanceEntry(id: 'one', title: 'Saldo awal', amount: 200000,
      category: 'Lainnya', wallet: 'BCA', date: now),
  ], now: now);
  final wallets = [const Wallet(id: 'bca', name: 'BCA', type: 'Bank')];

  test('wallet lookup uses the ledger and does not claim bank access', () {
    final result = AssistantContext(summary: summary, wallets: wallets).answer('Berapa saldo BCA?');
    expect(result, contains('BCA: Rp 200.000'));
    expect(result, contains('bukan saldo rekening bank'));
  });

  test('subscription summary excludes paused rows and includes overdue rows', () {
    Subscription row(String id, int amount, bool active, int day) =>
      Subscription(id: id, name: id, service: 'custom', amount: amount, wallet: 'BCA',
        cycle: BillingCycle.monthly, due: DateTime(2026, 12, day), anchorDay: day, active: active);
    final result = AssistantContext(summary: summary, wallets: wallets, subscriptions: [
      row('YouTube', 69000, true, 5),
      row('Spotify', 55000, true, 12),
      row('Paused', 999000, false, 7),
    ]).answer('Tagihan apa yang jatuh tempo?');
    expect(result, contains('Rp 124.000'));
    expect(result, contains('2 tagihan'));
    expect(result, isNot(contains('Paused')));
  });

  test('unavailable subscriptions are not treated as an empty list', () {
    expect(AssistantContext(summary: summary, wallets: wallets).answer('Jadwal langganan'),
      contains('belum dapat dimuat'));
  });
}
