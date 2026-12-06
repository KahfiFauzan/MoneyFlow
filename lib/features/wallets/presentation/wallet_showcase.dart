import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../finance/presentation/transaction_list.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';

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
  final controller = PageController(viewportFraction: .82);
  int index = 0;
  bool hidden = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant WalletShowcase oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (index >= widget.wallets.length) {
      index = math.max(0, widget.wallets.length - 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.hasClients) controller.jumpToPage(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallets = widget.wallets;
    final chosen = wallets.isEmpty ? null : wallets[index.clamp(0, wallets.length - 1).toInt()];
    final rows = chosen == null ? <FinanceEntry>[] : widget.summary.sorted.where((row) => row.wallet == chosen.name).toList();
    final surface = Theme.of(context).colorScheme.surface;
    return LayoutBuilder(builder: (context, bounds) {
      final width = math.min(bounds.maxWidth, 560.0);
      final cardHeight = (width * .82 / 1.586).clamp(128.0, 224.0).toDouble();
      return ColoredBox(color: const Color(0xFF17243A), child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(22, 14, 22, 4), child: Row(children: [
              Expanded(child: Text('${wallets.length} dompet · total saldo',
                style: const TextStyle(color: Color(0xFFBAC9DE), fontSize: 13))),
              TextButton(onPressed: widget.onAdd,
                style: TextButton.styleFrom(foregroundColor: Colors.white, backgroundColor: const Color(0xFF2D3C55)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add, size: 18), SizedBox(width: 4), Text('Tambah'),
                ])),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 14), child: Row(children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Text(hidden ? '••••••••' : idr(widget.summary.balance),
                  style: const TextStyle(fontSize: 34, letterSpacing: -1, fontWeight: FontWeight.w600, color: Colors.white)))),
              IconButton(onPressed: () => setState(() => hidden = !hidden),
                tooltip: hidden ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                color: const Color(0xFFBAC9DE),
                icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 21)),
            ])),
            if (chosen == null)
              const Padding(padding: EdgeInsets.fromLTRB(22, 20, 22, 36), child: Text(
                'Tambahkan dompet pertama untuk mencatat saldo dan aktivitas.',
                style: TextStyle(color: Colors.white70)))
            else ...[
              SizedBox(height: cardHeight + 14, child: PageView.builder(
                controller: controller, itemCount: wallets.length,
                onPageChanged: (value) => setState(() => index = value),
                itemBuilder: (context, i) {
                  final wallet = wallets[i];
                  return AnimatedScale(scale: index == i ? 1 : .94,
                    duration: const Duration(milliseconds: 180),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
                      child: Center(child: BankCardPreview(
                        name: wallet.name, style: wallet.cardStyle ?? (wallet.type == 'Bank' ? 'Blue' : 'Titanium'),
                        preset: CardCatalog.byId(wallet.cardPreset), type: wallet.type,
                        balance: widget.summary.walletBalance(wallet.name), hideBalance: hidden))),
                  );
                })),
              Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 20), child: Row(
                mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(tooltip: 'Dompet sebelumnya', color: Colors.white70,
                    onPressed: index == 0 ? null : () => controller.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut),
                    icon: const Icon(Icons.chevron_left, size: 20)),
                  Flexible(child: Text('${index + 1} / ${wallets.length}  ·  ${chosen.name}', maxLines: 1,
                    overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12))),
                  IconButton(tooltip: 'Dompet berikutnya', color: Colors.white70,
                    onPressed: index >= wallets.length - 1 ? null : () => controller.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut),
                    icon: const Icon(Icons.chevron_right, size: 20)),
                ])),
            ],
            Material(color: surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 350),
                child: Padding(padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(child: Container(width: 36, height: 4,
                      decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(3)))),
                    const SizedBox(height: 18),
                    Row(children: [
                      Expanded(child: Text(chosen == null ? 'Aktivitas' : 'Aktivitas ${chosen.name}',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -.5))),
                      if (chosen != null && !hidden) TextButton(onPressed: () => widget.onDetail(chosen), child: const Text('Lihat semua')),
                      if (chosen != null && chosen.type == 'Bank' && widget.onStyle != null)
                        IconButton(tooltip: 'Ubah desain kartu', onPressed: () => widget.onStyle!(chosen), icon: const Icon(Icons.more_horiz)),
                    ]),
                    if (chosen != null) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        _WalletAction('Catat', Icons.add_rounded, () => widget.onRecord(chosen), primary: true),
                        _WalletAction('Transfer', Icons.swap_horiz, widget.onTransfer == null ? null : () => widget.onTransfer!(chosen)),
                        _WalletAction('Rutin', Icons.repeat_rounded, widget.onRecurring),
                        _WalletAction('Laporan', Icons.pie_chart_outline, widget.onAnalytics),
                      ]),
                      const SizedBox(height: 20),
                    ],
                    if (hidden) const Padding(padding: EdgeInsets.symmetric(vertical: 28),
                      child: Text('Nominal dan aktivitas disembunyikan.', textAlign: TextAlign.center))
                    else if (rows.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 28),
                      child: Text('Belum ada aktivitas di dompet ini.', textAlign: TextAlign.center))
                    else TransactionList(entries: rows.take(6).toList(), onEdit: widget.onEdit, onDelete: widget.onDelete),
                    if (!hidden && widget.extra != null) ...[
                      const SizedBox(height: 22), const Divider(), const SizedBox(height: 12), widget.extra!,
                    ],
                  ]),
                ),
              ),
            ),
          ],
        )),
      ));
    });
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction(this.label, this.icon, this.onTap, {this.primary = false});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16),
      child: Opacity(opacity: onTap == null ? .4 : 1, child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(
            shape: BoxShape.circle, color: primary ? const Color(0xFFBBD5FF) : scheme.surfaceContainerHighest.withValues(alpha: .7)),
            child: Icon(icon, size: 23, color: primary ? const Color(0xFF17243A) : scheme.onSurface)),
          const SizedBox(height: 7), Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
        ]),
      )),
    ));
  }
}
