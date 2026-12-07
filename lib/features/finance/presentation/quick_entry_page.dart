import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/horizontal_drag_region.dart';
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
  ValueChanged<String>? onSubscription, VoidCallback? onInstallment,
}) async {
  final destination=await pushFeature<({String wallet,String kind})>(context, (_) => QuickEntryPage(
    wallets:wallets,recent:recent,entry:entry,initialWallet:initialWallet,initialDate:initialDate,
    transfer:transfer,onSave:onSave,canOpenSubscription:onSubscription!=null,canOpenInstallment:onInstallment!=null));
  if(!context.mounted||destination==null)return;
  if(destination.kind=='subscription')onSubscription?.call(destination.wallet);
  if(destination.kind=='installment')onInstallment?.call();
}

class QuickEntryPage extends StatefulWidget {
  const QuickEntryPage({super.key, required this.wallets, required this.onSave,
    this.recent = const [], this.entry, this.initialWallet, this.initialDate, this.transfer = false,
    this.canOpenSubscription=false,this.canOpenInstallment=false});
  final List<String> wallets;
  final List<FinanceEntry> recent;
  final FinanceEntry? entry;
  final String? initialWallet;
  final DateTime? initialDate;
  final bool transfer,canOpenSubscription,canOpenInstallment;
  final Future<void> Function(TransactionDraft) onSave;

  @override
  State<QuickEntryPage> createState() => _QuickEntryPageState();
}

class _QuickEntryPageState extends State<QuickEntryPage> {
  late final note = TextEditingController(text: widget.entry?.title ?? '');
  late final names = {...widget.wallets, if (widget.entry != null) widget.entry!.wallet}.toList();
  late String wallet = widget.entry?.wallet ??
    (names.contains(widget.initialWallet) ? widget.initialWallet! : '');
  late bool choosing=widget.entry==null && !(widget.transfer&&names.contains(widget.initialWallet));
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

  void chooseType(EntryMode value,{String? categoryOverride}) {
    if(wallet.isEmpty||busy||(value==EntryMode.transfer&&names.length<2))return;
    setState((){
      mode=value;
      category=categoryOverride??defaultCategory();
      target=null;
      error=null;
      choosing=false;
    });
  }

  Widget steps(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    return Row(children:[
      for(final (number,label,active) in [(1,'Dompet & jenis',choosing),(2,'Detail transaksi',!choosing)]) ...[
        if(number==2) Expanded(child:Container(height:1,margin:const EdgeInsets.symmetric(horizontal:8),color:c.border)),
        Flexible(flex:2,child:Row(children:[
          Container(width:24,height:24,decoration:BoxDecoration(
            color:active?c.primary:c.muted,borderRadius:BorderRadius.circular(12)),
            alignment:Alignment.center,child:Text('$number',style:TextStyle(fontSize:11,fontWeight:FontWeight.w600,
              color:active?c.primaryForeground:c.mutedForeground))),
          const SizedBox(width:5),
          Flexible(child:Text(label,maxLines:2,style:TextStyle(fontSize:11,fontWeight:active?FontWeight.w600:FontWeight.w400,
            color:active?c.foreground:c.mutedForeground))),
        ])),
      ],
    ]);
  }

