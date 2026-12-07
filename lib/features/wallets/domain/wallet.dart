import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet {
  const Wallet({required this.id, required this.name, this.type = 'Lainnya', this.cardPreset, this.cardStyle, this.archived = false});
  final String id, name, type;
  final String? cardPreset, cardStyle;
  final bool archived;
  Wallet withArchived(bool value)=>Wallet(id:id,name:name,type:type,cardPreset:cardPreset,cardStyle:cardStyle,archived:value);
  factory Wallet.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Wallet(id: doc.id, name: (data['name'] ?? '').toString(),
        type: (data['type'] ?? 'Lainnya').toString(),
        archived: data['archived'] == true,
        cardPreset: data['cardPreset'] is String ? data['cardPreset'] as String : null,
        cardStyle: data['cardStyle'] is String ? data['cardStyle'] as String : null);
  }
}
