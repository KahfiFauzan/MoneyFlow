import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;

/// Flutter's MIT-licensed Cupertino icons: one Apple-inspired interface vocabulary across platforms.
enum FlowGlyphKind { home, wallet, bills, explore, add, record, reports, calendar,
  repeat, assistant, nfc, phone, card, transfer, arrow, help, calculator, history,
  shopping, income, expense, more, eye, eyeOff, back, close }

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
      Icons.calculate_outlined => FlowGlyphKind.calculator,
      Icons.history => FlowGlyphKind.history,
      Icons.shopping_bag_outlined => FlowGlyphKind.shopping,
      Icons.south_west_rounded => FlowGlyphKind.income,
      Icons.north_east_rounded => FlowGlyphKind.expense,
      Icons.more_horiz_rounded => FlowGlyphKind.more,
      Icons.visibility_outlined => FlowGlyphKind.eye,
      Icons.visibility_off_outlined => FlowGlyphKind.eyeOff,
      Icons.chevron_left_rounded => FlowGlyphKind.back,
      Icons.close_rounded => FlowGlyphKind.close,
      _ => null,
    };
    return kind == null ? Icon(icon, color: color, size: size)
      : FlowGlyph(kind, color: color, size: size, selected: selected);
  }
  @override
  Widget build(BuildContext context) {
    final symbol=switch(kind){
      FlowGlyphKind.home => selected?CupertinoIcons.house_fill:CupertinoIcons.house,
      FlowGlyphKind.wallet => selected?CupertinoIcons.rectangle_stack_fill:CupertinoIcons.rectangle_stack,
      FlowGlyphKind.bills => selected?CupertinoIcons.doc_text_fill:CupertinoIcons.doc_text,
      FlowGlyphKind.explore => selected?CupertinoIcons.square_grid_2x2_fill:CupertinoIcons.square_grid_2x2,
      FlowGlyphKind.add => CupertinoIcons.plus,
      FlowGlyphKind.record => CupertinoIcons.square_pencil,
      FlowGlyphKind.reports => selected?CupertinoIcons.chart_bar_fill:CupertinoIcons.chart_bar,
      FlowGlyphKind.calendar => CupertinoIcons.calendar,
      FlowGlyphKind.repeat => CupertinoIcons.repeat,
      FlowGlyphKind.assistant => CupertinoIcons.sparkles,
      FlowGlyphKind.nfc => CupertinoIcons.dot_radiowaves_right,
      FlowGlyphKind.phone => CupertinoIcons.device_phone_portrait,
      FlowGlyphKind.card => selected?CupertinoIcons.creditcard_fill:CupertinoIcons.creditcard,
      FlowGlyphKind.transfer => CupertinoIcons.arrow_right_arrow_left,
      FlowGlyphKind.arrow => CupertinoIcons.chevron_right,
      FlowGlyphKind.help => CupertinoIcons.info_circle,
      FlowGlyphKind.calculator => CupertinoIcons.number_square,
      FlowGlyphKind.history => CupertinoIcons.clock,
      FlowGlyphKind.shopping => CupertinoIcons.bag,
      FlowGlyphKind.income => CupertinoIcons.arrow_down_left,
      FlowGlyphKind.expense => CupertinoIcons.arrow_up_right,
      FlowGlyphKind.more => CupertinoIcons.ellipsis,
      FlowGlyphKind.eye => CupertinoIcons.eye,
      FlowGlyphKind.eyeOff => CupertinoIcons.eye_slash,
      FlowGlyphKind.back => CupertinoIcons.chevron_left,
      FlowGlyphKind.close => CupertinoIcons.xmark,
    };
    return Icon(symbol,size:size,color:color);
  }
}
