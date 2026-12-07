import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/financing_plan.dart';

/// Separate from the cash ledger: recording an installment here does not
/// duplicate an expense that the user may already have recorded.
class FinancingRepository {
  FinancingRepository(String uid, {FirebaseFirestore? firestore}) :
    _rows = (firestore ?? FirebaseFirestore.instance).collection('users').doc(uid).collection('financing');
  final CollectionReference<Map<String,dynamic>> _rows;

  Stream<List<FinancingPlan>> watch() => _rows.snapshots().map((snapshot) =>
    orderedFinancing(snapshot.docs.map((doc) => FinancingPlan.fromMap(doc.id, doc.data()))));

  Future<void> save(FinancingPlan plan) async {
    plan.validate();
    if (plan.id.isEmpty) {
      await _rows.add({...plan.toMap(), 'createdAt': FieldValue.serverTimestamp()});
      return;
    }
    final ref = _rows.doc(plan.id);
    await _rows.firestore.runTransaction((transaction) async {
      final data = (await transaction.get(ref)).data();
      if (data == null || data['paid'] != 0 || plan.paid != 0) {
        throw StateError('Rencana yang sudah dibayar tidak dapat diubah.');
      }
      transaction.update(ref, {...plan.toMap(), 'updatedAt': FieldValue.serverTimestamp()});
    });
  }

  Future<void> confirmPaid(FinancingPlan expected) async {
    final ref = _rows.doc(expected.id);
    await _rows.firestore.runTransaction((transaction) async {
      final data = (await transaction.get(ref)).data();
      if (data == null) throw StateError('Cicilan tidak ditemukan.');
      final current = FinancingPlan.fromMap(ref.id, data);
      if (current.complete || current.paid != expected.paid ||
          current.next!.due != expected.next?.due || current.next!.amount != expected.next?.amount) {
        throw StateError('Jadwal sudah berubah. Muat ulang daftar.');
      }
      transaction.update(ref, {
        'paid': current.paid + 1, 'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> remove(FinancingPlan expected) async {
    final ref = _rows.doc(expected.id);
    await _rows.firestore.runTransaction((transaction) async {
      final data = (await transaction.get(ref)).data();
      if (data == null || data['paid'] != expected.paid) throw StateError('Data sudah berubah.');
      transaction.delete(ref);
    });
  }
}
