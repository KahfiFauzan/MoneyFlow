import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Real buttons, not a decorative keypad. Tab focus and activation are supplied
/// by ShadButton; no platform keyboard is needed for normal entry.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({super.key, required this.onKey, required this.enabled});
  final ValueChanged<String> onKey;
  final bool enabled;

  static const keys = [
    ['7', '8', '9', '÷'],
    ['4', '5', '6', '×'],
    ['1', '2', '3', '−'],
    ['C', '0', '⌫', '+'],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(children: [
      for (final row in keys)
        Padding(padding: const EdgeInsets.only(bottom: 5), child: Row(children: [
          for (final key in row)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: Semantics(
                label: key == 'C' ? 'Hapus semua' : key == '⌫' ? 'Hapus satu digit' : key,
                child: ShadButton.outline(
                  key: ValueKey('amount-$key'), expands: true, height: 48,
                  padding: EdgeInsets.zero, enabled: enabled, onPressed: () => onKey(key),
                  backgroundColor: RegExp(r'^[0-9]$').hasMatch(key) ? colors.card : colors.muted,
                  child: key == '⌫' ? const Icon(Icons.backspace_outlined, size: 19)
                    : Text(key, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
                ),
              ),
            )),
        ])),
    ]);
  }
}
