import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart' as services;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import 'wallet_activity_panel.dart';

class WalletShowcase extends StatefulWidget {
  const WalletShowcase({super.key, required this.wallets, required this.summary,
    required this.onAdd, required this.onRecord, required this.onTransfer,
    required this.onRecurring, required this.onAnalytics, required this.onDetail,
    this.onStyle, this.onEdit, this.onDelete, this.extra});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onRecurring, onAnalytics;
  final ValueChanged<Wallet> onRecord, onDetail;
  final ValueChanged<Wallet>? onTransfer, onStyle;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget? extra;

  @override
  State<WalletShowcase> createState() => _WalletShowcaseState();
}

class _WalletShowcaseState extends State<WalletShowcase> {
  final cards = PageController(viewportFraction: .86);
  final sheet = DraggableScrollableController();
  int index = 0;
  bool hidden = false;

  @override
  void dispose() {
    cards.dispose();
    sheet.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant WalletShowcase oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (index >= widget.wallets.length) {
      index = math.max(0, widget.wallets.length - 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && cards.hasClients) cards.jumpToPage(index);
      });
    }
  }

  void move(int step) {
    if (!cards.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      cards.jumpToPage(index + step);
    } else {
      cards.animateToPage(index + step, duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic);
    }
  }

  void toggleSheet(double resting) {
    if (!sheet.isAttached) return;
    final target = sheet.size > resting + .12 ? resting : .98;
    if (MediaQuery.disableAnimationsOf(context)) {
      sheet.jumpTo(target);
    } else {
      sheet.animateTo(target, duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallets = widget.wallets;
    final chosen = wallets.isEmpty ? null : wallets[index.clamp(0, wallets.length - 1).toInt()];
    final rows = chosen == null ? <FinanceEntry>[] : widget.summary.sorted
      .where((row) => row.wallet == chosen.name).toList();
    final colors = ShadTheme.of(context).colorScheme;
    final motion = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220);

    return LayoutBuilder(builder: (context, bounds) {
      final width = math.min(bounds.maxWidth, 540.0);
      final height = bounds.maxHeight;
      final deckHeight = math.min(width * .86 / 1.586 + 12, 218.0);
      // Keep the cards visible on short phones; the sheet can expand independently.
      final availableDeck = math.min(deckHeight, math.max(112.0, height * .37));
      final headerHeight = chosen == null ? 164.0 : 112 + availableDeck + 38;
      final resting = (1 - headerHeight / math.max(height, 1.0)).clamp(.24, .75).toDouble();

      return ColoredBox(color: colors.background, child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {
              ui.PointerDeviceKind.touch, ui.PointerDeviceKind.mouse,
              ui.PointerDeviceKind.stylus, ui.PointerDeviceKind.trackpad,
            }),
            child: Stack(children: [
            Positioned.fill(child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(padding: const EdgeInsets.fromLTRB(22, 8, 14, 0), child: Row(children: [
                Expanded(child: Text('Total saldo tercatat', style: TextStyle(
                  color: colors.mutedForeground, fontSize: 13, fontWeight: FontWeight.w500))),
                ShadButton.outline(height: 34, padding: const EdgeInsets.symmetric(horizontal: 10),
                  onPressed: widget.onAdd, leading: const Icon(Icons.add, size: 16),
                  child: const Text('Tambah')),
              ])),
              Padding(padding: const EdgeInsets.fromLTRB(22, 2, 14, 10), child: Row(children: [
                Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: Text(hidden ? '••••••••' : idr(widget.summary.balance),
                    style: TextStyle(fontSize: 34, letterSpacing: -1.4, height: 1.1,
                      fontWeight: FontWeight.w600, color: colors.foreground,
                      fontFeatures: const [ui.FontFeature.tabularFigures()])))),
                IconButton(onPressed: () => setState(() => hidden = !hidden),
                  tooltip: hidden ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                  color: colors.mutedForeground,
                  icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20)),
              ])),
              if (chosen == null)
                Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  child: Text('Tambahkan dompet pertama.', style: TextStyle(color: colors.mutedForeground)))
              else ...[
                SizedBox(height: availableDeck, child: PageView.builder(
                  controller: cards, itemCount: wallets.length,
                  onPageChanged: (value) {
                    if (index != value) {
                      services.HapticFeedback.selectionClick();
                      setState(() => index = value);
                    }
                  },
                  itemBuilder: (context, i) {
                    final wallet = wallets[i];
                    return AnimatedScale(scale: index == i ? 1 : .94,
                      duration: motion,
                      curve: Curves.easeOutCubic,
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                        child: Center(child: BankCardPreview(name: wallet.name,
                          style: wallet.cardStyle ?? (wallet.type == 'Bank' ? 'Blue' : 'Titanium'),
                          preset: CardCatalog.byId(wallet.cardPreset), type: wallet.type,
                          balance: widget.summary.walletBalance(wallet.name), hideBalance: hidden))));
                  })),
                SizedBox(height: 38, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(tooltip: 'Dompet sebelumnya', visualDensity: VisualDensity.compact,
                    onPressed: index == 0 ? null : () => move(-1),
                    icon: const Icon(Icons.chevron_left, size: 20)),
                  for (int i = 0; i < math.min(wallets.length, 8); i++)
                    AnimatedContainer(duration: motion,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == index ? 15 : 5, height: 5,
                      decoration: BoxDecoration(
                        color: i == index ? colors.primary : colors.border,
                        borderRadius: BorderRadius.circular(4))),
                  if (wallets.length > 8) Text(' ${index + 1}/${wallets.length}',
                    style: TextStyle(color: colors.mutedForeground, fontSize: 11)),
                  IconButton(tooltip: 'Dompet berikutnya', visualDensity: VisualDensity.compact,
                    onPressed: index >= wallets.length - 1 ? null : () => move(1),
                    icon: const Icon(Icons.chevron_right, size: 20)),
                ])),
              ],
            ]))),
            DraggableScrollableSheet(
              controller: sheet, initialChildSize: resting, minChildSize: .24,
              maxChildSize: .98, snap: true,
              snapSizes: [if (resting > .24 && resting < .98) resting],
              builder: (context, scroll) => WalletActivityPanel(
                controller: scroll,
                title: chosen == null ? 'Aktivitas' : 'Aktivitas ${chosen.name}',
                rows: rows, hidden: hidden, onExpand: () => toggleSheet(resting),
                actions: chosen == null ? [] : [
                  WalletQuickAction('Catat', Icons.add_rounded, () => widget.onRecord(chosen), primary: true),
                  WalletQuickAction('Transfer', Icons.swap_horiz, widget.onTransfer == null ? null : () => widget.onTransfer!(chosen)),
                  WalletQuickAction('Rutin', Icons.repeat_rounded, widget.onRecurring),
                  WalletQuickAction('Laporan', Icons.pie_chart_outline, widget.onAnalytics),
                  if (chosen.type == 'Bank' && widget.onStyle != null)
                    WalletQuickAction('Kartu', Icons.tune_rounded, () => widget.onStyle!(chosen)),
                ],
                onDetail: chosen != null && !hidden ? () => widget.onDetail(chosen) : null,
                onEdit: widget.onEdit, onDelete: widget.onDelete, extra: widget.extra),
            ),
          ])),
        ),
      ));
    });
  }
}