  Widget choosePage(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final choices=<({String id,String title,String detail,IconData icon,VoidCallback? action})>[
      (id:'expense',title:'Pengeluaran',detail:'Belanja, makan, transportasi',icon:Icons.shopping_bag_outlined,action:()=>chooseType(EntryMode.expense)),
      (id:'income',title:'Pemasukan',detail:'Gaji, bonus, freelance',icon:Icons.south_west_rounded,action:()=>chooseType(EntryMode.income)),
      (id:'transfer',title:'Transfer',detail:'Pindah saldo antar dompet',icon:Icons.swap_horiz_rounded,
        action:names.length>1?()=>chooseType(EntryMode.transfer):null),
      (id:'bill',title:'Tagihan',detail:'Listrik, pulsa, internet',icon:Icons.receipt_long_outlined,action:()=>chooseType(EntryMode.expense,categoryOverride:'Tagihan')),
      if(widget.canOpenSubscription)
        (id:'subscription',title:'Langganan',detail:'Atur pembayaran rutin',icon:Icons.repeat_rounded,
          action:()=>Navigator.pop(context,(wallet:wallet,kind:'subscription'))),
      if(widget.canOpenInstallment)
        (id:'installment',title:'Cicilan',detail:'PayLater, emas, pinjaman',icon:Icons.calendar_month_outlined,
          action:()=>Navigator.pop(context,(wallet:wallet,kind:'installment'))),
      (id:'other',title:'Lainnya',detail:'Catatan pengeluaran lain',icon:Icons.more_horiz_rounded,
        action:()=>chooseType(EntryMode.expense,categoryOverride:'Lainnya')),
    ];
    return ListView(padding:const EdgeInsets.fromLTRB(16,12,16,24),children:[
      steps(context),
      const SizedBox(height:22),
      Text('Pilih dompet / kartu',style:TextStyle(fontSize:18,fontWeight:FontWeight.w600,color:c.foreground)),
      const SizedBox(height:5),
      Text('Pilih sumber atau penerima dana sebelum mencatat.',style:TextStyle(fontSize:12,color:c.mutedForeground)),
      const SizedBox(height:12),
      if(names.isEmpty)Text('Belum ada dompet. Tambahkan dompet dari halaman Dompet.',style:TextStyle(color:c.mutedForeground))
      else HorizontalDragRegion(child:SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
        for(final name in names)Padding(padding:const EdgeInsets.only(right:8),child:Semantics(
          button:true,selected:wallet==name,child:PressMotion(child:Material(
            color:wallet==name?c.primary:c.card,borderRadius:BorderRadius.circular(13),
            child:InkWell(key:ValueKey('entry-wallet-$name'),borderRadius:BorderRadius.circular(13),
              onTap:()=>setState((){wallet=name;target=null;error=null;}),
              child:Container(width:126,padding:const EdgeInsets.all(12),
                decoration:BoxDecoration(border:Border.all(color:wallet==name?c.primary:c.border),borderRadius:BorderRadius.circular(13)),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Row(children:[
                    Icon(Icons.account_balance_wallet_outlined,size:22,color:wallet==name?c.primaryForeground:c.primary),
                    const Spacer(),
                    if(wallet==name)Icon(Icons.check_circle,size:18,color:c.primaryForeground),
                  ]),
                  const SizedBox(height:14),
                  Text(name,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,
                    color:wallet==name?c.primaryForeground:c.foreground)),
                ]),
              ),
            ),
          ),
        ))),
      ]))),
      const SizedBox(height:24),
      Text('Pilih jenis transaksi',style:TextStyle(fontSize:18,fontWeight:FontWeight.w600,color:c.foreground)),
      const SizedBox(height:5),
      Text(wallet.isEmpty?'Pilih dompet dahulu.':'Dompet terpilih: $wallet',style:TextStyle(fontSize:12,color:c.mutedForeground)),
      const SizedBox(height:12),
      LayoutBuilder(builder:(context,b){
        final width=(b.maxWidth-8)/2;
        return Wrap(spacing:8,runSpacing:8,children:[
          for(final item in choices)SizedBox(width:width,child:Semantics(button:true,
            enabled:wallet.isNotEmpty&&item.action!=null,child:PressMotion(enabled:wallet.isNotEmpty&&item.action!=null,
              child:Material(color:c.card,borderRadius:BorderRadius.circular(13),child:InkWell(
                key:ValueKey('entry-type-${item.id}'),borderRadius:BorderRadius.circular(13),
                onTap:wallet.isEmpty?null:item.action,
                child:Opacity(opacity:wallet.isEmpty||item.action==null ? .48 : 1,
                  child:Container(padding:const EdgeInsets.all(11),
                    decoration:BoxDecoration(border:Border.all(color:c.border),borderRadius:BorderRadius.circular(13)),
                    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Row(children:[
                        Container(width:32,height:32,decoration:BoxDecoration(color:c.accent,borderRadius:BorderRadius.circular(9)),
                          child:Icon(item.icon,size:20,color:c.primary)),
                        const Spacer(),Icon(Icons.chevron_right_rounded,size:17,color:c.mutedForeground),
                      ]),
                      const SizedBox(height:8),
                      Text(item.title,style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:c.foreground)),
                      const SizedBox(height:3),
                      Text(item.detail,style:TextStyle(fontSize:11,height:1.25,color:c.mutedForeground),maxLines:2,overflow:TextOverflow.ellipsis),
                    ]),
                  ),
                ),
              )),
            ),
          )),
        ]);
      }),
      const SizedBox(height:15),
      Text('Langganan dan cicilan membuka pengelolaan jadwal, bukan langsung mengurangi saldo.',style:TextStyle(fontSize:11,color:c.mutedForeground,height:1.4)),
    ]);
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
        leading: IconButton(tooltip: !choosing&&widget.entry==null?'Kembali':'Batal', onPressed:busy?null:(){
          if(!choosing&&widget.entry==null){setState(()=>choosing=true);}else{Navigator.pop(context);}
        },icon:Icon(!choosing&&widget.entry==null?Icons.arrow_back_rounded:Icons.close_rounded))),
      body: SafeArea(top: false, child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: choosing?EntranceMotion(child:choosePage(context)):Column(children: [
          Expanded(child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              if(widget.entry==null)...[steps(context),const SizedBox(height:15),
                Row(children:[Expanded(child:Text('$wallet · ${mode.label}',style:TextStyle(fontSize:16,fontWeight:FontWeight.w600,color:colors.foreground))),
                  TextButton(onPressed:busy?null:()=>setState(()=>choosing=true),child:const Text('Ubah'))]),
              ],
              if(widget.entry!=null) Container(height:48,padding:const EdgeInsets.all(4),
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
