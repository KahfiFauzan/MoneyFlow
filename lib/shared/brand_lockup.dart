import 'package:material_ui/material_ui.dart';

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) => Text('moneyflow.',
    semanticsLabel: 'MoneyFlow',
    style: TextStyle(fontSize: large ? 32 : 23,
      fontWeight: FontWeight.w700, letterSpacing: large ? -1.8 : -1.25,
      color: Theme.of(context).colorScheme.onSurface));
}
