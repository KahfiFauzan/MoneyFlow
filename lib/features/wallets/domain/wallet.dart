import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet {
  const Wallet({required this.id, required this.name, this.type = 'Lainnya'});
  final String id, name, type;
  factory Wallet.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Wallet(id: doc.id, name: (data['name'] ?? '').toString(),
        type: (data['type'] ?? 'Lainnya').toString());
  }
}
