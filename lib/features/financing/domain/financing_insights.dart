import '../../../core/formatters.dart';
import 'financing_plan.dart';

String? financingAnswer(String question, List<FinancingPlan>? plans, DateTime now) {
  final q = question.trim().toLowerCase();
  if (!const ['ringkasan cicilan saya','cek cicilan dan paylater','berapa sisa cicilan saya?'].contains(q)) return null;
  if (plans == null) return 'Catatan cicilan belum dapat dimuat. Buka Tagihan & cicilan untuk memeriksa.';
  final active = orderedFinancing(plans).where((p) => !p.complete).toList();
  if (active.isEmpty) return 'Tidak ada cicilan aktif dalam catatan MoneyFlow.';
  final remaining = active.fold<int>(0,(sum,p)=>sum+p.remainingPayment);
  final principal = active.fold<int>(0,(sum,p)=>sum+p.remainingPrincipal);
  final lines = active.take(8).map((p) =>
    '• ${p.name}: ${idr(p.next!.amount)}, ${dateLabel(p.next!.due)}${p.overdue(now) ? ' (lewat tempo)' : ''}').join('\n');
  return 'Catatan cicilan: ${active.length} aktif.\n'
    'Sisa pokok: ${idr(principal)}.\nSisa angsuran: ${idr(remaining)}.\n'
    'Jatuh tempo 30 hari ke depan termasuk yang terlambat: ${idr(dueWithin(active,now,30))}.\n\n'
    'Angsuran berikutnya:\n$lines\n\n'
    'Angka berasal dari jadwal manual dan simulasi kontrak, bukan data akun provider. '
    'Periksa nominal aktual pada tagihan.';
}
