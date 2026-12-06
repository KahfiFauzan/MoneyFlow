import 'package:material_ui/material_ui.dart';

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.large = false});
  final bool large;
  @override
  Widget build(BuildContext context) {
    final size = large ? 44.0 : 30.0;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(borderRadius: BorderRadius.circular(large ? 10 : 7),
        child: Image.asset('assets/images/moneyflow_logo.png',
          width: size, height: size, fit: BoxFit.cover,
          excludeFromSemantics: true)),
      SizedBox(width: large ? 12 : 9),
      Text('MoneyFlow', style: TextStyle(
        fontSize: large ? 24 : 18, fontWeight: FontWeight.w700,
        letterSpacing: large ? -.8 : -.45)),
    ]);
  }
}
