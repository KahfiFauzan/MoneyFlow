import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet {
  const Wallet({required this.id, required this.name, this.type = 'Lainnya', this.cardPreset, this.cardStyle});
  final String id, name, type;
  final String? cardPreset, cardStyle;
  factory Wallet.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Wallet(id: doc.id, name: (data['name'] ?? '').toString(),
        type: (data['type'] ?? 'Lainnya').toString(),
        cardPreset: data['cardPreset'] is String ? data['cardPreset'] as String : null,
        cardStyle: data['cardStyle'] is String ? data['cardStyle'] as String : null);
  }
}
