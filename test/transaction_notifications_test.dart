import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/finance/data/transaction_notifications.dart';

void main(){
  test('transaction notifications distinguish every saved record and both languages',(){
    final id=RecordedNotice.values.map((v)=>TransactionNotifications.message(v,false).$1).toSet();
    expect(id.length,RecordedNotice.values.length);
    expect(TransactionNotifications.message(RecordedNotice.transfer,false).$1,'Transfer tercatat');
    expect(TransactionNotifications.message(RecordedNotice.subscription,true).$1,'Subscription payment recorded');
    for(final kind in RecordedNotice.values){
      for(final language in [true,false]){
        final message=TransactionNotifications.message(kind,language);
        expect(message.$1,isNotEmpty);
        expect(message.$2,isNotEmpty);
        expect(message.$2, isNot(contains('Rp ')));
      }
    }
  });
}
