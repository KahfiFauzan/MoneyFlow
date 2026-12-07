import 'package:material_ui/material_ui.dart';

/// Original single-stroke MF monogram. Geometry matches launcher artwork.
class MoneyFlowMark extends StatelessWidget {
  const MoneyFlowMark({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size,
    child: CustomPaint(painter: const _MarkPainter()));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawRRect(RRect.fromRectAndRadius(
      const Rect.fromLTWH(0,0,100,100), const Radius.circular(22)),
      Paint()..color = const Color(0xFF426B96));
    final monogram = Path()
      ..moveTo(25,70)..lineTo(25,31)..lineTo(44,51)..lineTo(63,31)
      ..lineTo(63,70)
      ..moveTo(63,31)..lineTo(78,31)
      ..moveTo(63,50)..lineTo(76,50);
    canvas.drawPath(monogram, Paint()..color=const Color(0xFFF4F6F3)
      ..style=PaintingStyle.stroke..strokeWidth=9
      ..strokeJoin=StrokeJoin.round..strokeCap=StrokeCap.round);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => false;
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(label: 'MoneyFlow',
    excludeSemantics: true, child: Row(mainAxisSize: MainAxisSize.min, children: [
      MoneyFlowMark(size: large ? 44 : 32),
      SizedBox(width: large ? 10 : 7),
      Flexible(child: Text('MoneyFlow',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: large ? 32 : 22, fontWeight: FontWeight.w600,
          letterSpacing: large ? -1.1 : -.65, color: Theme.of(context).colorScheme.onSurface))),
    ]));
}
