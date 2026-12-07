import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/adaptive_date_picker.dart';
import '../domain/finance_entry.dart';
import '../domain/quick_entry.dart';
import 'amount_keypad.dart';

Future<void> openQuickEntry(BuildContext context, {
  required List<String> wallets, required Future<void> Function(TransactionDraft) onSave,
  List<FinanceEntry> recent = const [], FinanceEntry? entry,
  String? initialWallet, DateTime? initialDate, bool transfer = false,
}) => pushFeature<void>(context, (_) => QuickEntryPage(wallets: wallets, recent: recent, entry: entry,
    initialWallet: initialWallet, initialDate: initialDate, transfer: transfer, onSave: onSave));

class QuickEntryPage extends StatefulWidget {
  const QuickEntryPage({super.key, required this.wallets, required this.onSave,
    this.recent = const [], this.entry, this.initialWallet, this.initialDate, this.transfer = false});
  final List<String> wallets;
  final List<FinanceEntry> recent;
  final FinanceEntry? entry;
  final String? initialWallet;
  final DateTime? initialDate;
  final bool transfer;
  final Future<void> Function(TransactionDraft) onSave;

  @override
  State<QuickEntryPage> createState() => _QuickEntryPageState();
}

class _QuickEntryPageState extends State<QuickEntryPage> {
  late final note = TextEditingController(text: widget.entry?.title ?? '');
  late final names = {...widget.wallets, if (widget.entry != null) widget.entry!.wallet}.toList();
  late String wallet = widget.entry?.wallet ??
    (names.contains(widget.initialWallet) ? widget.initialWallet! : names.firstOrNull ?? '');
  late EntryMode mode = widget.transfer && names.length > 1 ? EntryMode.transfer
    : widget.entry?.isIncome == true ? EntryMode.income : EntryMode.expense;
  late DateTime date = widget.entry?.date ?? widget.initialDate ?? DateTime.now();
  late String expression = widget.entry?.amount.abs().round().toString() ?? '';
  late String category = widget.entry?.category ?? defaultCategory();
  String? target;
  String? error;
  bool busy = false;
  late bool details = widget.entry != null;

  List<String> get recent => recentCategories(widget.recent, mode, wallet: wallet, now: DateTime.now());
  String defaultCategory() => recent.firstOrNull ?? entryCategories(mode).first;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void changeMode(EntryMode value) {
    if (busy || value == mode || (value == EntryMode.transfer && (names.length < 2 || widget.entry != null))) return;
    setState(() {
      mode = value;
      category = defaultCategory();
      target = null;
      error = null;
    });
  }

  void keyPressed(String key) {
    if (busy) return;
    setState(() {
      error = null;
      if (key == 'C') {
        expression = '';
      } else if (key == '⌫') {
        if (expression.isNotEmpty) expression = expression.substring(0, expression.length - 1);
      } else if (RegExp(r'^[0-9]$').hasMatch(key)) {
        final last = expression.split(RegExp(r'[+−×÷]')).last;
        if (expression.length < 64 && last.length < 12) {
          if (last == '0') {
            expression = '${expression.substring(0, expression.length - 1)}$key';
          } else {
            expression += key;
          }
        }
      } else if (expression.isNotEmpty && expression.length < 64) {
        if (RegExp(r'[+−×÷]$').hasMatch(expression)) {
          expression = '${expression.substring(0, expression.length - 1)}$key';
        } else {
          expression += key;
        }
      }
    });
  }

  Future<void> save() async {
    if (busy) return;
    final amount = calculateRupiah(expression);
    if (amount == null || wallet.isEmpty || (mode == EntryMode.transfer && (target == null || target == wallet))) {
      setState(() => error = amount == null ? 'Masukkan nominal yang valid, lebih dari Rp 0.'
        : 'Pilih dompet sumber dan tujuan yang berbeda.');
      return;
    }
    final title = note.text.trim().isEmpty ? category : note.text.trim();
    if (title.length > 120) {
      setState(() => error = 'Judul maksimal 120 karakter.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { busy = true; error = null; });
    try {
      await widget.onSave(TransactionDraft(mode: mode, amount: amount,
        title: mode == EntryMode.transfer ? 'Transfer ke $target' : title,
        category: mode == EntryMode.transfer ? 'Transfer' : category,
        wallet: wallet, target: target, date: date, id: widget.entry?.id));
      if (mounted) {
        setState(() => busy = false);
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Transaksi belum dapat disimpan. Periksa koneksi, lalu coba lagi.';
        });
      }
    }
  }

