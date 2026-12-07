import 'package:material_ui/material_ui.dart';

/// Standard Material navigation icon family; retains the existing navigation API.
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
  Widget build(BuildContext context) => Icon(switch(kind) {
    FlowGlyphKind.home => selected ? Icons.home_rounded : Icons.home_outlined,
    FlowGlyphKind.wallet => selected ? Icons.account_balance_wallet_rounded : Icons.account_balance_wallet_outlined,
    FlowGlyphKind.bills => Icons.receipt_long_outlined,
    FlowGlyphKind.explore => Icons.grid_view_rounded,
    FlowGlyphKind.add => Icons.add_rounded,
    FlowGlyphKind.reports => Icons.bar_chart_outlined,
    FlowGlyphKind.calendar => Icons.calendar_month_outlined,
    FlowGlyphKind.repeat => Icons.repeat_rounded,
    FlowGlyphKind.assistant => selected ? Icons.chat_bubble_rounded : Icons.chat_bubble_outline_rounded,
    FlowGlyphKind.nfc => Icons.nfc_rounded,
    FlowGlyphKind.phone => Icons.phone_android,
    FlowGlyphKind.card => Icons.credit_card,
    FlowGlyphKind.transfer => Icons.swap_horiz_rounded,
    FlowGlyphKind.arrow => Icons.chevron_right_rounded,
    FlowGlyphKind.help => Icons.help_outline,
  },color:color,size:size);
}
