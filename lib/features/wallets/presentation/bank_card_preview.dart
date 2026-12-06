import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../domain/card_catalog.dart';

class BankCardPreview extends StatelessWidget {
  const BankCardPreview({super.key, required this.name, required this.style, this.preset, this.balance, this.type = 'Bank', this.hideBalance = false});
  final String name, style, type;
  final bool hideBalance;
  final CardPreset? preset;
  final double? balance;
  static const colors = <String, Color>{
    'Blue': Color(0xFF1C4582), 'Silver': Color(0xFFD4DCE5),
    'Black': Color(0xFF202631), 'Gold': Color(0xFFCEB17A),
    'Platinum': Color(0xFFBBC6D1), 'Titanium': Color(0xFF4F5C6D),
    'Navy': Color(0xFF172C49), 'Red': Color(0xFF952D36), 'Green': Color(0xFF28604D),
  };
  @override
  Widget build(BuildContext context) {
    final background = preset?.id == 'bca-xpresi' && style == 'Blue' ? const Color(0xFF28438C) : colors[style] ?? colors['Blue']!;
    final light = const ['Silver','Gold','Platinum'].contains(style);
    final foreground = light ? const Color(0xFF172033) : Colors.white;
    final issuer = preset?.issuer ?? (type == 'Bank' ? name : type);
    return Semantics(label: 'Kartu pencatatan $name', child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: AspectRatio(aspectRatio: 1.586, child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(color: background, child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _CardPattern(
            issuer: issuer, preset: preset?.id, ink: foreground.withValues(alpha: .12)))),
          Padding(padding: const EdgeInsets.all(16), child: DefaultTextStyle(
            style: TextStyle(color: foreground, fontSize: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -.5))),
                Text(style,style:TextStyle(color:foreground.withValues(alpha:.85),fontSize:10)),
              ]),
              const SizedBox(height: 3),
              Text(preset?.label ?? 'Dompet pencatatan',maxLines:1,overflow:TextOverflow.ellipsis),
              const Spacer(),
              Text(balance == null ? 'Pratinjau' : 'Saldo tercatat',
                style: TextStyle(fontSize: 10, color: foreground.withValues(alpha: .85))),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Text(hideBalance ? '••••••••' : balance == null ? name : idr(balance!),
                  style: const TextStyle(fontSize: 23,fontWeight:FontWeight.w600,letterSpacing:-.4))),
              const SizedBox(height: 5),
              Row(children: [
                Expanded(child: Text(name,maxLines:1,overflow:TextOverflow.ellipsis)),
                Text('MoneyFlow',style:TextStyle(fontSize:10,color:foreground.withValues(alpha:.85))),
              ]),
            ]),
          )),
        ])),
      )),
    ));
  }
}

class _CardPattern extends CustomPainter {
  const _CardPattern({required this.issuer, required this.preset, required this.ink});
  final String? preset;
  final String issuer;
  final Color ink;
  @override
  void paint(Canvas canvas,Size size) {
    final p=Paint()..color=ink..style=PaintingStyle.stroke..strokeWidth=1.2;
    final w=size.width,h=size.height;
    if (preset == 'bca-xpresi') {
      final accent = Paint()..color = const Color(0xFF9DBFF4).withValues(alpha: .48);
      final stripe = Path()..moveTo(w*.58,0)..lineTo(w*.82,0)..lineTo(w*.52,h)..lineTo(w*.29,h)..close();
      canvas.drawPath(stripe,accent);
      final second = Path()..moveTo(w*.92,0)..lineTo(w,0)..lineTo(w,h*.38)..lineTo(w*.72,h)..lineTo(w*.60,h)..close();
      canvas.drawPath(second,Paint()..color=const Color(0xFFE1C67E).withValues(alpha:.72));
    } else if (preset == 'bri-tokopedia') {
      final strokes = Paint()..color=const Color(0xFF9CB9E9).withValues(alpha:.26)..strokeWidth=3..strokeCap=StrokeCap.round;
      for (var i=0;i<4;i++) {
        for (var j=0;j<4;j++) {
          final x=w*.60+i*w*.095, y=h*.14+j*h*.20;
          canvas.drawLine(Offset(x,y),Offset(x+w*.045,y),strokes);
          if ((i+j).isEven) canvas.drawLine(Offset(x+w*.045,y),Offset(x+w*.045,y+h*.08),strokes);
        }
      }
    } else if (preset == 'blu') {
      for (var i=0;i<4;i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.56+i*12,h*.16+i*12,w*.53,h*.7),const Radius.circular(24)),p);
      }
    } else if(issuer=='Mandiri'){
      for(var i=0;i<4;i++){
        final offset=i*14.0;
        final path=Path()..moveTo(w*.52+offset,-12)..cubicTo(w*.82+offset,h*.16,w*.62+offset,h*.78,w+offset,h*.92);
        canvas.drawPath(path,p);
      }
    } else if(issuer=='BCA'){
      for(var i=0;i<5;i++){
        canvas.drawCircle(Offset(w*.96,h*.16),w*.20+i*13,p);
      }
    } else {
      for(var i=0;i<5;i++){
        final offset=i*14.0;
        canvas.drawLine(Offset(w*.54+offset,h),Offset(w+offset,h*.12),p);
      }
    }
  }
  @override
  bool shouldRepaint(covariant _CardPattern old)=>old.issuer!=issuer||old.ink!=ink||old.preset!=preset;
}