  Widget select(String label, List<String> choices, String? value, ValueChanged<String> change) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      const SizedBox(height: 5),
      Semantics(button: true, label: '$label: ${value ?? 'Pilih'}',
        child: Material(color: colors.card, borderRadius: BorderRadius.circular(10),
          child: InkWell(borderRadius: BorderRadius.circular(10),
            onTap: busy || choices.isEmpty ? null : () async {
              final selected = await showModalBottomSheet<String>(context: context,
                showDragHandle: false, useSafeArea: true, isScrollControlled: true,
                sheetAnimationStyle:sheetMotion(context),backgroundColor:Colors.transparent,
                builder: (sheet) => FrostedSurface(radius:26,tintOpacity:.86,blurSigma:22,liquid:true,child:Material(type:MaterialType.transparency,child:SafeArea(top: false, child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .65),
                  child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      Padding(padding: const EdgeInsets.only(bottom: 10),
                        child: Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600))),
                      for (final option in choices)
                        ListTile(contentPadding: EdgeInsets.zero, title: Text(option),
                          trailing: value == option ? const Icon(Icons.check_rounded) : null,
                          onTap: () => Navigator.pop(sheet, option)),
                    ]))))));
              if (mounted && !busy && selected != null) {
                change(selected);
              }
            },
            child: Container(height: 46, padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                if(label.toLowerCase().contains('dompet')) ...[Icon(Icons.account_balance_wallet_outlined,size:19,color:colors.primary),const SizedBox(width:8)],
                Expanded(child: Text(value == null || value.isEmpty ? 'Pilih' : value, maxLines: 1, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Icon(Icons.expand_more_rounded, size: 18, color: colors.mutedForeground),
              ])),
          ),
        )),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final amount = calculateRupiah(expression);
    final isTransfer = mode == EntryMode.transfer;
    final categories = {...entryCategories(mode), ...recent, category}.toList();
    final hasOperators = RegExp(r'[+−×÷]').hasMatch(expression);
    final modes = EntryMode.values.where((m) =>
      m != EntryMode.transfer || (widget.entry == null && names.length > 1)).toList();
    return PopScope(canPop: !busy, child: Scaffold(
      appBar: AppBar(title: Text(widget.entry == null ? 'Catat transaksi' : 'Ubah transaksi'),
        leading: IconButton(tooltip: 'Batal', onPressed: busy ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded))),
      body: SafeArea(top: false, child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(children: [
          Expanded(child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              // One moving indicator, not two button styles that jump on tap.
              Container(height:48,padding:const EdgeInsets.all(4),
                decoration:BoxDecoration(color:colors.muted,borderRadius:BorderRadius.circular(15)),
                child:LayoutBuilder(builder:(context,bounds){
                  final slot=bounds.maxWidth/modes.length;
                  final index=modes.indexOf(mode).clamp(0,modes.length-1);
                  return Stack(children:[
                    AnimatedPositioned(key:const ValueKey('entry-mode-indicator'),
                      duration:motionDuration(context,280),curve:Curves.easeOutQuart,
                      left:slot*index,top:0,bottom:0,width:slot,
                      child:DecoratedBox(decoration:BoxDecoration(color:colors.primary,
                        borderRadius:BorderRadius.circular(11)))),
                    Positioned.fill(child:Material(type:MaterialType.transparency,child:Row(children:[
                      for(final choice in modes)Expanded(child:Semantics(button:true,selected:choice==mode,
                        child:PressMotion(enabled:!busy,child:InkWell(
                          onTap:busy?null:()=>changeMode(choice),borderRadius:BorderRadius.circular(11),
                          child:Center(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),
                            child:FittedBox(fit:BoxFit.scaleDown,child:Text(choice.label,style:TextStyle(
                              fontSize:13,fontWeight:FontWeight.w600,color:choice==mode?colors.primaryForeground:colors.foreground))))))))),
                    ]))),
                  ]);
                })),
              const SizedBox(height: 18),
              Text('Nominal', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
              const SizedBox(height: 5),
              Semantics(liveRegion: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Text(amount == null ? expression.isEmpty ? 'Rp 0' : 'Rp —' : idr(amount),
                  key: const ValueKey('quick-entry-amount'),
                  style: TextStyle(color: colors.foreground, fontSize: 38, fontWeight: FontWeight.w600,
                    letterSpacing: -.9, fontFeatures: const [ui.FontFeature.tabularFigures()])))),
              if (hasOperators) Padding(padding: const EdgeInsets.only(top: 4),
                child: Text(expression, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: colors.mutedForeground,
                    fontFeatures: const [ui.FontFeature.tabularFigures()]))),
              const SizedBox(height: 12),
              if (!isTransfer && recent.isNotEmpty) ...[
                Text('Kategori terakhir', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
                const SizedBox(height: 5),
                Wrap(spacing: 5, runSpacing: 5, children: [
                  for (final item in recent)
                    if (item == category)
                      ShadButton(height: 36, padding: const EdgeInsets.symmetric(horizontal: 10),
                        enabled: !busy, onPressed: () => setState(() => category = item),
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 140),
                          child: Text(item, maxLines: 1, overflow: TextOverflow.ellipsis)))
                    else
                      ShadButton.outline(height: 36, padding: const EdgeInsets.symmetric(horizontal: 10),
                        enabled: !busy, onPressed: () => setState(() => category = item),
                        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 140),
                          child: Text(item, maxLines: 1, overflow: TextOverflow.ellipsis))),
                ]),
                const SizedBox(height: 10),
              ],
              AnimatedSize(duration:motionDuration(context,280),curve:Curves.easeOutCubic,alignment:Alignment.topCenter,child:LayoutBuilder(builder: (context, bounds) {
                final source = select(isTransfer ? 'Dari dompet' : 'Dompet', names, wallet,
                  (value) => setState(() {
                    wallet = value;
                    if (target == wallet) target = null;
                  }));
                final destination = isTransfer
                  ? select('Ke dompet', names.where((n) => n != wallet).toList(), target,
                      (value) => setState(() => target = value))
                  : select('Kategori', categories, category, (value) => setState(() => category = value));
                // ShadSelect has an intrinsic minimum; do not force two controls
                // into narrow mobile columns.
                return bounds.maxWidth >= 500
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: source), const SizedBox(width: 12), Expanded(child: destination)])
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      source, const SizedBox(height: 8), destination]);
              })),
              const SizedBox(height: 15),
              AmountKeypad(onKey: keyPressed, enabled: !busy),
              if (hasOperators)
                _EntryAction(
                  label: '= Gunakan hasil',
                  icon: Icons.calculate_outlined,
                  onTap: !busy && amount != null
                    ? () => setState(() => expression = amount.toString()) : null,
                ),
              const Divider(height: 1),
              _EntryAction(
                label: 'Ubah tanggal',
                detail: dateLabel(date),
                icon: Icons.calendar_today_outlined,
                onTap: busy ? null : () async {
                  final value = await pickBillingDate(context, date, firstYear: 1970);
                  if (mounted && value != null) {
                    setState(() => date = value);
                  }
                },
              ),
              if (!isTransfer) ...[
                _EntryAction(
                  label: details ? 'Sembunyikan judul' : 'Tambah judul (opsional)',
                  icon: details ? Icons.expand_less : Icons.add_rounded,
                  onTap: busy ? null : () => setState(() => details = !details),
                ),
                AnimatedSize(duration:motionDuration(context,260),curve:Curves.easeOutCubic,alignment:Alignment.topCenter,
                  child:details?ShadInput(controller:note,enabled:!busy,placeholder:const Text('Contoh: Makan siang')):const SizedBox.shrink()),
              ] else
                Text('Transfer hanya memindahkan saldo yang tercatat di MoneyFlow.',
                  style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
            ],
          )),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (error != null) Padding(padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(liveRegion: true, child: Text(error!,
                  style: TextStyle(fontSize: 12, color: colors.destructive)))),
              ShadButton(expands: true, height: 48, enabled: !busy && names.isNotEmpty,
                onPressed: save, child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text(busy ? 'Menyimpan...' : 'Simpan transaksi', maxLines: 1))),
            ])),
        ]),
      ))),
    ));
  }
}

/// Secondary actions have an explicitly bounded row and may grow vertically
/// for long labels. Shadcn supplies the palette; the primary button and keypad
/// still use ShadButton. Avoid putting intrinsically wide text inside its
/// internal unconstrained button row.
class _EntryAction extends StatelessWidget {
  const _EntryAction({required this.label, required this.icon, required this.onTap,
    this.detail});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = onTap == null ? colors.mutedForeground : colors.foreground;
    return Semantics(button: true, enabled: onTap != null,
      child: Material(color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              child: Row(children: [
                Icon(icon, color: foreground, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, children: [
                    Text(label, style: TextStyle(color: foreground, fontSize: 14,
                      fontWeight: FontWeight.w500)),
                    if (detail != null) Text(detail!, style: TextStyle(
                      color: colors.mutedForeground, fontSize: 12)),
                  ])),
                if (detail != null) Icon(Icons.chevron_right_rounded,
                  color: colors.mutedForeground, size: 18),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
