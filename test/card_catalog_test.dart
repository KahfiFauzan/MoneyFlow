import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/wallets/domain/card_catalog.dart';

void main() {
  test('presets have unique ids, supported types and supported colors', () {
    expect(CardCatalog.presets.map((p) => p.id).toSet().length, CardCatalog.presets.length);
    for (final preset in CardCatalog.presets) {
      expect(CardCatalog.types, contains(preset.walletType));
      expect(CardCatalog.styles, contains(preset.finish));
    }
  });
  test('legacy wallets infer artwork without changing type or name', () {
    expect(CardCatalog.resolve('E-wallet','ShopeePay',null).id,'shopeepay');
    expect(CardCatalog.resolve('Bank','BNI',null).id,'bni');
    expect(CardCatalog.resolve('Bank','Superbank',null).id,'superbank');
    expect(CardCatalog.resolve('Bank','Maybank',null).id,'maybank');
    expect(CardCatalog.byId('maybank')!.finish,'Yellow');
    expect(CardCatalog.resolve('E-wallet','OVO',null).id,'ovo');
    expect(CardCatalog.resolveStyle(CardCatalog.byId('superbank')!, 'superbank', 'Purple'), 'Purple');
    expect(CardCatalog.resolve('Tunai','Tunai',null).id,'cash');
    expect(CardCatalog.resolve('E-money','Flazz',null).id,'flazz');
    expect(CardCatalog.resolve('E-wallet','GoPay','bca-xpresi').id,'gopay');
    expect(CardCatalog.resolveStyle(CardCatalog.byId('gopay')!,null,'Titanium'),'Cyan');
  });
  test('explicit valid old bank preset and custom color remain supported', () {
    final preset = CardCatalog.resolve('Bank','BCA pribadi','bca-xpresi');
    expect(preset.id,'bca-xpresi');
    expect(CardCatalog.resolveStyle(preset,'bca-xpresi','Blue'),'Blue');
  });
  test('issuer-specific variants never mix bank brands',(){
    final bca=CardCatalog.byId('bca-xpresi')!;
    final mandiri=CardCatalog.byId('mandiri-gpn-gold')!;
    expect(CardCatalog.forIssuer('Bank','BCA').map((p)=>p.id),contains('bca-gpn-blue'));
    expect(CardCatalog.forIssuer('Bank','BCA').every((p)=>p.issuer=='BCA'),isTrue);
    expect(CardCatalog.sameIssuer(bca,mandiri),isFalse);
    expect(CardCatalog.forIssuer('Bank','Mandiri').map((p)=>p.id),contains('mandiri-visa-platinum'));
  });

}
