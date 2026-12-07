import '../../finance/domain/finance_entry.dart';

/// Names are the legacy ledger identity. Never remove those historical rows.
class WalletRemovalCheck {
  const WalletRemovalCheck({required this.balance,required this.linkedSubscriptions,this.historyCount=0});
  final double balance;
  final int linkedSubscriptions,historyCount;
  bool get canDeletePermanently=>allowed&&historyCount==0;
  bool get allowed=>balance==0&&linkedSubscriptions==0;
  factory WalletRemovalCheck.fromEntries(String name,Iterable<FinanceEntry> entries,int linkedSubscriptions){
    final history=entries.where((e)=>e.wallet==name).toList();
    return WalletRemovalCheck(balance:history.fold<double>(0,(total,e)=>total+e.amount),
      linkedSubscriptions:linkedSubscriptions,historyCount:history.length);
  }
  void requirePermanentDeletion(){
    if(!canDeletePermanently)throw WalletRemovalBlocked(this);
  }
  void requireAllowed(){
    if(!allowed)throw WalletRemovalBlocked(this);
  }
}
class WalletRemovalBlocked implements Exception{
  const WalletRemovalBlocked(this.check);
  final WalletRemovalCheck check;
}
