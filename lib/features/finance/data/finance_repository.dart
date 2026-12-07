import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/finance_entry.dart';
import '../../wallets/domain/wallet.dart';
import '../../wallets/domain/wallet_removal.dart';
import '../../wallets/domain/card_catalog.dart';
import '../../../core/formatters.dart';

class FinanceRepository {
  FinanceRepository(String uid, {FirebaseFirestore? firestore})
      : _user = (firestore ?? FirebaseFirestore.instance).collection('users').doc(uid);
  final DocumentReference<Map<String, dynamic>> _user;
  CollectionReference<Map<String, dynamic>> get _transactions => _user.collection('transactions');
  CollectionReference<Map<String, dynamic>> get _wallets => _user.collection('wallets');

  Stream<List<FinanceEntry>> watchEntries() => _transactions.snapshots()
      .map((s) => s.docs.map(FinanceEntry.fromDoc).toList());
  Stream<List<Wallet>> watchWallets({bool includeArchived=false}) => _wallets.snapshots().map((s) {
    final byName = <String, Wallet>{};
    for (final doc in s.docs) {
      final wallet = Wallet.fromDoc(doc);
      if(wallet.name.isEmpty||(!includeArchived&&wallet.archived))continue;
      final previous=byName[wallet.name];
      if(previous==null||(previous.archived&&!wallet.archived))byName[wallet.name]=wallet;
    }
    return byName.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  });
  Future<void> addWallet(String name, String type, {String? cardPreset, String? cardStyle}) async {
    final clean = name.trim();
    if (clean.isEmpty || clean.length > 32) throw ArgumentError('Nama dompet tidak valid.');
    final existing = await _wallets.get();
    if (existing.docs.any((d) => (d.data()['name'] ?? '').toString().toLowerCase() == clean.toLowerCase())) {
      throw StateError('Nama dompet sudah digunakan.');
    }
    validateCardStyle(type, cardPreset, cardStyle);
    await _wallets.add({'name': clean, 'type': type,
      'cardPreset': ?cardPreset,
      'cardStyle': ?cardStyle,
      'createdAt': FieldValue.serverTimestamp()});
  }

  /// Hide the card, not its financial history. Require fresh server data;
  /// never delete a transfer peer or rewrite the user's recorded balance.
  Future<void> archiveWallet(Wallet wallet) async {
    const server=GetOptions(source:Source.server);
    final ref=_wallets.doc(wallet.id);
    final current=await ref.get(server);
    final data=current.data();
    if(data==null||data['name']!=wallet.name)throw StateError('Dompet telah berubah.');
    if(data['archived']==true)return;
    final sameName=await _wallets.where('name',isEqualTo:wallet.name).get(server);
    if(sameName.docs.length!=1)throw StateError('Nama dompet ganda. Periksa rekening terlebih dahulu.');
    final entries=await _transactions.where('wallet',isEqualTo:wallet.name).get(server);
    final linked=await _user.collection('subscriptions').where('wallet',isEqualTo:wallet.name).get(server);
    final check=WalletRemovalCheck.fromEntries(wallet.name,entries.docs.map(FinanceEntry.fromDoc),linked.docs.length);
    check.requireAllowed();
    await _user.firestore.runTransaction((tx)async{
      final latest=await tx.get(ref);
      final value=latest.data();
      if(value==null||value['name']!=wallet.name||value['updatedAt']!=data['updatedAt']){
        throw StateError('Dompet telah berubah. Coba lagi.');
      }
      tx.update(ref,{'archived':true,'archivedAt':FieldValue.serverTimestamp(),'updatedAt':FieldValue.serverTimestamp()});
    });
  }

  Future<void> restoreWallet(Wallet wallet)async{
    final ref=_wallets.doc(wallet.id);
    await _user.firestore.runTransaction((tx)async{
      final doc=await tx.get(ref);
      if(doc.data()?['name']!=wallet.name)throw StateError('Dompet tidak ditemukan.');
      tx.update(ref,{'archived':false,'archivedAt':FieldValue.delete(),'updatedAt':FieldValue.serverTimestamp()});
    });
  }

