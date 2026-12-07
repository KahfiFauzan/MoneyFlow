import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../domain/financing_plan.dart';
import 'financing_editor.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/workspace_motion.dart';

class FinancingPage extends StatefulWidget {
  const FinancingPage({super.key, required this.plans, required this.onSave,
    required this.onPaid, required this.onRemove, this.onRecurring, this.onAssistant,
    this.preview = false, this.reminderSettings,this.embedded=false});
  final List<FinancingPlan> plans;
  final Future<void> Function(FinancingPlan) onSave,onPaid,onRemove;
  final VoidCallback? onRecurring,onAssistant;
  final bool preview,embedded;
  final Widget? reminderSettings;
  @override
  State<FinancingPage> createState() => _FinancingPageState();
}
enum _Filter { active, overdue, complete, all }

class _FinancingPageState extends State<FinancingPage> {
  _Filter filter = _Filter.active;
  bool busy = false;

  Future<void> confirm(FinancingPlan plan, bool remove) async {
    if (busy) return;
    final next = plan.next;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(remove ? 'Hapus catatan?' : 'Tandai angsuran sudah dibayar?'),
      content: Text(remove ? 'Catatan ${plan.name} akan dihapus. Transaksi dompet tidak diubah.' :
        'Angsuran ke-${next?.number}: ${idr(next?.amount ?? 0)}. '
        'Ini hanya pencatatan pembayaran yang sudah kamu lakukan, bukan pembayaran ke provider. Saldo dompet tidak otomatis dikurangi.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx,false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(ctx,true),
          child: Text(remove ? 'Hapus' : 'Sudah dibayar')),
      ]));
    if (confirmed != true || !mounted || busy) return;
    setState(() => busy = true);
    try {
      if (remove) { await widget.onRemove(plan); }
      else { await widget.onPaid(plan); }
      if (mounted) notify(context, remove ? 'Catatan dihapus.' : 'Pembayaran dicatat.');
    } catch (_) {
      if (mounted) notify(context,'Gagal menyimpan. Periksa koneksi atau muat ulang daftar.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final now = DateTime.now();
    final plans = orderedFinancing(widget.plans);
    final active = plans.where((p) => !p.complete).toList();
    final total = active.fold<int>(0,(sum,p) => sum + p.remainingPayment);
    final overdue = active.where((p) => p.overdue(now)).length;
    final due = dueWithin(active,now,30);
    final visible = plans.where((p) => switch (filter) {
      _Filter.active => !p.complete, _Filter.overdue => p.overdue(now),
      _Filter.complete => p.complete, _Filter.all => true,
    }).toList();
    final summary = FrostedSurface(radius:16,tintOpacity:.97,blurSigma:12,liquid:true,padding:const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(context,'Sisa angsuran tercatat','Outstanding payments'), style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
        const SizedBox(height: 7),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(idr(total), style: TextStyle(fontSize: 30, color: colors.foreground,
            fontWeight: FontWeight.w600, letterSpacing: -.7))),
        const SizedBox(height: 12),
        Divider(height:1,color:colors.border),
        const SizedBox(height: 9),
        Text(tr(context,'Jatuh tempo 30 hari + lewat tempo','Due in 30 days + overdue'), style: TextStyle(fontSize: 12,color: colors.mutedForeground)),
        const SizedBox(height: 5),
        Text(idr(due), style: TextStyle(fontSize: 22,color: colors.foreground,fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Text('${active.length} aktif · $overdue terlambat', style: TextStyle(color: colors.mutedForeground,fontSize: 12)),
      ]));
    final actions = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      summary,
      const SizedBox(height: 12),
      if (widget.reminderSettings != null) widget.reminderSettings!,
      if (dueWithin(active,now,7)>0) ...[
        Text(tr(context,'Perlu perhatian dalam 7 hari (termasuk terlambat)','Due within 7 days (including overdue)'),style:const TextStyle(fontWeight:FontWeight.w600)),
        Text(idr(dueWithin(active,now,7))),const SizedBox(height:12),
      ],
      LayoutBuilder(builder:(context,b){
        final add=ShadButton(expands:true,height:44,enabled:!busy,
          onPressed:()=>openFinancingEditor(context,onSave:widget.onSave),
          child:FittedBox(fit:BoxFit.scaleDown,child:Text(tr(context,'+ Tambah tagihan','+ Add installment'))));
        final calculate=ShadButton.outline(expands:true,height:44,
          onPressed:()=>openFinancingEditor(context,onSave:widget.onSave,simulationOnly:true),
          child:FittedBox(fit:BoxFit.scaleDown,child:Row(mainAxisSize:MainAxisSize.min,children:[
            const Icon(Icons.calculate_outlined,size:17),const SizedBox(width:5),Text(tr(context,'Simulasi cicilan','Installment calculator')),
          ])));
        return Row(children:[Expanded(child:add),const SizedBox(width:8),Expanded(child:calculate)]);
      }),
      if(widget.onRecurring!=null||widget.onAssistant!=null)
        Wrap(spacing:8,children:[
          if(widget.onRecurring!=null) TextButton(onPressed:widget.onRecurring,child:Text(tr(context,'Langganan rutin','Subscriptions'))),
          if(widget.onAssistant!=null) TextButton(onPressed:widget.onAssistant,child:Text(tr(context,'Buka Asisten','Open Assistant'))),
        ]),
      const SizedBox(height: 12),
      Text(widget.preview ? 'Data contoh. Semua perubahan hanya berlaku dalam sesi demo.' :
        'Pencatatan manual. Tidak terhubung ke akun PayLater, Pegadaian, atau bank.',
        style: TextStyle(fontSize: 12, color: colors.mutedForeground, height: 1.4)),
    ]);
    String group(FinancingPlan plan){
      if(plan.provider=='Cicil Emas Pegadaian')return 'Cicilan emas Pegadaian';
      if(plan.provider.toLowerCase().contains('paylater')||const ['Kredivo','Akulaku'].contains(plan.provider))return 'PayLater';
      return 'Cicilan lainnya';
    }
    final list = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionTitle('Rencana pembayaran'),
      const SizedBox(height: 9),
      Wrap(spacing: 6,runSpacing: 6,children: [
        for (final (value,label) in [(_Filter.active,'Aktif'),(_Filter.overdue,'Terlambat'),
          (_Filter.complete,'Lunas'),(_Filter.all,'Semua')])
          ChoiceChip(label: Text(label),selected: filter == value,
            onSelected: (_) => setState(() => filter = value)),
      ]),
      const SizedBox(height: 12),
      if (visible.isEmpty) const EmptyState('Belum ada catatan dalam pilihan ini.'),
      for(final label in ['PayLater','Cicilan emas Pegadaian','Cicilan lainnya'])
        if(visible.any((p)=>group(p)==label))...[
          Padding(padding:const EdgeInsets.fromLTRB(2,8,2,10),child:Text('$label (${visible.where((p)=>group(p)==label).length})',
            style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600))),
          for(final plan in visible.where((p)=>group(p)==label))
            Padding(padding:const EdgeInsets.only(bottom:10),child:_PlanTile(plan:plan,now:now,
              busy:busy,onPaid:()=>confirm(plan,false),onRemove:()=>confirm(plan,true),
              onEdit:plan.paid==0?()=>openFinancingEditor(context,onSave:widget.onSave,existing:plan):null)),
        ],
    ]);
    return LayoutBuilder(builder: (context,bounds) => ListView(
      padding: EdgeInsets.fromLTRB(bounds.maxWidth >= 720 ? 24 : 16,20,
        bounds.maxWidth >= 720 ? 24 : 16,32),
      children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.embedded?tr(context,'Cicilan','Installments'):tr(context,'Tagihan & cicilan','Bills & installments'),style:const TextStyle(fontSize:21,fontWeight:FontWeight.w600)),
          const SizedBox(height: 5),
          Text(tr(context,'Kelola kewajiban dan rencanakan pembayaran.','Manage obligations and plan payments.'),style: TextStyle(color: colors.mutedForeground,fontSize: 13)),
          const SizedBox(height: 18),
          if (bounds.maxWidth >= 760)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 4,child: actions),const SizedBox(width: 22),Expanded(flex: 7,child: list),
            ])
          else ...[actions,const SizedBox(height: 24),list],
        ])))],
    ));
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan,required this.now,required this.busy,
    required this.onPaid,required this.onRemove,this.onEdit});
  final FinancingPlan plan;
  final DateTime now;
  final bool busy;
  final VoidCallback onPaid,onRemove;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final next = plan.next;
    final late = plan.overdue(now);
    final state = plan.complete ? 'Lunas' : late ? 'Terlambat' : 'Aktif';
    final accent = late ? colors.destructive : colors.primary;
    return Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start,children: [
        Container(width:42,height:42,decoration:BoxDecoration(color:colors.accent,
          borderRadius:BorderRadius.circular(11)),child:Icon(plan.grams != null ||
          plan.provider == 'Cicil Emas Pegadaian' ? Icons.savings_outlined : Icons.receipt_long_outlined,
          color:colors.primary,size:22)),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(plan.name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)),
          Text(plan.provider,style:TextStyle(color:colors.mutedForeground,fontSize:12)),
        ])),
        const SizedBox(width:5),
        Text(state,style:TextStyle(color:accent,fontSize:12,fontWeight:FontWeight.w600)),
        PopupMenuButton<String>(tooltip:'Opsi tagihan',onSelected:(value) {
          if (value == 'edit') onEdit?.call();
          if (value == 'remove') onRemove();
        },enabled:!busy,itemBuilder:(_)=>[
          if(onEdit != null) const PopupMenuItem(value:'edit',child:Text('Ubah rencana')),
          const PopupMenuItem(value:'remove',child:Text('Hapus catatan')),
        ]),
      ]),
      const SizedBox(height:12),
      Text(next == null ? 'Seluruh angsuran tercatat lunas' : idr(next.amount),
        style:const TextStyle(fontSize:23,fontWeight:FontWeight.w600)),
      if(next != null) Text('Jatuh tempo ${dateLabel(next.due)}',style:TextStyle(fontSize:12,color:accent)),
      const SizedBox(height:12),
      TweenAnimationBuilder<double>(tween:Tween(begin:0.0,end:plan.paid/plan.months),
        duration:motionDuration(context,350),curve:Curves.easeOutCubic,
        builder:(context,value,_)=>LinearProgressIndicator(value:value,backgroundColor:colors.muted,color:colors.primary)),
      const SizedBox(height:6),
      Row(children:[
        Expanded(child:Text('${plan.paid}/${plan.months} angsuran',style:TextStyle(fontSize:12,color:colors.mutedForeground))),
        Flexible(child:Text('Sisa ${idr(plan.remainingPayment)}',textAlign:TextAlign.end,
          style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600))),
      ]),
      Material(type: MaterialType.transparency, child: ExpansionTile(tilePadding:EdgeInsets.zero,childrenPadding:EdgeInsets.zero,
        expansionAnimationStyle:AnimationStyle(duration:motionDuration(context,260),reverseDuration:motionDuration(context,190),curve:Curves.easeOutCubic,reverseCurve:Curves.easeInOut),
        title:const Text('Detail & jadwal',style:TextStyle(fontSize:13,fontWeight:FontWeight.w500)),
        children:[
          _Detail('Pokok tersisa',plan.remainingPrincipal == null ? 'Tidak diketahui' : idr(plan.remainingPrincipal!)),
          _Detail('Bunga',plan.isManual ? 'Tidak diketahui' : '${plan.rate.toStringAsFixed(2)}% ${plan.period.label.toLowerCase()} · ${plan.method.label}'),
          _Detail('Total bunga',plan.totalInterest == null ? 'Tidak diketahui' : idr(plan.totalInterest!)),
          if(plan.grams != null) _Detail('Berat emas','${plan.grams} gram'),
          const Divider(),
          for(final installment in plan.schedule)
            _Detail('${installment.number}. ${dateLabel(installment.due)}${installment.number <= plan.paid ? ' · Lunas' : ''}',installment.principal == null ? idr(installment.amount) : '${idr(installment.amount)}\nPokok ${idr(installment.principal!)} · Bunga ${idr(installment.interest!)} · Biaya ${idr(installment.serviceFee)}'),
        ])),
      if(next != null) ShadButton.outline(expands:true,height:42,enabled:!busy,onPressed:onPaid,
        child:FittedBox(fit:BoxFit.scaleDown,child:Text(tr(context,'Tandai sudah dibayar','Mark as paid')))),
    ]));
  }
}
class _Detail extends StatelessWidget {
  const _Detail(this.label,this.value);
  final String label,value;
  @override
  Widget build(BuildContext context) => Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Expanded(child:Text(label,style:const TextStyle(fontSize:12))),
      const SizedBox(width:8),
      Flexible(child:Text(value,textAlign:TextAlign.end,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w500))),
    ]));
}
