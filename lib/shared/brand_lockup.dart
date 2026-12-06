import 'package:material_ui/material_ui.dart';

/// Two interlocking ledger folds, drawn on the same 100x100 artboard as the
/// Android adaptive mark and web favicon. No stock icon or AI mascot.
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
      const Rect.fromLTWH(3,3,94,94), const Radius.circular(23)),
      Paint()..color = const Color(0xFF14264A));
    final top = Path()..moveTo(24,36)..lineTo(50,22)..lineTo(76,36)
      ..lineTo(50,50)..lineTo(40,44)..lineTo(50,39)..lineTo(59,34)
      ..lineTo(50,29)..lineTo(31,39)..close();
    final lower = Path()..moveTo(24,48)..lineTo(50,62)..lineTo(76,48)
      ..lineTo(76,65)..lineTo(50,79)..lineTo(24,65)..close();
    canvas.drawPath(top, Paint()..color = const Color(0xFFF4F7FB));
    canvas.drawPath(lower, Paint()..color = const Color(0xFF9AC8FF));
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
      Flexible(child: Text('moneyflow.',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: large ? 32 : 22, fontWeight: FontWeight.w700,
          letterSpacing: large ? -1.6 : -.9, color: Theme.of(context).colorScheme.onSurface))),
    ]));
}
