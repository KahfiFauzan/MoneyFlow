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
    if (preset == 'shopeepay' || preset == 'dana' || preset == 'gopay' || preset == 'ovo' || preset == 'linkaja') {
      final tint = Paint()..color = (light ? const Color(0xFF344C62) : Colors.white).withValues(alpha: .19);
      if (preset == 'shopeepay') {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.62,h*.28,w*.46,h*.62), Radius.circular(w*.06)),tint);
        canvas.drawArc(Rect.fromLTWH(w*.73,h*.13,w*.23,h*.32),3.14,3.14,false,line..strokeWidth=3);
      } else if (preset == 'gopay') {
        for (var i=0; i<3; i++) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.60+i*w*.08,h*.22+i*h*.07,w*.49,h*.58), const Radius.circular(24)),line..strokeWidth=3);
        }
        canvas.drawCircle(Offset(w*.85,h*.57),w*.035,tint);
      } else if (preset == 'dana') {
        for (var i=0; i<4; i++) {
          canvas.drawPath(Path()..moveTo(w*.60,h*.08+i*h*.18)..cubicTo(w*.78,h*.31+i*h*.18,w*.87,h*.04+i*h*.18,w,h*.24+i*h*.18),line..strokeWidth=3);
        }
      } else if (preset == 'ovo') {
        canvas.drawOval(Rect.fromLTWH(w*.61,h*.11,w*.50,h*.75),tint);
        canvas.drawOval(Rect.fromLTWH(w*.73,h*.24,w*.28,h*.49),Paint()..color=const Color(0xFFB2A4E3).withValues(alpha:.36));
      } else {
        canvas.drawPath(Path()..moveTo(w*.77,0)..lineTo(w,0)..lineTo(w,h)..lineTo(w*.58,h)..close(),tint);
        canvas.drawPath(Path()..moveTo(w*.92,0)..lineTo(w*.76,h)..lineTo(w*.89,h)..lineTo(w,0)..close(),line..style=PaintingStyle.fill);
      }
    } else if (issuer == 'Tunai') {
      final fill = Paint()..color=(light ? const Color(0xFF567047) : const Color(0xFFB4E2AF)).withValues(alpha:.25);
      canvas.save();
      canvas.translate(w*.81,h*.52);
      canvas.rotate(-.18);
      for (var i=0;i<3;i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w*.13+i*7,-h*.24+i*9,w*.36,h*.39),const Radius.circular(8)),fill);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w*.13+i*7,-h*.24+i*9,w*.36,h*.39),const Radius.circular(8)),line);
      }
      canvas.restore();
    } else if (issuer == 'BSI') {
      accent.color=const Color(0xFF81D8C3).withValues(alpha:.44);
      canvas.drawPath(Path()..moveTo(w*.78,0)..lineTo(w,h*.28)..lineTo(w,h)..lineTo(w*.68,h)..lineTo(w*.53,h*.54)..close(),accent);
      for (var i=0;i<4;i++) {
        canvas.drawPath(Path()..moveTo(w*.79+i*w*.04,0)..lineTo(w*.58+i*w*.04,h*.55)..lineTo(w*.76+i*w*.04,h),line);
      }
    } else if (issuer == 'Bank Jago' || issuer == 'SeaBank' || issuer == 'Danamon' || issuer == 'Superbank') {
      accent.color=const Color(0xFFFFD392).withValues(alpha:.44);
      canvas.drawCircle(Offset(w*.97,h*.15),w*.29,accent);
      canvas.drawCircle(Offset(w*.91,h*.86),w*.24,line..strokeWidth=4);
    } else if (preset == 'flazz' || preset == 'mandiri-emoney' || preset == 'brizzi' || preset == 'tapcash') {
      for (var i=0;i<5;i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.65+i*9,h*.12+i*10,w*.49,h*.76),const Radius.circular(18)),line..strokeWidth=2.2);
      }
    } else if (preset == 'bca-xpresi') {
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
      final stroke = Paint()..color = (preset == 'bri-tokopedia' ? const Color(0xFF74D7A0) : const Color(0xFF9CB9E9)).withValues(alpha:.70)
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
