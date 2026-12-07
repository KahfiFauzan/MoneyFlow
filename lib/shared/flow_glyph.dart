import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Local thin Tabler interface vectors, with Lucide for secondary tools.
enum FlowGlyphKind { home, wallet, bills, explore, add, record, reports, calendar,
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
      Icons.add_rounded || Icons.add_circle_outline => FlowGlyphKind.add,
      Icons.edit_note_rounded => FlowGlyphKind.record,
      Icons.pie_chart_outline || Icons.bar_chart_outlined => FlowGlyphKind.reports,
      Icons.calendar_month_outlined => FlowGlyphKind.calendar,
      Icons.repeat_rounded => FlowGlyphKind.repeat,
      Icons.chat_bubble_outline || Icons.chat_bubble_outline_rounded => FlowGlyphKind.assistant,
      Icons.nfc || Icons.nfc_rounded || Icons.contactless_outlined => FlowGlyphKind.nfc,
      Icons.phone_android => FlowGlyphKind.phone,
      Icons.credit_card || Icons.credit_card_outlined => FlowGlyphKind.card,
      Icons.swap_horiz || Icons.swap_horiz_rounded => FlowGlyphKind.transfer,
      Icons.chevron_right_rounded || Icons.chevron_right => FlowGlyphKind.arrow,
      Icons.help_outline => FlowGlyphKind.help,
      _ => null,
    };
    return kind == null ? Icon(icon, color: color, size: size)
      : FlowGlyph(kind, color: color, size: size, selected: selected);
  }
  @override
  Widget build(BuildContext context) {
    final path=switch(kind){
      FlowGlyphKind.home => 'tabler-home',
      FlowGlyphKind.wallet => 'tabler-wallet',
      FlowGlyphKind.bills => 'tabler-file-invoice',
      FlowGlyphKind.explore => 'tabler-layout-grid',
      FlowGlyphKind.add => 'tabler-plus',
      FlowGlyphKind.record => 'tabler-pencil-plus',
      FlowGlyphKind.reports => 'chart-no-axes-column',
      FlowGlyphKind.calendar => 'calendar-days',
      FlowGlyphKind.repeat => 'repeat',
      FlowGlyphKind.assistant => 'tabler-sparkles',
      FlowGlyphKind.nfc => 'tabler-nfc',
      FlowGlyphKind.phone => 'smartphone',
      FlowGlyphKind.card => 'credit-card',
      FlowGlyphKind.transfer => 'tabler-arrows-exchange',
      FlowGlyphKind.arrow => 'chevron-right',
      FlowGlyphKind.help => 'info',
    };
    return SvgPicture.asset('assets/icons/$path.svg',width:size,height:size,
      colorFilter:ColorFilter.mode(color,BlendMode.srcIn),excludeFromSemantics:true);
  }
}
