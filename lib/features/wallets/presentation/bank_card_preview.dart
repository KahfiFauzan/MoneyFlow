import 'package:flutter/material.dart';
import '../../../core/formatters.dart';
import '../domain/card_catalog.dart';

class BankCardPreview extends StatelessWidget {
  const BankCardPreview({super.key, required this.name, required this.style, this.preset, this.balance});
  final String name, style;
  final CardPreset? preset;
  final double? balance;

  static const colors = <String, Color>{
    'Blue': Color(0xFF174B96), 'Silver': Color(0xFFD4DCE5),
    'Black': Color(0xFF1C2330), 'Gold': Color(0xFFCBA75B),
    'Platinum': Color(0xFFB9C4D1), 'Titanium': Color(0xFF515D70),
    'Navy': Color(0xFF172C49), 'Red': Color(0xFF952D36), 'Green': Color(0xFF28604D),
  };
  @override
  Widget build(BuildContext context) {
    final background = colors[style] ?? colors['Blue']!;
    final light = const ['Silver','Gold','Platinum'].contains(style);
    final foreground = light ? const Color(0xFF172033) : Colors.white;
    return Semantics(label: 'Tampilan kartu pencatatan, ' + name, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 350),
      child: Container(
        height: 170, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: foreground.withValues(alpha: .22))),
        child: DefaultTextStyle(style: TextStyle(color: foreground, fontSize: 13), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(preset?.issuer ?? 'Bank', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
              Icon(Icons.credit_card_outlined, color: foreground, size: 22),
            ]),
            Text(preset?.label ?? 'Kartu rekening', maxLines: 1, overflow: TextOverflow.ellipsis),
            const Spacer(),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (balance != null) FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
              child: Text(idr(balance!), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600)))
            else const Text('Pratinjau desain'),
            const SizedBox(height: 4), Text('Catatan MoneyFlow · ' + style, style: const TextStyle(fontSize: 10)),
          ],
        )),
      ),
    ));
  }
}
