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
      accent.color = const Color(0xFF84B3EF).withValues(alpha: .78);
      canvas.drawPath(Path()..moveTo(w*.72,0)..lineTo(w,0)..lineTo(w*.62,h)..lineTo(w*.35,h)..close(), accent);
      accent.color = const Color(0xFFE9BE71).withValues(alpha: .95);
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
      // Distinct abstract folded ribbon, with a darker edge on gold finishes.
      final ribbon = light ? const Color(0xFF8C672E) : const Color(0xFFE0B55B);
      final second = light ? const Color(0xFFF7E7B9) : const Color(0xFF638ED2);
      accent.color = ribbon.withValues(alpha: .85);
      canvas.drawPath(Path()..moveTo(w*.57,0)..lineTo(w*.75,0)
        ..cubicTo(w*.56,h*.46,w*1.05,h*.54,w*.86,h)
        ..lineTo(w*.67,h)..cubicTo(w*.87,h*.53,w*.37,h*.42,w*.57,0)..close(), accent);
      accent.color = second.withValues(alpha: .84);
      canvas.drawPath(Path()..moveTo(w*.83,0)..lineTo(w,0)..lineTo(w,h*.24)
        ..cubicTo(w*.77,h*.44,w*.95,h*.78,w*.92,h)
        ..lineTo(w*.77,h)..cubicTo(w*.96,h*.64,w*.58,h*.37,w*.83,0)..close(), accent);
      for (var i=0; i<5; i++) {
        final shift=i*w*.024;
        canvas.drawPath(Path()..moveTo(w*.60+shift,0)..cubicTo(w*.43+shift,h*.39,w*.95+shift,h*.56,w*.78+shift,h),line);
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
