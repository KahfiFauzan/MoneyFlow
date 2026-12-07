import '../../finance/domain/finance_entry.dart';

/// Names are the legacy ledger identity. Never remove those historical rows.
class WalletRemovalCheck {
  const WalletRemovalCheck({required this.balance,required this.linkedSubscriptions});
  final double balance;
  final int linkedSubscriptions;
  bool get allowed=>balance==0&&linkedSubscriptions==0;
  factory WalletRemovalCheck.fromEntries(String name,Iterable<FinanceEntry> entries,int linkedSubscriptions)=>
    WalletRemovalCheck(balance:entries.where((e)=>e.wallet==name).fold<double>(0,(total,e)=>total+e.amount),
      linkedSubscriptions:linkedSubscriptions);
  void requireAllowed(){
    if(!allowed)throw WalletRemovalBlocked(this);
  }
}
class WalletRemovalBlocked implements Exception{
  const WalletRemovalBlocked(this.check);
  final WalletRemovalCheck check;
}
