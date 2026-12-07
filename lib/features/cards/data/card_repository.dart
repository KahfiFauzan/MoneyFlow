import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/emoney_card.dart';
import 'nfc_service.dart';

class CardRepository {
  CardRepository(String uid, {FirebaseFirestore? firestore})
      : _cards = (firestore ?? FirebaseFirestore.instance)
            .collection('users').doc(uid).collection('emoneyCards');
  final CollectionReference<Map<String, dynamic>> _cards;
  Stream<List<EmoneyCard>> watchCards() =>
      _cards.snapshots().map((s) => s.docs.map(EmoneyCard.fromDoc).toList());

  /// Read-only lookup. An offline/failed query is not treated as an absent card.
  Future<EmoneyCard?> findLinkedCard(String fingerprint) async {
    if (!RegExp(r'^[a-f0-9]{64}
      int? balance, String? fingerprint, bool balanceChanged = true}) async {
    if (name.trim().isEmpty || name.length > 40 || issuer.isEmpty ||
        (balance != null && (balance < 0 || balance > 999999999999))) {
      throw ArgumentError('Periksa informasi kartu.');
    }
    if (fingerprint != null && !RegExp(r'^[a-f0-9]{64}$').hasMatch(fingerprint)) {
      throw ArgumentError('Identitas tag tidak valid.');
    }
    if (fingerprint != null) {
      final matching = await findLinkedCard(fingerprint);
      if (matching != null && matching.id != id) {
        throw StateError('Tag sudah terhubung ke kartu lain.');
      }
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
).hasMatch(fingerprint)) {
      throw ArgumentError('Identitas tag tidak valid.');
    }
    final result = await _cards.where('fingerprint', isEqualTo: fingerprint)
        .limit(2).get(const GetOptions(source: Source.server));
    if (result.docs.length > 1) {
      throw StateError('Lebih dari satu catatan tertaut ke tag ini.');
    }
    return result.docs.isEmpty ? null : EmoneyCard.fromDoc(result.docs.first);
  }

  /// Update the saved snapshot only, never a payment, transfer or on-card value.
  /// A changed record must be reviewed again rather than silently overwritten.
  Future<void> refreshNfcBalance({required EmoneyCard card, required NfcBalanceReading reading}) async {
    if (card.issuer != reading.issuer ||
        !NfcService.balanceIssuers.contains(reading.issuer) ||
        !RegExp(r'^[a-f0-9]{64}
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
).hasMatch(reading.fingerprint) ||
        reading.balance < 0 || reading.balance > 2000000 ||
        (card.fingerprint != null && card.fingerprint != reading.fingerprint)) {
      throw ArgumentError('Hasil pembacaan tidak cocok dengan kartu.');
    }
    final linked = await findLinkedCard(reading.fingerprint);
    if (linked != null && linked.id != card.id) {
      throw StateError('Tag sudah terhubung ke kartu lain.');
    }
    final ref = _cards.doc(card.id);
    await _cards.firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (!snapshot.exists || data == null ||
          data['issuer'] != card.issuer || data['fingerprint'] != card.fingerprint ||
          data['balance'] != card.balance) {
        throw StateError('Catatan kartu berubah. Buka kembali dan periksa saldo.');
      }
      final observed = data['observedAt'];
      if ((observed is Timestamp ? observed.toDate() : null) != card.observedAt) {
        throw StateError('Catatan saldo sudah diperbarui. Pindai ulang.');
      }
      transaction.update(ref, {
        'balance': reading.balance,
        'fingerprint': reading.fingerprint,
        'observedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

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
