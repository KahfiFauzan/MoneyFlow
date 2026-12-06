import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/emoney_card.dart';

class CardRepository {
  CardRepository(String uid, {FirebaseFirestore? firestore})
      : _cards = (firestore ?? FirebaseFirestore.instance)
            .collection('users').doc(uid).collection('emoneyCards');
  final CollectionReference<Map<String, dynamic>> _cards;
  Stream<List<EmoneyCard>> watchCards() =>
      _cards.snapshots().map((s) => s.docs.map(EmoneyCard.fromDoc).toList());

  Future<void> save({String? id, required String name, required String issuer,
      int? balance, String? fingerprint, bool balanceChanged = true}) async {
    if (name.trim().isEmpty || name.length > 40 || issuer.isEmpty ||
        (balance != null && (balance < 0 || balance > 999999999999))) {
      throw ArgumentError('Periksa informasi kartu.');
    }
    if (fingerprint != null && !RegExp(r'^[a-f0-9]{64}$').hasMatch(fingerprint)) {
      throw ArgumentError('Identitas tag tidak valid.');
    }
    if (fingerprint != null) {
      final matching = await _cards.where('fingerprint', isEqualTo: fingerprint).get();
      if (matching.docs.any((d) => d.id != id)) throw StateError('Tag sudah terhubung ke kartu lain.');
    }
    final data = <String, dynamic>{
      'name': name.trim(), 'issuer': issuer,
      'fingerprint': fingerprint, 'updatedAt': FieldValue.serverTimestamp(),
      if (balanceChanged || id == null) ...{
        'balance': balance,
        'observedAt': balance == null ? null : FieldValue.serverTimestamp(),
      },
    };
    if (id == null) {
      await _cards.add({...data, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _cards.doc(id).update(data);
    }
  }
  Future<void> delete(String id) => _cards.doc(id).delete();
}
