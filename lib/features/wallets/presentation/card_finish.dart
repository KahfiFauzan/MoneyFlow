import 'package:material_ui/material_ui.dart';
import '../domain/card_catalog.dart';

/// Material and contrast tokens shared by every card rendering.
class CardFinish {
  const CardFinish(this.base, this.foreground, this.metallic);
  final Color base, foreground;
  final bool metallic;
  bool get light => foreground != Colors.white;

  static const colors = <String, Color>{
    'Blue': Color(0xFF1858A0), 'Silver': Color(0xFFD4DCE5),
    'Black': Color(0xFF202633), 'Gold': Color(0xFFDFC58C),
    'Platinum': Color(0xFFBBC6D1), 'Titanium': Color(0xFF505C6B),
    'Navy': Color(0xFF182D50), 'Red': Color(0xFFAD253A), 'Green': Color(0xFF28604D),
    'Orange': Color(0xFFC74918), 'Cyan': Color(0xFF006B8D),
    'Purple': Color(0xFF58328F), 'Teal': Color(0xFF006D68),
    'Emerald': Color(0xFF245C43), 'Cream': Color(0xFFF1E5CC), 'Indigo': Color(0xFF293D91),
    'Yellow': Color(0xFFF2C742),
  };

  static CardFinish resolve(CardPreset preset, String style) {
    final finish = colors.containsKey(style) ? style : preset.finish;
    final defaultBase = switch (preset.id) {
      'bni' => const Color(0xFFF1EDE4),
      'mandiri-livin' => const Color(0xFF174B8A),
      'seabank' => const Color(0xFFB74219),
      'superbank' => const Color(0xFF164A43),
      'ovo' => const Color(0xFF48268B),
      _ => null,
    };
    // The manual wallet is not bank artwork. Give its existing Navy choice
    // more separation from the midnight app canvas without rewriting saved data.
    final manualBase=preset.id=='custom'?switch(finish){
      'Silver'=>const Color(0xFFD4D8DC),
      'Navy'=>const Color(0xFF486989),
      'Titanium'=>const Color(0xFF626D79),
      _=>null,
    }:null;
    final base = manualBase ?? (finish == preset.finish ? defaultBase : null) ??
      colors[finish] ?? colors['Navy']!;
    const dark = Color(0xFF172033);
    final lum = base.computeLuminance();
    final darkContrast = (lum + .05) / (dark.computeLuminance() + .05);
    final whiteContrast = 1.05 / (lum + .05);
    final foreground = whiteContrast >= darkContrast && whiteContrast >= 4.5
      ? Colors.white : darkContrast >= 4.5 ? dark : Colors.black;
    return CardFinish(base, foreground,
      const ['Gold', 'Silver', 'Platinum', 'Titanium'].contains(finish));
  }
}

/// Fixed, normalized grain and material lighting. No random work per frame.
class CardSurface extends CustomPainter {
  const CardSurface(this.finish);
  final CardFinish finish;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320, size.height / 202);
    const rect = Rect.fromLTWH(0, 0, 320, 202);
    final base = finish.base;
    final highlight = Color.lerp(base, Colors.white, finish.metallic ? .15 : .07)!;
    final shade = Color.lerp(base, Colors.black, finish.metallic ? .09 : .06)!;
    canvas.drawRect(rect, Paint()..shader = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [highlight, base, shade], stops: const [0, .46, 1],
    ).createShader(rect));
    final grain = Paint()..strokeWidth = .45;
    if (finish.metallic) {
      for (var i = 0; i < 102; i++) {
        final y = i * 2.0;
        final alpha = .018 + (i % 5) * .005;
        grain.color = (i.isEven ? Colors.white : Colors.black).withValues(alpha: alpha);
        canvas.drawLine(Offset(0, y), Offset(320, y), grain);
      }
    } else {
      for (var i = 0; i < 260; i++) {
        final x = (i * 73 + 11) % 320;
        final y = (i * 47 + 19) % 202;
        grain.color = (i.isEven ? Colors.white : Colors.black).withValues(alpha: .035);
        canvas.drawCircle(Offset(x.toDouble(), y.toDouble()), .48, grain);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CardSurface oldDelegate) =>
    oldDelegate.finish.base != finish.base || oldDelegate.finish.metallic != finish.metallic;
}
