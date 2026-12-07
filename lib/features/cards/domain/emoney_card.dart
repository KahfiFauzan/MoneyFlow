import 'package:cloud_firestore/cloud_firestore.dart';

class EmoneyCard {
  const EmoneyCard({required this.id, required this.name, required this.issuer,
    required this.balance, this.observedAt, this.fingerprint});
  final String id, name, issuer;
  final int? balance;
  final DateTime? observedAt;
  final String? fingerprint;

  factory EmoneyCard.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final value = data['balance'];
    return EmoneyCard(
      id: doc.id, name: (data['name'] ?? '').toString(),
      issuer: (data['issuer'] ?? 'Lainnya').toString(),
      balance: value is num && value.isFinite && value >= 0 ? value.toInt() : null,
      observedAt: data['observedAt'] is Timestamp
          ? (data['observedAt'] as Timestamp).toDate() : null,
      fingerprint: data['fingerprint'] as String?,
    );
  }
}
