import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/subscription.dart';

class SubscriptionRepository {
  SubscriptionRepository(String uid, {FirebaseFirestore? firestore})
      : _user = (firestore ?? FirebaseFirestore.instance).collection('users').doc(uid);

  final DocumentReference<Map<String, dynamic>> _user;
  CollectionReference<Map<String, dynamic>> get _rows => _user.collection('subscriptions');

  Subscription _decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) throw StateError('Langganan tidak ditemukan.');
    final due = DateTime.parse(data['due'] as String);
    final row = Subscription(
      id: doc.id, name: data['name'] as String, service: data['service'] as String,
      amount: (data['amount'] as num).toInt(), wallet: data['wallet'] as String,
      cycle: BillingCycle.values.byName(data['cycle'] as String),
      due: calendarDay(due), anchorDay: (data['anchorDay'] as num).toInt(),
      active: data['active'] == true,
      lastPaidAt: data['lastPaidAt'] is Timestamp?(data['lastPaidAt'] as Timestamp).toDate():null,
    );
    row.validate();
    return row;
  }

  Map<String, dynamic> _encode(Subscription row) => {
    'name': row.name.trim(), 'service': row.service, 'amount': row.amount,
    'wallet': row.wallet, 'cycle': row.cycle.name, 'due': billingDateKey(row.due),
    'anchorDay': row.anchorDay, 'active': row.active,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Stream<List<Subscription>> watch() => _rows.snapshots().map(
    (snapshot) => orderedSubscriptions(snapshot.docs.map(_decode)),
  );

  Future<void> save(Subscription row) async {
    row.validate();
    if (row.id.isEmpty) {
      await _rows.add({..._encode(row), 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _rows.doc(row.id).update(_encode(row));
    }
  }

  Future<void> setActive(Subscription row, bool active) =>
      _rows.doc(row.id).update({'active': active, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> delete(Subscription row) => _rows.doc(row.id).delete();

  Future<void> confirmPayment(Subscription expected) async {
    // One ledger entry per scheduled occurrence. Firestore retries transactions
    // and detects concurrent changes to the subscription document.
    final subRef = _rows.doc(expected.id);
    final occurrence = billingDateKey(expected.due);
    final ledgerRef = _user.collection('transactions').doc('sub_${expected.id}_$occurrence');
    await _user.firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(subRef);
      final row = _decode(snapshot);
      final previous = await transaction.get(ledgerRef);
      if (!row.active || billingDateKey(row.due) != occurrence ||
          row.amount != expected.amount || row.wallet != expected.wallet ||
          row.name != expected.name || row.cycle != expected.cycle ||
          row.anchorDay != expected.anchorDay || previous.exists) {
        throw StateError('Jadwal telah berubah atau pembayaran sudah dicatat. Muat ulang daftar.');
      }
      final next = nextBillingDate(row.due, row.cycle, row.anchorDay);
      transaction.set(ledgerRef, {
        'title': row.name, 'amount': -row.amount, 'category': 'Tagihan',
        'wallet': row.wallet, 'date': Timestamp.now(), 'subscriptionId': row.id,
        'scheduledDue': occurrence, 'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.update(subRef, {
        'due': billingDateKey(next), 'lastPaidAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
