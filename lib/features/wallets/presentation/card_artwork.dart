import 'package:material_ui/material_ui.dart';

/// Independently drawn motifs inspired by local banking colour families.
/// This does not reproduce bank card artwork or payment security elements.
class CardArtwork extends CustomPainter {
  const CardArtwork({required this.issuer, required this.preset, required this.ink, required this.light});
  final String issuer;
  final String? preset;
  final Color ink;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 1.1;
    final accent = Paint()..style = PaintingStyle.fill;
    if (preset == 'bca-xpresi') {
      accent.color = const Color(0xFF84B3EF).withValues(alpha: .44);
      canvas.drawPath(Path()..moveTo(w*.72,0)..lineTo(w,0)..lineTo(w*.62,h)..lineTo(w*.35,h)..close(), accent);
      accent.color = const Color(0xFFE9BE71).withValues(alpha: .65);
      canvas.drawPath(Path()..moveTo(w*.95,0)..lineTo(w,0)..lineTo(w,h*.55)..lineTo(w*.77,h)..lineTo(w*.65,h)..close(), accent);
    } else if (issuer == 'BNI') {
      accent.color = const Color(0xFFF08D43).withValues(alpha: light ? .56 : .78);
      canvas.drawPath(Path()..moveTo(w*.79,0)..lineTo(w,0)..lineTo(w,h)..lineTo(w*.88,h)
        ..quadraticBezierTo(w*.58,h*.60,w*.79,0)..close(), accent);
      for (var i = 0; i < 4; i++) {
        final shift = i * w * .055;
        canvas.drawPath(Path()..moveTo(w*.72+shift,0)
          ..quadraticBezierTo(w*.43+shift,h*.55,w*.84+shift,h), line);
      }
    } else if (issuer == 'Mandiri') {
      accent.color = (light ? const Color(0xFF765223) : const Color(0xFFE3BF77)).withValues(alpha: .32);
      canvas.drawPath(Path()..moveTo(w*.76,0)..cubicTo(w*.55,h*.44,w*.94,h*.68,w*.78,h)
        ..lineTo(w,h)..lineTo(w,0)..close(), accent);
      for (var i=0; i<5; i++) {
        final shift=i*w*.055;
        canvas.drawPath(Path()..moveTo(w*.59+shift,0)..cubicTo(w*.45+shift,h*.30,w*.91+shift,h*.75,w*.74+shift,h),line);
      }
    } else if (preset == 'bri-tokopedia' || preset == 'bri-britama-x') {
      final stroke = Paint()..color = const Color(0xFF9CB9E9).withValues(alpha:.38)
        ..strokeWidth=2.2..strokeCap=StrokeCap.round;
      for (var i=0;i<5;i++) {
        for (var j=0;j<5;j++) {
          final x=w*.58+i*w*.082, y=h*.10+j*h*.18;
          canvas.drawLine(Offset(x,y),Offset(x+w*.045,y),stroke);
          if ((i+j).isEven) {
            canvas.drawLine(Offset(x+w*.045,y),Offset(x+w*.045,y+h*.085),stroke);
          }
        }
      }
    } else if (issuer == 'BRI') {
      accent.color = const Color(0xFF67A9E5).withValues(alpha: .32);
      canvas.drawPath(Path()..moveTo(w*.72,0)..lineTo(w,0)..lineTo(w,h)
        ..lineTo(w*.58,h)..quadraticBezierTo(w*.91,h*.42,w*.72,0)..close(),accent);
      for (var i=0;i<6;i++) {
        final shift=i*w*.04;
        canvas.drawPath(Path()..moveTo(w*.55+shift,0)
          ..quadraticBezierTo(w*.92+shift,h*.40,w*.59+shift,h),line);
      }
    } else if (preset == 'blu') {
      for (var i=0;i<5;i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.62+i*10,h*.10+i*10,w*.55,h*.8),
          const Radius.circular(28)),line);
      }
    } else if (issuer == 'BCA') {
      for (var i=0;i<6;i++) {
        canvas.drawCircle(Offset(w*.98,h*.14),w*.18+i*w*.042,line);
      }
    } else {
      for (var i=0;i<5;i++) {
        final offset=i*w*.045;
        canvas.drawLine(Offset(w*.58+offset,h),Offset(w+offset,h*.06),line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CardArtwork old) =>
    old.issuer!=issuer || old.preset!=preset || old.ink!=ink || old.light!=light;
}
