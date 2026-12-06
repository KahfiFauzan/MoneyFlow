import 'package:material_ui/material_ui.dart';

/// MoneyFlow's navigation artwork: consistent 24-point optical grid,
/// rounded strokes, with no platform-dependent icon font for core destinations.
enum FlowGlyphKind { home, wallet, bills, explore, add, reports, calendar,
  repeat, assistant, nfc, phone, card, transfer, arrow, help }

class FlowGlyph extends StatelessWidget {
  const FlowGlyph(this.kind, {super.key, required this.color, this.size = 24, this.selected = false});
  final FlowGlyphKind kind;
  final Color color;
  final double size;
  final bool selected;
  static Widget fromMaterial(IconData icon, {required Color color, double size = 24, bool selected = false}) {
    final kind = switch (icon) {
      Icons.home_outlined => FlowGlyphKind.home,
      Icons.account_balance_wallet_outlined => FlowGlyphKind.wallet,
      Icons.receipt_long_outlined => FlowGlyphKind.bills,
      Icons.grid_view_rounded => FlowGlyphKind.explore,
      Icons.add_rounded => FlowGlyphKind.add,
      Icons.pie_chart_outline || Icons.bar_chart_outlined => FlowGlyphKind.reports,
      Icons.calendar_month_outlined => FlowGlyphKind.calendar,
      Icons.repeat_rounded => FlowGlyphKind.repeat,
      Icons.chat_bubble_outline || Icons.chat_bubble_outline_rounded => FlowGlyphKind.assistant,
      Icons.nfc || Icons.nfc_rounded || Icons.contactless_outlined => FlowGlyphKind.nfc,
      Icons.phone_android => FlowGlyphKind.phone,
      Icons.credit_card => FlowGlyphKind.card,
      Icons.swap_horiz || Icons.swap_horiz_rounded => FlowGlyphKind.transfer,
      Icons.chevron_right_rounded => FlowGlyphKind.arrow,
      Icons.help_outline => FlowGlyphKind.help,
      _ => null,
    };
    return kind == null ? Icon(icon, color: color, size: size)
      : FlowGlyph(kind, color: color, size: size, selected: selected);
  }
  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size,
    child: CustomPaint(painter: _FlowGlyphPainter(kind, color, selected)));
}

