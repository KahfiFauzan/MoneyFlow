import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart' as services;
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import 'wallet_activity_panel.dart';
import 'wallet_picker.dart';
import 'desktop_wallet_view.dart';

class WalletShowcase extends StatefulWidget {
  const WalletShowcase({super.key, required this.wallets, required this.summary,
    required this.onAdd, required this.onRecord, required this.onTransfer,
    required this.onRecurring, required this.onAnalytics, required this.onDetail,
    this.onStyle, this.onEdit, this.onDelete, this.extra, this.accountName});
  final List<Wallet> wallets;
  final FinanceSummary summary;
  final VoidCallback onAdd, onRecurring, onAnalytics;
  final ValueChanged<Wallet> onRecord, onDetail;
  final ValueChanged<Wallet>? onTransfer, onStyle;
  final ValueChanged<FinanceEntry>? onEdit, onDelete;
  final Widget? extra;
  final String? accountName;

  @override
  State<WalletShowcase> createState() => _WalletShowcaseState();
}

class _WalletShowcaseState extends State<WalletShowcase> {
  final cards = PageController(viewportFraction: .84);
  final sheet = DraggableScrollableController();
  final desktopScroll = ScrollController();
  bool wasDesktop = false;
  int index = 0;
  bool hidden = false;
  String? pressedId;

