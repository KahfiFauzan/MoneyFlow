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
    'Blue': Color(0xFF244C92), 'Silver': Color(0xFFD4DCE5),
    'Black': Color(0xFF222731), 'Gold': Color(0xFFDFC58C),
    'Platinum': Color(0xFFBBC6D1), 'Titanium': Color(0xFF505C6B),
    'Navy': Color(0xFF182D50), 'Red': Color(0xFF952D36), 'Green': Color(0xFF28604D),
  };

  @override
  Widget build(BuildContext context) {
    final background = colors[style] ?? colors['Blue']!;
    final light = const ['Silver', 'Gold', 'Platinum'].contains(style);
    final foreground = light ? const Color(0xFF172033) : Colors.white;
    final issuer = preset?.issuer ?? (type == 'Bank' ? name : type);
    final sub = preset?.label ?? (type == 'Bank' ? 'Rekening bank' : name);
    return Semantics(label: 'Kartu pencatatan $name', child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AspectRatio(aspectRatio: 1.586, child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: ColoredBox(color: background, child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: CardArtwork(
            issuer: issuer, preset: preset?.id, ink: foreground.withValues(alpha: .14), light: light))),
          Positioned.fill(child: LayoutBuilder(builder: (context, _) {
            return Padding(padding: const EdgeInsets.all(14),
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topLeft,
                child: SizedBox(width: 290, height: 154,
                  child: DefaultTextStyle(style: TextStyle(color: foreground, fontSize: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, letterSpacing: -.8))),
                        Text(type == 'Bank' ? 'DEBIT' : type.toUpperCase(), style: TextStyle(
                          fontSize: 9, letterSpacing: 1, color: foreground.withValues(alpha: .85))),
                      ]),
                      const SizedBox(height: 2),
                      if (!compactFace) Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: foreground.withValues(alpha: .88))),
                      const Spacer(),
                      if (compactFace) ...[
                        Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.5)),
                        const SizedBox(height: 8),
                        Text(style.toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 2,
                          color: foreground.withValues(alpha: .82))),
                      ] else ...[
                      Text(balance == null ? 'Pratinjau desain' : 'Saldo tercatat',
                        style: TextStyle(fontSize: 11, color: foreground.withValues(alpha: .85))),
                      const SizedBox(height: 4),
                      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                        child: Text(hideBalance ? '••••••••' : balance == null ? name : idr(balance!),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -.8,
                            fontFeatures: [ui.FontFeature.tabularFigures()]))),
                      ],
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: Text(compactFace && name == issuer ? 'Dompet pencatatan' : name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500))),
                        Text('moneyflow.', style: TextStyle(fontSize: 10, color: foreground.withValues(alpha: .8))),
                      ]),
                    ]),
                  ),
                ),
              ),
            );
          })),
        ])),
      )),
    ));
  }
}