class _FlowGlyphPainter extends CustomPainter {
  const _FlowGlyphPainter(this.kind, this.color, this.selected);
  final FlowGlyphKind kind;
  final Color color;
  final bool selected;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 1.75..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color.withValues(alpha: .18);
    final solid = Paint()..color = color;
    void line(double x1,double y1,double x2,double y2) => canvas.drawLine(Offset(x1,y1),Offset(x2,y2),stroke);
    void shape(Path path) {
      if (selected) { canvas.drawPath(path,fill); }
      canvas.drawPath(path,stroke);
    }
    void box(double x,double y,double w,double h,double r,{bool shade=false}) {
      final rect=RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r));
      if(shade && selected){canvas.drawRRect(rect,fill);}
      canvas.drawRRect(rect,stroke);
    }
    void wave(double r) => canvas.drawArc(Rect.fromCircle(center:const Offset(5,12),radius:r),-.72,1.44,false,stroke);
    switch(kind){
      case FlowGlyphKind.home:
        shape(Path()..moveTo(3.2,10.1)..lineTo(10.2,3.9)..quadraticBezierTo(12,2.4,13.8,3.9)
          ..lineTo(20.8,10.1)..lineTo(20.8,18.5)..quadraticBezierTo(20.8,20.8,18.5,20.8)
          ..lineTo(14.7,20.8)..lineTo(14.7,15.9)..quadraticBezierTo(12,13.4,9.3,15.9)
          ..lineTo(9.3,20.8)..lineTo(5.5,20.8)..quadraticBezierTo(3.2,20.8,3.2,18.5)..close());
      case FlowGlyphKind.wallet:
        canvas.drawPath(Path()..moveTo(4.5,7.2)..lineTo(15.6,3.5)..quadraticBezierTo(18.7,2.6,19.1,6.7),stroke);
        box(3,7,18,13.8,3.8,shade:true);
        box(14.6,11.4,7.5,5.4,2.5,shade:true);
        canvas.drawCircle(const Offset(17.7,14.1),.85,solid);
      case FlowGlyphKind.bills:
        shape(Path()..moveTo(6.1,3.3)..lineTo(17.9,3.3)..quadraticBezierTo(20,3.3,20,5.6)
          ..lineTo(20,20.8)..lineTo(16,18.4)..lineTo(12,20.8)..lineTo(8,18.4)..lineTo(4,20.8)
          ..lineTo(4,5.6)..quadraticBezierTo(4,3.3,6.1,3.3)..close());
        line(8,8,16,8);line(8,12.3,14,12.3);canvas.drawCircle(const Offset(16.6,12.3),.8,solid);
      case FlowGlyphKind.explore:
        // A compass, not the old generic four-square app grid.
        if(selected){canvas.drawCircle(const Offset(12,12),9,fill);}
        canvas.drawCircle(const Offset(12,12),9,stroke);
        final needle=Path()..moveTo(16.8,7.1)..lineTo(13.7,13.7)..lineTo(7.2,16.9)..lineTo(10.3,10.3)..close();
        canvas.drawPath(needle,stroke);
        canvas.drawPath(Path()..moveTo(16.8,7.1)..lineTo(13.7,13.7)..lineTo(10.3,10.3)..close(),solid);
      case FlowGlyphKind.add:
        line(12,5,12,19);line(5,12,19,12);
      case FlowGlyphKind.reports:
        canvas.drawArc(const Rect.fromLTWH(3,3,18,18),-.45,5.05,false,stroke);
        canvas.drawPath(Path()..moveTo(12,3)..lineTo(12,12)..lineTo(21,12),stroke);
      case FlowGlyphKind.calendar:
        box(3.2,5,17.6,16,3,shade:true);line(3.6,10,20.4,10);line(8,3,8,7);line(16,3,16,7);
        canvas.drawCircle(const Offset(8.5,14.4),.85,solid);canvas.drawCircle(const Offset(15.5,14.4),.85,solid);
      case FlowGlyphKind.repeat:
        canvas.drawPath(Path()..moveTo(4,10)..lineTo(4,7.5)..quadraticBezierTo(4,5,6.5,5)..lineTo(20,5),stroke);
        canvas.drawPath(Path()..moveTo(16.5,2)..lineTo(20,5)..lineTo(16.5,8),stroke);
        canvas.drawPath(Path()..moveTo(20,14)..lineTo(20,16.5)..quadraticBezierTo(20,19,17.5,19)..lineTo(4,19),stroke);
        canvas.drawPath(Path()..moveTo(7.5,16)..lineTo(4,19)..lineTo(7.5,22),stroke);
      case FlowGlyphKind.assistant:
        shape(Path()..moveTo(7,4)..lineTo(17,4)..quadraticBezierTo(21,4,21,8)..lineTo(21,14)
          ..quadraticBezierTo(21,18,17,18)..lineTo(10,18)..lineTo(4,21)..lineTo(4,8)
          ..quadraticBezierTo(4,4,7,4)..close());
        for(final x in [8.0,12.0,16.0]){canvas.drawCircle(Offset(x,11),.85,solid);}
      case FlowGlyphKind.nfc:
        canvas.drawCircle(const Offset(5,12),1.1,solid);wave(4.8);wave(8.3);wave(11.8);wave(15.3);
      case FlowGlyphKind.phone:
        box(6.3,2.5,11.4,19,3,shade:true);line(10,5.2,14,5.2);line(10.3,18.5,13.7,18.5);
      case FlowGlyphKind.card:
        box(2.7,5,18.6,14,3,shade:true);line(3,9.5,21,9.5);line(6.5,15,11,15);
      case FlowGlyphKind.transfer:
        line(3.5,8,20.5,8);line(3.5,16,20.5,16);
        canvas.drawPath(Path()..moveTo(17,4.5)..lineTo(20.5,8)..lineTo(17,11.5),stroke);
        canvas.drawPath(Path()..moveTo(7,12.5)..lineTo(3.5,16)..lineTo(7,19.5),stroke);
      case FlowGlyphKind.arrow:
        canvas.drawPath(Path()..moveTo(9,5)..lineTo(15.5,12)..lineTo(9,19),stroke);
      case FlowGlyphKind.help:
        canvas.drawCircle(const Offset(12,12),9,stroke);
        canvas.drawPath(Path()..moveTo(9,8.5)..quadraticBezierTo(10,5.5,13,6.8)
          ..quadraticBezierTo(17,8.5,13,11.7)..quadraticBezierTo(12,12.5,12,14),stroke);
        canvas.drawCircle(const Offset(12,17),.8,solid);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _FlowGlyphPainter oldDelegate) =>
    kind != oldDelegate.kind || color != oldDelegate.color || selected != oldDelegate.selected;
}