  @override
  void dispose() {
    cards.dispose();
    sheet.dispose();
    desktopScroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant WalletShowcase oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectedId = oldWidget.wallets.isNotEmpty && index < oldWidget.wallets.length
      ? oldWidget.wallets[index].id : null;
    final matching = widget.wallets.indexWhere((wallet) => wallet.id == selectedId);
    final next = matching >= 0 ? matching : index.clamp(0, math.max(0, widget.wallets.length - 1)).toInt();
    if (next != index) {
      index = next;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && cards.hasClients && widget.wallets.isNotEmpty) {
          cards.jumpToPage(index);
        }
      });
    }
  }

  void goTo(int target) {
    if (!cards.hasClients || target < 0 || target >= widget.wallets.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      cards.jumpToPage(target);
    } else {
      cards.animateToPage(target, duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic);
    }
  }

  void move(int step) => goTo(index + step);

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
    const foreground = Color(0xFFF5F8FF);
    const muted = Color(0xFFABBBD1);
    final motion = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220);

    return LayoutBuilder(builder: (context, bounds) {
      final desktop = bounds.maxWidth >= 840;
      if (wasDesktop != desktop) {
        wasDesktop = desktop;
        if (!desktop) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && cards.hasClients && wallets.isNotEmpty) {
              cards.jumpToPage(index);
            }
          });
        }
      }
      if (desktop) {
        return DesktopWalletView(wallets: wallets, selected: chosen, hidden: hidden,
          total: widget.summary.balance, balanceFor: widget.summary.walletBalance,
          accountName: widget.accountName, onAdd: widget.onAdd,
          onToggle: () => setState(() => hidden = !hidden),
          onSelect: (wallet) {
            setState(() => index = wallets.indexWhere((item) => item.id == wallet.id));
            if (desktopScroll.hasClients) desktopScroll.jumpTo(0);
          },
          onDetail: widget.onDetail,
          activity: buildActivity(desktopScroll, chosen, rows));
      }
      final width = math.min(bounds.maxWidth, 540.0);
      final height = bounds.maxHeight;
      // Preserve the physical card ratio, even on a short viewport.
      final deckWidth = math.min(420.0, math.min(width * .84 - 10,
        math.max(80.0, (height * .48 - 14) * 320 / 202)));
      final availableDeck = deckWidth * 202 / 320 + 14;
      final headerHeight = chosen == null ? 152.0 : 105 + availableDeck + 78;
      final resting = (1 - headerHeight / math.max(height, 1.0)).clamp(.24, .75).toDouble();

      return NavyAtmosphere(child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {
              ui.PointerDeviceKind.touch, ui.PointerDeviceKind.mouse,
              ui.PointerDeviceKind.stylus, ui.PointerDeviceKind.trackpad,
            }),
            child: Stack(children: [
            Positioned.fill(child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 10, 16, 0), child: Row(children: [
                Expanded(child: Text('${wallets.length} dompet · Total saldo tercatat', style: const TextStyle(
                  color: muted, fontSize: 12, fontWeight: FontWeight.w500))),
                ShadButton.ghost(height: 38, padding: const EdgeInsets.symmetric(horizontal: 12),
                  backgroundColor: const Color(0xFF294467), foregroundColor: foreground,
                  onPressed: widget.onAdd, leading: const Icon(Icons.add, size: 17),
                  child: const Text('Tambah')),
              ])),
              Padding(padding: const EdgeInsets.fromLTRB(20, 0, 16, 10), child: Row(children: [
                Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: Text(hidden ? '••••••••' : idr(widget.summary.balance),
                    style: TextStyle(fontSize: 36, letterSpacing: -.9, height: 1.1,
                      fontWeight: FontWeight.w600, color: foreground,
                      fontFeatures: const [ui.FontFeature.tabularFigures()])))),
                IconButton(onPressed: () => setState(() => hidden = !hidden),
                  tooltip: hidden ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                  color: muted,
                  icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20)),
              ])),
              if (chosen == null)
                Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  child: Text('Tambahkan dompet pertama.', style: TextStyle(color: muted)))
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
                    final preset = CardCatalog.resolve(wallet.type, wallet.name, wallet.cardPreset);
                    final active = index == i;
                    final onTap = active
                      ? hidden
                        ? widget.onStyle == null ? null : () => widget.onStyle!(wallet)
                        : () => widget.onDetail(wallet)
                      : () => goTo(i);
                    return AnimatedBuilder(animation: cards, builder: (context, _) {
                      final page = cards.hasClients && cards.position.hasContentDimensions
                        ? cards.page ?? index.toDouble() : index.toDouble();
                      final delta = (page - i).clamp(-1.0, 1.0).toDouble();
                      final distance = delta.abs();
                      final reduced = motion == Duration.zero;
                      final scale = reduced ? 1.0 : (1 - distance * .055) *
                        (pressedId == wallet.id ? .985 : 1);
                      return Transform.translate(offset: Offset(0, reduced ? 0 : distance * 7),
                        child: Transform.scale(scale: scale,
                          child: Center(child: SizedBox(width: deckWidth, height: deckWidth * 202 / 320,
                            child: Semantics(selected: active, button: onTap != null,
                              label: active ? 'Detail dompet ${wallet.name}' : 'Pilih dompet ${wallet.name}',
                              child: InkWell(key: ValueKey('wallet-card-${wallet.id}'),
                                onTap: onTap, borderRadius: BorderRadius.circular(16),
                                onHighlightChanged: (value) {
                                  if (!reduced && mounted) {
                                    setState(() => pressedId = value ? wallet.id : null);
                                  }
                                },
                                child: BankCardPreview(name: wallet.name,
                                  style: CardCatalog.resolveStyle(preset, wallet.cardPreset, wallet.cardStyle),
                                  preset: preset, type: wallet.type, compactFace: true, hideBalance: hidden,
                                  accountName: widget.accountName,
                                  artOffset: reduced ? 0 : delta * 7),
                              ),
                            ),
                          )),
                        ),
                      );
                    });
                  })),
                Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: FrostedSurface(radius: 15, navy: true,
                    padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Saldo ${chosen.name}', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muted, fontSize: 11)),
                        const SizedBox(height: 3),
                        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                          child: Text(hidden ? '••••••' : idr(widget.summary.walletBalance(chosen.name)),
                            style: const TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 19,
                              fontFeatures: [ui.FontFeature.tabularFigures()]))),
                      ])),
                      const SizedBox(width: 4),
                      IconButton(tooltip: 'Dompet sebelumnya', color: foreground, visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints.tightFor(width: 36, height: 42),
                        padding: EdgeInsets.zero, onPressed: index == 0 ? null : () => move(-1),
                        icon: const Icon(Icons.chevron_left, size: 20)),
                      Tooltip(message: 'Pilih dompet', child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () async {
                          final id = await chooseWallet(context, wallets, chosen.id);
                          if (!mounted || id == null) return;
                          goTo(widget.wallets.indexWhere((wallet) => wallet.id == id));
                        },
                        child: SizedBox(width: 64, height: 42, child: Center(
                          child: FittedBox(fit: BoxFit.scaleDown,
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('${index + 1}/${wallets.length}', style: const TextStyle(
                                color: foreground, fontWeight: FontWeight.w600, fontSize: 12)),
                              const Icon(Icons.expand_more_rounded, size: 14, color: muted),
                            ])))))),
                      IconButton(tooltip: 'Dompet berikutnya', color: foreground, visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints.tightFor(width: 36, height: 42),
                        padding: EdgeInsets.zero, onPressed: index >= wallets.length - 1 ? null : () => move(1),
                        icon: const Icon(Icons.chevron_right, size: 20)),
                    ]))),
              ],
            ]))),
            DraggableScrollableSheet(
              controller: sheet, initialChildSize: resting, minChildSize: .24,
              maxChildSize: .98, snap: true,
              snapSizes: [if (resting > .24 && resting < .98) resting],
              builder: (context, scroll) => buildActivity(scroll, chosen, rows,
                onExpand: () => toggleSheet(resting)),
            ),
          ])),
        ),
      ));
    });
  }

  Widget buildActivity(ScrollController scroll, Wallet? chosen, List<FinanceEntry> rows,
    {VoidCallback? onExpand}) {
    return WalletActivityPanel(
                controller: scroll,
                title: chosen == null ? 'Aktivitas' : 'Aktivitas ${chosen.name}',
                rows: rows, hidden: hidden, monthIncome: widget.summary.income(rows.where((row) =>
                  !row.date.isBefore(widget.summary.monthStart) && row.date.isBefore(widget.summary.todayEnd))),
                monthExpense: widget.summary.expense(rows.where((row) =>
                  !row.date.isBefore(widget.summary.monthStart) && row.date.isBefore(widget.summary.todayEnd))),
                onExpand: onExpand,
                actions: chosen == null ? [] : [
                  WalletQuickAction('Catat', Icons.add_rounded, () => widget.onRecord(chosen), primary: true),
                  WalletQuickAction('Transfer', Icons.swap_horiz, widget.onTransfer == null ? null : () => widget.onTransfer!(chosen)),
                  WalletQuickAction('Rutin', Icons.repeat_rounded, widget.onRecurring),
                  WalletQuickAction('Laporan', Icons.pie_chart_outline, widget.onAnalytics),
                  if (widget.onStyle != null)
                    WalletQuickAction('Desain', Icons.style_outlined, () => widget.onStyle!(chosen)),
                ],
                onDetail: chosen != null && !hidden ? () => widget.onDetail(chosen) : null,
                onEdit: widget.onEdit, onDelete: widget.onDelete, extra: widget.extra);
  }

}
