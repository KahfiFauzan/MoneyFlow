import 'package:material_ui/material_ui.dart';
import '../../wallets/domain/card_catalog.dart';
import '../../wallets/presentation/bank_card_preview.dart';
import '../../../shared/moneyflow_language.dart';

/// Display-only illustrations reuse the established MoneyFlow card artwork.
/// They do not represent payment credentials or issuer-issued digital cards.
abstract final class EmoneyCardDesign {
  static const issuers = [
    'Mandiri e-money', 'BCA Flazz', 'BRI Brizzi', 'BNI TapCash', 'JakCard', 'Lainnya',
  ];

  static CardPreset preset(String issuer) => switch (issuer) {
    'Mandiri e-money' => CardCatalog.byId('mandiri-emoney')!,
    'BCA Flazz' => CardCatalog.byId('flazz')!,
    'BRI Brizzi' => CardCatalog.byId('brizzi')!,
    'BNI TapCash' => CardCatalog.byId('tapcash')!,
    'JakCard' => const CardPreset('jakcard','Bank DKI','JakCard','Red',walletType:'E-money'),
    _ => const CardPreset('emoney-other','E-money','Kartu lainnya','Teal',walletType:'E-money'),
  };
}

class EmoneyCardFace extends StatelessWidget {
  const EmoneyCardFace({super.key,required this.issuer,this.name,this.balance,this.catalog=false});
  final String issuer;
  final String? name;
  final int? balance;
  final bool catalog;

  @override
  Widget build(BuildContext context) {
    final design = EmoneyCardDesign.preset(issuer);
    return BankCardPreview(
      name: name ?? (catalog ? tr(context,'Kartu uang elektronik','Stored-value card') : issuer),
      style: design.finish,
      preset: design,
      type: 'E-money',
      balance: balance?.toDouble(),
      compactFace: catalog || balance == null,
    );
  }
}
