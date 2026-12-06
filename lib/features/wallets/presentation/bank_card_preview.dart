import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../domain/card_catalog.dart';

class BankCardPreview extends StatelessWidget {
  const BankCardPreview({super.key, required this.name, required this.style, this.preset, this.balance});
  final String name, style;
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
    final background = colors[style] ?? colors['Blue']!;
    final light = const ['Silver','Gold','Platinum'].contains(style);
    final foreground = light ? const Color(0xFF172033) : Colors.white;
    final issuer = preset?.issuer ?? 'Bank';
    return Semantics(label: 'Kartu pencatatan $name', child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: AspectRatio(aspectRatio: 1.586, child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(color: background, child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _CardPattern(
            issuer: issuer, ink: foreground.withValues(alpha: .12)))),
          Padding(padding: const EdgeInsets.all(16), child: DefaultTextStyle(
            style: TextStyle(color: foreground, fontSize: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -.5))),
                Text(style,style:TextStyle(color:foreground.withValues(alpha:.85),fontSize:10)),
              ]),
              const SizedBox(height: 3),
              Text(preset?.label ?? 'Kartu rekening',maxLines:1,overflow:TextOverflow.ellipsis),
              const Spacer(),
              Text(balance == null ? 'Pratinjau' : 'Saldo tercatat',
                style: TextStyle(fontSize: 10, color: foreground.withValues(alpha: .85))),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Text(balance == null ? name : idr(balance!),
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
  const _CardPattern({required this.issuer,required this.ink});
  final String issuer;
  final Color ink;
  @override
  void paint(Canvas canvas,Size size) {
    final p=Paint()..color=ink..style=PaintingStyle.stroke..strokeWidth=1.2;
    final w=size.width,h=size.height;
    if(issuer=='Mandiri'){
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
  bool shouldRepaint(covariant _CardPattern old)=>old.issuer!=issuer||old.ink!=ink;
}
