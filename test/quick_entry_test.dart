import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/finance/domain/finance_entry.dart';
import 'package:moneyflow/features/finance/domain/quick_entry.dart';

void main() {
  test('calculator supports arithmetic precedence and rounds once', () {
    expect(calculateRupiah('25000+15000'),40000);
    expect(calculateRupiah('25000+5000×2'),35000);
    expect(calculateRupiah('100÷3×3'),100);
    expect(calculateRupiah('100÷3'),33);
    expect(calculateRupiah('5000−2000'),3000);
  });
  test('calculator rejects incomplete, unsafe, zero and excessive expressions', () {
    for (final input in ['', '0', '5÷0', '9−10', '1+', '1+2*', '1e3',
      '999999999999+1','1234567890123','2;3','1÷100']) {
      expect(calculateRupiah(input),isNull,reason:input);
    }
  });
  test('recent categories are deduplicated, wallet first, filtered by type and date', () {
    final now = DateTime(2026,12,6);
    FinanceEntry row(String name, double amount, String wallet, int day, {String? transfer}) =>
      FinanceEntry(id:'$name-$day',title:name,category:name,amount:amount,
        wallet:wallet,date:DateTime(2026,12,day),transferId:transfer);
    final entries = [
      row('Makanan',-10000,'BCA',5), row('Transportasi',-20000,'BCA',4),
      row('Makanan',-5000,'BCA',3), row('Belanja',-10000,'GoPay',6),
      row('Gaji',100000,'BCA',6), row('Masa depan',-10000,'BCA',7),
      row('Transfer',-20000,'BCA',6,transfer:'pair'),
    ];
    expect(recentCategories(entries,EntryMode.expense,wallet:'BCA',now:now),
      ['Makanan','Transportasi','Belanja']);
    expect(recentCategories(entries,EntryMode.income,wallet:'BCA',now:now),['Gaji']);
    expect(recentCategories(entries,EntryMode.transfer,wallet:'BCA',now:now),isEmpty);
    expect(recentCategories([],EntryMode.expense,wallet:'BCA',now:now),isEmpty);
  });
}
