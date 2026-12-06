import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../domain/card_catalog.dart';
import 'card_artwork.dart';

class BankCardPreview extends StatelessWidget {
  const BankCardPreview({super.key, required this.name, required this.style,
    this.preset, this.balance, this.type = 'Bank', this.hideBalance = false, this.compactFace = false});
  final String name, style, type;
  final bool hideBalance, compactFace;
  final CardPreset? preset;
  final double? balance;

  static const colors = <String, Color>{
    'Blue': Color(0xFF1858A0), 'Silver': Color(0xFFD4DCE5),
    'Black': Color(0xFF202633), 'Gold': Color(0xFFDFC58C),
    'Platinum': Color(0xFFBBC6D1), 'Titanium': Color(0xFF505C6B),
    'Navy': Color(0xFF182D50), 'Red': Color(0xFFAD253A), 'Green': Color(0xFF28604D),
    'Orange': Color(0xFFC74918), 'Cyan': Color(0xFF006B8D),
    'Purple': Color(0xFF58328F), 'Teal': Color(0xFF006D68),
    'Emerald': Color(0xFF245C43), 'Cream': Color(0xFFF1E5CC), 'Indigo': Color(0xFF293D91),
  };

  @override
  Widget build(BuildContext context) {
    final card = preset ?? CardCatalog.resolve(type, name, null);
    final background = colors[style] ?? colors[card.finish] ?? colors['Navy']!;
    final light = const ['Silver', 'Gold', 'Platinum', 'Cream'].contains(style);
    final foreground = light ? const Color(0xFF172033) : Colors.white;
    final kind = switch (card.walletType) {
      'Bank' => card.id == 'bri-tokopedia' ? 'KREDIT' : 'BANK',
      'E-wallet' => 'DIGITAL', 'E-money' => 'E-MONEY', 'Tunai' => 'CASH', _ => 'MANUAL',
    };
    return Semantics(label: 'Ilustrasi ${card.issuer} ${card.label}', child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AspectRatio(aspectRatio: 1.586, child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(color: background, child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: CardArtwork(
            issuer: card.issuer, preset: card.id, ink: foreground.withValues(alpha: .22), light: light))),
          Positioned.fill(child: FittedBox(fit: BoxFit.contain, child: SizedBox(width: 320, height: 202,
            child: Padding(padding: const EdgeInsets.fromLTRB(18, 17, 18, 15),
              child: DefaultTextStyle(style: TextStyle(color: foreground, fontSize: 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(card.issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, letterSpacing: -.9))),
                    Text(kind, style: TextStyle(fontSize: 9, letterSpacing: 1.2,
                      color: foreground.withValues(alpha: .9))),
                  ]),
                  const SizedBox(height: 5),
                  Text(card.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: foreground.withValues(alpha: .92))),
                  const Spacer(),
                  if (!compactFace && balance != null) ...[
                    Text('Saldo tercatat', style: TextStyle(fontSize: 11, color: foreground.withValues(alpha: .85))),
                    const SizedBox(height: 4),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                      child: Text(hideBalance ? '••••••••' : idr(balance!), style: const TextStyle(
                        fontSize: 27, fontWeight: FontWeight.w600, letterSpacing: -.7,
                        fontFeatures: [ui.FontFeature.tabularFigures()]))),
                  ] else
                    Text(style.toUpperCase(), style: TextStyle(fontSize: 11, letterSpacing: 2,
                      fontWeight: FontWeight.w600, color: foreground.withValues(alpha: .85))),
                  const SizedBox(height: 11),
                  Row(children: [
                    Expanded(child: Text(name.toLowerCase() == card.issuer.toLowerCase() ? 'Dompet pencatatan' : name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11))),
                    Text('moneyflow.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: foreground.withValues(alpha: .9))),
                  ]),
                ]),
              ),
            ),
          ))),
        ])),
      )),
    ));
  }
}
