import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Original, clipped 320x202 artwork. All motifs are behind the text layer.
/// Provider names identify a recorded wallet; these are not issuer card assets.
class CardArtwork extends CustomPainter {
  const CardArtwork({required this.issuer, required this.preset,
    required this.base, required this.light, this.offset = 0});
  final String issuer, preset;
  final Color base;
  final bool light;
  final double offset;

  Color get silver => const Color(0xFFD6E1EF);
  Color get gold => const Color(0xFFE9C875);
  Color get ink => light ? const Color(0xFF20374F) : Colors.white;

  void fill(Canvas canvas, Path path, Color color, [double opacity = 1]) {
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: opacity));
  }

  void stroke(Canvas canvas, Path path, Color color, {double opacity = .55, double width = 1}) {
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
  }

  void box(Canvas canvas, Rect rect, double radius, Color color, {double alpha = 1}) {
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color.withValues(alpha: alpha));
  }

  void ring(Canvas canvas, Offset center, double radius, Color color, double width, double alpha) {
    canvas.drawCircle(center, radius, Paint()..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke..strokeWidth = width);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320, size.height / 202);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 320, 202));
    // Keep provider and product labels on a calm surface, irrespective of swipe.
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(142, 0, 178, 202));
    canvas.translate(offset, 0);
    switch (preset) {
      case 'bca-xpresi':
        fill(canvas, Path()..moveTo(245,0)..lineTo(299,0)..lineTo(202,202)..lineTo(145,202)..close(),
          const Color(0xFF84B3EF), .86);
        fill(canvas, Path()..moveTo(232,0)..lineTo(275,0)..lineTo(333,133)..lineTo(333,202)
          ..lineTo(307,202)..close(), const Color(0xFFB6D8FC), .65);
        fill(canvas, Path()..moveTo(301,0)..lineTo(336,0)..lineTo(336,96)..close(), gold);
        stroke(canvas, Path()..moveTo(246,0)..lineTo(150,202), silver, width: 1.3);
      case 'mandiri-livin':
        _ribbon(canvas, const Color(0xFFF0C75E), const Color(0xFF78A8DE), narrow: true);
      case 'bca-gpn-blue':
      case 'bca-gpn-gold':
      case 'bca-gpn-platinum':
        // Original folded lines distinguish the GPN-labelled variants.
        final tone=light?const Color(0xFF8C794D):const Color(0xFF7AB6EF);
        fill(canvas,Path()..moveTo(230,0)..lineTo(330,0)..lineTo(330,202)..lineTo(150,202)..quadraticBezierTo(270,122,230,0)..close(),tone,.27);
        for(var i=0;i<5;i++){
          final d=i*15.0;
          stroke(canvas,Path()..moveTo(246+d,-5)..cubicTo(291+d,95,183+d,146,161+d,208),tone,width:i==0?3.0:1.2,opacity:.55);
        }
      case 'mandiri-gpn-silver':
      case 'mandiri-gpn-gold':
      case 'mandiri-gpn-platinum':
        _ribbon(canvas,light?const Color(0xFF8B774E):gold,light?const Color(0xFFF2E1B4):const Color(0xFF8DACC5),narrow:true);
        for(var i=0;i<4;i++){
          final d=i*12.0;
          stroke(canvas,Path()..moveTo(330,110+d)..quadraticBezierTo(255,130+d,208,209+d),ink,width:1.0,opacity:.22);
        }
      case 'mandiri-visa-gold':
      case 'mandiri-visa-platinum':
      case 'mandiri-gold':
      case 'mandiri-silver':
      case 'mandiri-platinum':
      case 'mandiri-titanium':
      case 'mandiri-prioritas':
        _ribbon(canvas, light ? const Color(0xFF947440) : gold,
          light ? const Color(0xFFF8EACB) : const Color(0xFF7393BF));
      case 'bni':
      case 'bni-gold':
      case 'bni-platinum':
        fill(canvas, Path()..moveTo(256,0)..lineTo(330,0)..lineTo(330,202)..lineTo(215,202)
          ..quadraticBezierTo(251,107,256,0)..close(), const Color(0xFFC74918), .94);
        fill(canvas, Path()..moveTo(237,0)..lineTo(256,0)..quadraticBezierTo(251,107,215,202)
          ..lineTo(194,202)..quadraticBezierTo(233,108,237,0)..close(),
          const Color(0xFF08776D), .94);
        stroke(canvas, Path()..moveTo(279,6)..quadraticBezierTo(280,111,246,196),
          Colors.white, opacity: .45, width: 1.2);
      case 'bri-tokopedia':
        _mosaic(canvas, const Color(0xFF74D7A0), const Color(0xFF89BDF0));
      case 'bri-britama-x':
        _mosaic(canvas, const Color(0xFF8FBDF5), const Color(0xFFADC0D8));
      case 'bsi':
        fill(canvas, Path()..moveTo(247,0)..lineTo(330,46)..lineTo(330,202)
          ..lineTo(213,202)..lineTo(159,112)..close(), const Color(0xFF81D8C3), .48);
        for (var i=0;i<4;i++) {
          final d=i*15.0;
          stroke(canvas, Path()..moveTo(247+d,0)..lineTo(169+d,112)..lineTo(220+d,202),
            i==1 ? gold : const Color(0xFFB2E4D8), opacity: .65, width: i==1 ? 2.4 : 1.1);
        }
      case 'shopeepay':
        box(canvas,const Rect.fromLTWH(204,65,112,105),20,const Color(0xFFFFD0B5),alpha:.32);
        stroke(canvas,Path()..moveTo(234,65)..cubicTo(234,19,285,19,285,65),
          const Color(0xFFFFE4D4),width:7,opacity:.78);
        box(canvas,const Rect.fromLTWH(242,109,36,9),4,const Color(0xFFFFE4D4),alpha:.85);
      case 'gopay':
        box(canvas,const Rect.fromLTWH(194,53,140,104),22,const Color(0xFF8AD9F0),alpha:.21);
        box(canvas,const Rect.fromLTWH(213,69,126,99),22,const Color(0xFF8AD9F0),alpha:.35);
        box(canvas,const Rect.fromLTWH(237,94,99,47),18,const Color(0xFFAEE6F4),alpha:.45);
        canvas.drawCircle(const Offset(259,117),5,Paint()..color=const Color(0xFFE4FAFF));
      case 'dana':
        _waves(canvas,const Color(0xFFA6D9FF), const Color(0xFF6EBAF5));
      case 'ovo':
        canvas.drawOval(const Rect.fromLTWH(173,25,184,157),Paint()..color=const Color(0xFFB2A4E3).withValues(alpha:.24));
        canvas.drawOval(const Rect.fromLTWH(217,52,135,109),Paint()..color=const Color(0xFFD0C3FA).withValues(alpha:.38));
        ring(canvas,const Offset(295,104),39,const Color(0xFFE2D8FF),1.3,.6);
      case 'linkaja':
        fill(canvas,Path()..moveTo(263,0)..lineTo(330,0)..lineTo(330,202)..lineTo(174,202)..close(),
          const Color(0xFFF4B2B6),.36);
        fill(canvas,Path()..moveTo(304,0)..lineTo(320,0)..lineTo(244,202)..lineTo(228,202)..close(),
          const Color(0xFFF8CDD0),.64);
      case 'flazz':
        _bands(canvas,const Color(0xFF9DD6FA),horizontal:true);
      case 'mandiri-emoney':
        _bands(canvas,light ? const Color(0xFF987139) : gold,horizontal:false);
      case 'brizzi':
        _mosaic(canvas,const Color(0xFF8AD9F0),silver);
      case 'tapcash':
        _mosaic(canvas,const Color(0xFFFFD392),const Color(0xFF68D0BD));
      case 'custom':
        // A restrained engraved wallet motif, separate from issuer artwork.
        final accent=light?const Color(0xFF586875):const Color(0xFFDCEBFA);
        for(var i=0;i<3;i++){
          final shift=i*19.0;
          final curve=Path()..moveTo(310+shift,-18)
            ..cubicTo(230+shift,42,326+shift,114,220+shift,220);
          stroke(canvas,curve,accent,width:i==1?17:1.2,opacity:i==1 ? .13 : .34);
        }
      case 'cash':
      case 'cash-cream':
        _cash(canvas);
      case 'blu':
        for(var i=0;i<4;i++) {
          final d=i*23.0;
          ring(canvas,Offset(333,84),55+d,const Color(0xFF8AD9F0),11,.18+i*.08);
        }
      case 'seabank':
        _waves(canvas,const Color(0xFFF8BA84),const Color(0xFFFFDBB7));
      case 'jago':
        box(canvas,const Rect.fromLTWH(224,12,113,102),35,const Color(0xFFFFD392),alpha:.58);
        box(canvas,const Rect.fromLTWH(187,119,143,71),28,const Color(0xFFFFE7BC),alpha:.31);
      case 'cimb':
        fill(canvas,Path()..moveTo(249,0)..lineTo(330,0)..lineTo(330,202)..lineTo(198,202)
          ..lineTo(254,105)..lineTo(198,0)..close(),const Color(0xFFF2B3BC),.48);
      case 'ocbc':
        ring(canvas,const Offset(319,94),86,const Color(0xFFF2B3BC),24,.55);
        ring(canvas,const Offset(319,94),46,const Color(0xFFF8DCE1),2,.6);
      case 'permata':
        for(var i=0;i<3;i++) {
          canvas.save();
          canvas.translate(280,105);
          canvas.rotate((i-1)*.66);
          canvas.drawOval(const Rect.fromLTWH(-24,-76,48,122),
            Paint()..color=const Color(0xFFA6D8B8).withValues(alpha:.25+i*.1));
          canvas.restore();
        }
      case 'danamon':
        for(var i=0;i<8;i++) {
          final a=-math.pi/2+i*math.pi/7;
          final end=Offset(320+math.cos(a)*122,101+math.sin(a)*122);
          canvas.drawLine(const Offset(320,101),end,Paint()..strokeWidth=5
            ..color=const Color(0xFFFFE0A7).withValues(alpha:.48));
        }
      case 'bank-neo':
        box(canvas,const Rect.fromLTWH(228,28,105,64),12,const Color(0xFF987139),alpha:.65);
        box(canvas,const Rect.fromLTWH(190,99,145,72),12,const Color(0xFFF8EACB),alpha:.5);
      case 'jenius':
        ring(canvas,const Offset(295,102),67,const Color(0xFFC0E7F7),12,.6);
        box(canvas,const Rect.fromLTWH(256,94,90,16),8,const Color(0xFFC0E7F7),alpha:.55);
      case 'maybank':
        // Original black-and-yellow folded bands; not the issuer's logo.
        const dark = Color(0xFF242729);
        fill(canvas, Path()..moveTo(271,0)..lineTo(334,0)..lineTo(334,202)
          ..lineTo(213,202)..quadraticBezierTo(267,116,271,0)..close(), dark, .94);
        fill(canvas, Path()..moveTo(250,0)..lineTo(264,0)
          ..quadraticBezierTo(256,112,197,202)..lineTo(181,202)
          ..quadraticBezierTo(241,114,250,0)..close(), const Color(0xFFFFE599), .9);
        for (var i=0;i<3;i++) {
          final d=i*12.0;
          stroke(canvas, Path()..moveTo(300+d,62)..quadraticBezierTo(261+d,105,259+d,151),
            const Color(0xFFF2C742), width: 2.2, opacity: .85);
        }
      case 'superbank':
        // Original interlocking arcs: warm gold and sea green.
        stroke(canvas, Path()..moveTo(336,31)..cubicTo(192,-5,182,93,268,102)
          ..cubicTo(350,112,329,199,204,187), const Color(0xFFD8C65D),
          width: 29, opacity: .88);
        stroke(canvas, Path()..moveTo(332,60)..cubicTo(246,28,228,76,282,91)
          ..cubicTo(356,112,346,176,253,180), const Color(0xFF9FD6BD),
          width: 12, opacity: .72);
      default:
        if (issuer == 'BCA') {
          final accent = light ? const Color(0xFF65758A) : const Color(0xFF8BBDEB);
          for(var i=0;i<6;i++) {
            ring(canvas,const Offset(335,25),40+i*19.0,accent,i==2?8:1.2,.58);
          }
        } else if (issuer == 'BRI') {
          _waves(canvas, light ? const Color(0xFF8C672E) : const Color(0xFF79B8F2), ink);
        } else {
          _bands(canvas, Color.lerp(base, ink, .55)!, horizontal:false);
        }
    }
    canvas.restore();
    // Preserve readability of the header and lower wordmark over bright motifs.
    const top = Rect.fromLTWH(142, 0, 178, 67);
    const bottom = Rect.fromLTWH(142, 157, 178, 45);
    canvas.drawRect(top, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [base, base.withValues(alpha: .91), base.withValues(alpha: 0)],
      stops: const [0, .42, 1]).createShader(top));
    canvas.drawRect(bottom, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [base.withValues(alpha: 0), base.withValues(alpha: .91), base],
      stops: const [0, .63, 1]).createShader(bottom));
    canvas.restore();
  }

  void _ribbon(Canvas canvas, Color accent, Color highlight, {bool narrow=false}) {
    final a=narrow?235.0:208.0;
    fill(canvas,Path()..moveTo(a,0)..lineTo(a+41,0)
      ..cubicTo(a-42,84,343,113,275,202)..lineTo(231,202)
      ..cubicTo(294,119,a-64,87,a,0)..close(),accent,.9);
    fill(canvas,Path()..moveTo(286,0)..lineTo(330,0)..lineTo(330,42)
      ..cubicTo(264,82,350,153,300,202)..lineTo(276,202)
      ..cubicTo(330,143,246,85,286,0)..close(),highlight,.74);
    stroke(canvas,Path()..moveTo(a+12,0)..cubicTo(a-46,87,326,110,244,202),
      highlight,width:1.4,opacity:.75);
  }

  void _mosaic(Canvas canvas, Color a, Color b) {
    for(var y=0;y<5;y++) {
      for(var x=0;x<5;x++) {
        final left=187+x*28.0, top=21+y*36.0;
        final accent=(x+y)%3==0?b:a;
        final shape=Path()..moveTo(left,top)..relativeLineTo(13,0);
        if((x+y).isEven) {
          shape.relativeLineTo(0,13);
        }
        stroke(canvas,shape,accent,width:3.8,opacity:.9);
        if((x*2+y)%4==1) {
          box(canvas,Rect.fromLTWH(left+2,top+11,5,5),1.5,accent,alpha:.7);
        }
      }
    }
  }

  void _waves(Canvas canvas, Color a, Color b) {
    for(var i=0;i<4;i++) {
      final d=i*28.0;
      stroke(canvas,Path()..moveTo(172,8+d)..cubicTo(232,88+d,265,-22+d,335,39+d),
        i.isEven ? a : b, width: i == 1 ? 15.0 : 3.5,
        opacity: i == 1 ? 0.42 : 0.7);
    }
  }

  void _bands(Canvas canvas, Color accent, {required bool horizontal}) {
    for(var i=0;i<4;i++) {
      if(horizontal) {
        box(canvas,Rect.fromLTWH(172,33+i*33.0,170,14),7,accent,alpha:.28+i*.14);
      } else {
        stroke(canvas,Path()..moveTo(228+i*24.0,0)..lineTo(162+i*24.0,202),
          accent,width:i==1?16:2,opacity:.42+i*.08);
      }
    }
  }

  void _cash(Canvas canvas) {
    final note = light ? const Color(0xFF567047) : const Color(0xFFB4E2AF);
    canvas.save();
    canvas.translate(257,103);
    canvas.rotate(-.17);
    for(var i=0;i<3;i++) {
      final rect=Rect.fromLTWH(-68+i*10.0,-43+i*10.0,130,76);
      box(canvas,rect,8,note,alpha:.22+i*.14);
      canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(6),const Radius.circular(5)),
        Paint()..color=note.withValues(alpha:.7)..style=PaintingStyle.stroke..strokeWidth=1);
    }
    ring(canvas,const Offset(20,15),18,note,1.6,.85);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CardArtwork oldDelegate) =>
    oldDelegate.issuer != issuer || oldDelegate.preset != preset || oldDelegate.base != base ||
    oldDelegate.light != light || oldDelegate.offset != offset;
}
