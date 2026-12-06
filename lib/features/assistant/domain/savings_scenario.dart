import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';

/// A scenario, not a promise or an automated budget change.
class SavingsScenario {
  const SavingsScenario(this.category, this.baseline, this.percent);
  final String category;
  final double baseline;
  final int percent;
  double get saving => baseline * percent / 100;
  double get target => baseline - saving;

  static SavingsScenario? fromSummary(FinanceSummary summary, int percent) {
    final top = summary.categories.entries.firstOrNull;
    if (top == null || top.value <= 0 || percent < 5 || percent > 50) return null;
    return SavingsScenario(top.key, top.value, percent);
  }

  static String? answer(String question, FinanceSummary summary) {
    final match = RegExp(r'^simulasi hemat (\d{1,2})% kategori terbesar$', caseSensitive: false)
      .firstMatch(question.trim());
    if (match == null) return null;
    final percent = int.parse(match.group(1)!);
    final scenario = fromSummary(summary, percent);
    if (scenario == null) return 'Simulasi memerlukan pengeluaran tercatat dan persentase 5–50%.';
    return 'Simulasi pengurangan $percent% pada kategori ${scenario.category}.\n\n'
      'Pengeluaran tercatat bulan ini: ${idr(scenario.baseline)}.\n'
      'Target setelah pengurangan: ${idr(scenario.target)}.\n'
      'Potensi selisih: ${idr(scenario.saving)}.\n\n'
      'Ini simulasi berdasarkan pengeluaran yang sudah tercatat, bukan prediksi bulan depan. '
      'Periksa kebutuhan penting sebelum mengurangi pengeluaran. Tidak ada transaksi atau anggaran yang diubah.';
  }
}
