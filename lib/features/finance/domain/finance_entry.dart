import 'package:cloud_firestore/cloud_firestore.dart';

class FinanceEntry {
  const FinanceEntry({
    required this.id, required this.title, required this.amount,
    required this.category, required this.wallet, required this.date,
    this.transferId, this.peerId,
  });
  final String id, title, category, wallet;
  final double amount;
  final DateTime date;
  final String? transferId, peerId;
  bool get isTransfer => transferId != null && transferId!.isNotEmpty;
  bool get isIncome => !isTransfer && amount > 0;
  bool get isExpense => !isTransfer && amount < 0;

  factory FinanceEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    final value = m['amount'];
    return FinanceEntry(
      id: doc.id, title: (m['title'] ?? '').toString(),
      amount: value is num && value.isFinite ? value.toDouble() : 0,
      category: (m['category'] ?? 'Lainnya').toString(),
      wallet: (m['wallet'] ?? '').toString(),
      date: m['date'] is Timestamp ? (m['date'] as Timestamp).toDate() : DateTime.fromMillisecondsSinceEpoch(0),
      transferId: m['transferId'] is String ? m['transferId'] as String : null,
      peerId: m['peerId'] is String ? m['peerId'] as String : null,
    );
  }
}