  Future<void> deleteArchivedWallet(Wallet wallet)async{
    const server=GetOptions(source:Source.server);
    final ref=_wallets.doc(wallet.id);
    final current=await ref.get(server);
    final data=current.data();
    if(data==null||data['archived']!=true||data['name']!=wallet.name){
      throw StateError('Hanya dompet di arsip yang dapat dihapus permanen.');
    }
    final duplicates=await _wallets.where('name',isEqualTo:wallet.name).get(server);
    if(duplicates.docs.length!=1)throw StateError('Nama dompet ganda.');
    final entries=await _transactions.where('wallet',isEqualTo:wallet.name).limit(1).get(server);
    final linked=await _user.collection('subscriptions').where('wallet',isEqualTo:wallet.name).limit(1).get(server);
    WalletRemovalCheck.fromEntries(wallet.name,entries.docs.map(FinanceEntry.fromDoc),linked.docs.length).requirePermanentDeletion();
    await _user.firestore.runTransaction((tx)async{
      final latest=await tx.get(ref);
      final value=latest.data();
      if(value==null||value['archived']!=true||value['name']!=wallet.name||value['updatedAt']!=data['updatedAt']){
        throw StateError('Dompet telah berubah.');
      }
      tx.delete(ref);
    });
  }

  void validateCardStyle(String type, String? preset, String? style) {
    final normalizedType = CardCatalog.types.contains(type) ? type : 'Lainnya';
    if ((preset != null && CardCatalog.byId(preset)?.walletType != normalizedType) ||
        (style != null && !CardCatalog.styles.contains(style))) {
      throw ArgumentError('Pilihan desain dompet tidak valid.');
    }
  }

  Future<void> updateWalletCard(Wallet wallet, String preset, String style) async {
    validateCardStyle(wallet.type, preset, style);
    // Names and wallet types identify legacy accounts. Change appearance only.
    await _wallets.doc(wallet.id).update({'cardPreset': preset,
      'cardStyle': style, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> saveEntry({
    String? id, required String title, required int amount, required String category,
    required String wallet, required DateTime date,
  }) async {
    if (title.trim().isEmpty || title.length > 120 || amount == 0 ||
        amount.abs() > 999999999999 || wallet.isEmpty || category.isEmpty) {
      throw ArgumentError('Periksa judul, nominal, kategori, dan dompet.');
    }
    final data = <String, dynamic>{
      'title': title.trim(), 'amount': amount, 'category': category, 'wallet': wallet,
      'date': Timestamp.fromDate(date), 'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      await _transactions.add({...data, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _transactions.doc(id).update(data);
    }
  }

  Future<void> transfer({required String from, required String to, required int amount, DateTime? date}) async {
    if (from == to || from.isEmpty || to.isEmpty || amount <= 0 || amount > 999999999999) {
      throw ArgumentError('Transfer tidak valid.');
    }
    final debit = _transactions.doc();
    final credit = _transactions.doc();
    final common = <String, dynamic>{
      'category': 'Transfer', 'transferId': debit.id,
      'date': Timestamp.fromDate(date ?? DateTime.now()), 'createdAt': FieldValue.serverTimestamp(),
    };
    final batch = _user.firestore.batch();
    batch.set(debit, {...common, 'title': 'Transfer ke $to',
      'wallet': from, 'amount': -amount, 'peerId': credit.id});
    batch.set(credit, {...common, 'title': 'Transfer dari $from',
      'wallet': to, 'amount': amount, 'peerId': debit.id});
    await batch.commit();
  }

  Future<void> deleteEntry(FinanceEntry entry) async {
    if (!entry.isTransfer) return _transactions.doc(entry.id).delete();
    final peerId = entry.peerId;
    if (peerId == null || peerId == entry.id) throw StateError('Pasangan transfer tidak valid.');
    final peer = await _transactions.doc(peerId).get();
    if (peer.data()?['transferId'] != entry.transferId || peer.data()?['peerId'] != entry.id) {
      throw StateError('Pasangan transfer tidak ditemukan.');
    }
    final batch = _user.firestore.batch();
    batch.delete(_transactions.doc(entry.id));
    batch.delete(peer.reference);
    await batch.commit();
  }

  Stream<int?> watchBudget(DateTime month) =>
      _user.collection('budgets').doc(monthKey(month)).snapshots().map((d) {
        final value = d.data()?['amount'];
        return value is num && value.isFinite && value > 0 ? value.toInt() : null;
      });
  Future<void> setBudget(DateTime month, int amount) async {
    if (amount < 0 || amount > 999999999999) throw ArgumentError('Anggaran tidak valid.');
    final doc = _user.collection('budgets').doc(monthKey(month));
    if (amount == 0) { await doc.delete(); return; }
    await doc.set({'amount': amount, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
