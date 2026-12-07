import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/action_feedback.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import '../../../shared/workspace_motion.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../domain/subscription.dart';
import 'service_mark.dart';
import 'subscription_editor.dart';
import '../../../shared/fintech_surface.dart';
import 'subscription_carousel.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key, required this.rows, required this.wallets,
    required this.onSave, required this.onActive, required this.onDelete, required this.onPaid, this.initialWallet,this.balances});
  final List<Subscription> rows;
  final List<String> wallets;
  final String? initialWallet;
  final Map<String,double>? balances;
  final Future<void> Function(Subscription) onSave, onDelete, onPaid;
  final Future<void> Function(Subscription, bool) onActive;

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  bool showPaused = false;
  bool busy = false;
  late String? walletFilter=widget.initialWallet;

  Future<bool> run(Future<void> Function() action, String success) async {
    if (busy) return false;
    setState(() => busy = true);
    try {
      await action();
      if (mounted) showActionFeedback(context,success);
      return true;
    } catch (_) {
      if (mounted) {
        showActionFeedback(context,tr(context,'Perubahan gagal disimpan. Periksa koneksi atau muat ulang jadwal.','Could not save. Check connection or reload.'),success:false);
      }
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> edit([Subscription? row]) async {
    final value = await openSubscriptionEditor(context, widget.wallets, existing: row, initialWallet:walletFilter);
    if (value != null && mounted) {
      await run(() => widget.onSave(value), 'Langganan tersimpan.');
    }
  }

  Future<void> details(Subscription row) async {
    if(busy)return;
    final english=MoneyFlowLanguage.maybeOf(context)?.english??false;
    final balance=widget.balances?[row.wallet];
    final action = await showModalBottomSheet<String>(
      context: context, useSafeArea: true, isScrollControlled: true, showDragHandle: false,
      backgroundColor: Colors.transparent,sheetAnimationStyle:sheetMotion(context),
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (sheet) => FrostedSurface(radius:24,tintOpacity:1,liquid:true,
        child:SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child:Container(width:32,height:4,decoration:BoxDecoration(color:ShadTheme.of(sheet).colorScheme.mutedForeground.withValues(alpha:.5),borderRadius:BorderRadius.circular(3)))),
          const SizedBox(height:12),
          Row(children: [
            ServiceMark(service: row.service), const SizedBox(width: 12),
            Expanded(child: Text(row.name, style: Theme.of(sheet).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600))),
            IconButton(tooltip:tr(context,'Tutup','Close'),onPressed:()=>Navigator.pop(sheet),icon:const Icon(CupertinoIcons.xmark,size:18)),
          ]),
          const SizedBox(height: 24),
          Text(idr(row.amount), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -1)),
          Text(billingCycleLabel(context,row.cycle.label)),
          const SizedBox(height: 20),
          if(row.lastPaidAt!=null)_PaidStamp(row:row),
          _DetailLine(tr(context,'Tagihan berikutnya','Next bill'), dateLabel(row.due,english:english)),
          _DetailLine(tr(context,'Dompet','Wallet'), row.wallet),
          if(balance!=null)_DetailLine(tr(context,'Saldo tercatat','Recorded balance'),idr(balance)),
          _DetailLine(tr(context,'Status','Status'), row.active ? tr(context,'Aktif','Active') : tr(context,'Dijeda','Paused')),
          const SizedBox(height: 16),
          if (row.active) ...[
            ShadButton(onPressed: () => Navigator.pop(sheet, 'paid'), child: Text(tr(context,'Catat pembayaran hari ini','Record payment today'))),
            const SizedBox(height: 8),
          ],
          ShadButton.outline(onPressed: () => Navigator.pop(sheet, 'edit'), child: Text(tr(context,'Ubah langganan','Edit subscription'))),
          TextButton(onPressed: () => Navigator.pop(sheet, 'pause'),
            child: Text(row.active ? tr(context,'Jeda pencatatan','Pause tracking') : tr(context,'Aktifkan kembali','Resume tracking'))),
          TextButton(onPressed: () => Navigator.pop(sheet, 'delete'),
            child: Text(tr(context,'Hapus catatan langganan','Delete subscription record'), style: TextStyle(color: Theme.of(sheet).colorScheme.error))),
        ]),
      ))),
    );
    if (!mounted || action == null || busy) return;
    if (action == 'edit') {
      await edit(row);
    } else if (action == 'pause') {
      await run(() => widget.onActive(row, !row.active), row.active ? 'Pencatatan dijeda.' : 'Pencatatan diaktifkan.');
    } else if (action == 'paid' || action == 'delete') {
      final paid = action == 'paid';
      final ok = await showDialog<bool>(context: context, builder: (dialog) => AlertDialog(
        title: Text(paid ? tr(context,'Konfirmasi pembayaran','Confirm payment') : tr(context,'Hapus catatan?','Delete record?')),
        content: paid?Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(tr(context,'Catat ${idr(row.amount)} dari ${row.wallet} untuk tagihan ${dateLabel(row.due)}.','Record ${idr(row.amount)} from ${row.wallet} for ${dateLabel(row.due,english:true)}.')),
          if(balance!=null)...[const SizedBox(height:10),_DetailLine(tr(context,'Saldo sebelum','Before'),idr(balance)),
            _DetailLine(tr(context,'Estimasi saldo setelah','Estimated after'),idr(balance-row.amount))],
          if(row.lastPaidAt!=null&&calendarDay(row.lastPaidAt!)==calendarDay(DateTime.now()))
            Padding(padding:const EdgeInsets.only(top:9),child:Text(tr(context,'Pembayaran lain sudah dicatat hari ini. Pastikan ini untuk periode berbeda.','Another payment was recorded today. Confirm this is a different billing period.'),style:TextStyle(color:Theme.of(dialog).colorScheme.error))),
          const SizedBox(height:10),Text(tr(context,'Ini pencatatan, bukan debit bank otomatis.','This records a payment; it does not debit a bank.')),
        ]):Text(tr(context,'Riwayat transaksi lama tetap tersimpan. Ini tidak membatalkan langganan pada penyedia layanan.','Transaction history remains. This does not cancel the service.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tr(context,'Batal','Cancel'))),
          ShadButton(onPressed: () => Navigator.pop(dialog, true), child: Text(paid ? tr(context,'Konfirmasi','Confirm') : tr(context,'Hapus','Delete'))),
        ],
      ));
      if (!mounted || ok != true) return;
      final okSaved=await run(() => paid ? widget.onPaid(row) : widget.onDelete(row),
        paid ? tr(context,'Pembayaran berhasil dicatat','Payment recorded') : tr(context,'Catatan langganan dihapus.','Subscription removed.'));
      if(paid&&okSaved&&mounted){
        await showDialog<void>(context:context,builder:(receipt)=>AlertDialog(
          icon:const Icon(CupertinoIcons.checkmark_circle_fill,color:Color(0xFF28966F),size:48),
          title:Text(tr(receipt,'Pembayaran tercatat','Payment recorded')),
          content:Column(mainAxisSize:MainAxisSize.min,children:[
            Text(row.name,style:const TextStyle(fontWeight:FontWeight.w600)),
            Text(idr(row.amount),style:const TextStyle(fontSize:28,fontWeight:FontWeight.w600)),
            const SizedBox(height:10),
            _DetailLine(tr(receipt,'Dompet','Wallet'),row.wallet),
            _DetailLine(tr(receipt,'Periode dibayar','Paid period'),dateLabel(row.due,english:english)),
            _DetailLine(tr(receipt,'Tagihan berikutnya','Next bill'),dateLabel(nextBillingDate(row.due,row.cycle,row.anchorDay),english:english)),
            if(balance!=null)_DetailLine(tr(receipt,'Estimasi saldo setelah','Estimated after'),idr(balance-row.amount)),
          ]),
          actions:[ShadButton(onPressed:()=>Navigator.pop(receipt),child:Text(tr(receipt,'Selesai','Done')))]));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final names={...widget.wallets,...widget.rows.map((row)=>row.wallet)}.where((n)=>n.isNotEmpty).toList()..sort();
    final scope=names.contains(walletFilter)?walletFilter:null;
    final rows = orderedSubscriptions(widget.rows.where((row)=>scope==null||row.wallet==scope));
    final active = rows.where((row) => row.active).toList();
    final paused = rows.where((row) => !row.active).toList();
    final visible = showPaused ? paused : active;
    final monthly = monthlySubscriptionTotal(rows);
    final now = calendarDay(DateTime.now());
    final upcoming = active.where((row) => !row.due.isAfter(DateTime(now.year, now.month, now.day + 7))).toList();
    final dueAmount = upcoming.fold<int>(0, (sum, row) => sum + row.amount);

    return LayoutBuilder(builder: (context, constraints) => ListView(
      padding: EdgeInsets.fromLTRB(constraints.maxWidth > 700 ? 32 : 20, 12, constraints.maxWidth > 700 ? 32 : 20, 32),
      children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(tr(context,'Ringkasan','Overview'), style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize:21,fontWeight:FontWeight.w600,letterSpacing:-.25))),
            ShadButton.outline(onPressed: busy || widget.wallets.isEmpty ? null : () => edit(),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add, size: 18), const SizedBox(width: 4), Text(tr(context,'Tambah','Add')),
              ])),
          ]),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(key:ValueKey(scope),initialValue:scope??'',isExpanded:true,
            decoration:InputDecoration(labelText:tr(context,'Dompet pembayaran','Payment wallet'),prefixIcon:const Icon(Icons.account_balance_wallet_outlined,size:20)),
            items:[DropdownMenuItem(value:'',child:Text(tr(context,'Semua dompet','All wallets'))),
              for(final name in names)DropdownMenuItem(value:name,child:Text(name,overflow:TextOverflow.ellipsis))],
            onChanged:busy?null:(v)=>setState(()=>walletFilter=v==''?null:v)),
          const SizedBox(height:16),
          FrostedSurface(radius:15,tintOpacity:.97,blurSigma:10,liquid:true,padding:const EdgeInsets.all(14),
            child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Text(tr(context,'Estimasi biaya per bulan','Estimated monthly cost'),style:TextStyle(color:scheme.mutedForeground,fontSize:12)),
              const SizedBox(height:5),
              FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(idr(monthly),
                style:const TextStyle(fontSize:28,fontWeight:FontWeight.w600,letterSpacing:-.45))),
              const SizedBox(height:5),
              Text(tr(context,'${active.length} aktif · ${idr(monthly*12)} / tahun','${active.length} active · ${idr(monthly*12)} / year'),style:TextStyle(color:scheme.mutedForeground,fontSize:12)),
              const SizedBox(height:12),Divider(height:1,color:scheme.border),const SizedBox(height:12),
              Row(children:[
                Icon(Icons.calendar_today_outlined,size:20,color:scheme.primary),const SizedBox(width:9),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(tr(context,'Jatuh tempo 7 hari','Due within 7 days'),style:TextStyle(fontSize:13,fontWeight:FontWeight.w600)),
                  Text(tr(context,'${upcoming.length} tagihan termasuk terlambat','${upcoming.length} bills including overdue'),style:TextStyle(fontSize:11,color:scheme.mutedForeground)),
                ])),
                Flexible(child:Text(idr(dueAmount),textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w600))),
              ]),
            ])),
          if(active.isNotEmpty)...[
            const SizedBox(height:13),
            SubscriptionCarousel(key:ValueKey('upcoming-${scope??'all'}'),rows:active,
              onSelect:(row){if(!busy)details(row);}),
          ],
          const SizedBox(height:18),
          Row(children: [
            _Filter(label: tr(context,'Aktif (${active.length})','Active (${active.length})'), selected: !showPaused, onTap: () => setState(() => showPaused = false)),
            const SizedBox(width: 20),
            _Filter(label: tr(context,'Dijeda (${paused.length})','Paused (${paused.length})'), selected: showPaused, onTap: () => setState(() => showPaused = true)),
          ]),
          const Divider(height: 1),
          if (busy) const LinearProgressIndicator(minHeight: 2),
          if (visible.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 30), child: Text(
              showPaused ? tr(context,'Tidak ada langganan yang dijeda.','No paused subscriptions.') : widget.wallets.isEmpty
                ? tr(context,'Buat dompet terlebih dahulu untuk menambahkan langganan.','Create a wallet before adding subscriptions.')
                : tr(context,'Belum ada langganan. Tambahkan layanan yang ingin kamu catat.','No subscriptions yet. Add a service to track.'),
              style: TextStyle(color: scheme.mutedForeground))),
          for(final row in visible)
            Padding(padding:const EdgeInsets.only(top:8),child:Material(color:scheme.card,borderRadius:BorderRadius.circular(12),
              child:Container(decoration:BoxDecoration(border:Border.all(color:scheme.border),borderRadius:BorderRadius.circular(12)),
                padding:const EdgeInsets.symmetric(horizontal:11),child:_SubscriptionRow(row:row,now:now,onTap:busy?null:()=>details(row))))),
          const SizedBox(height: 18),
          Text(tr(context,'Perkiraan bulanan menyetarakan biaya mingguan dan tahunan. Tidak ada tagihan atau debit otomatis.','Monthly estimate converts weekly and annual costs. No automatic billing or bank debits.'),
            style: TextStyle(fontSize: 11, color: scheme.mutedForeground, height: 1.5)),
        ]),
      ))],
    ));
  }
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return InkWell(onTap: onTap, child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      alignment: Alignment.center,
      decoration: BoxDecoration(border: Border(bottom: BorderSide(
        width: 2, color: selected ? scheme.primary : Colors.transparent))),
      child: Text(label, style: TextStyle(fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        color: selected ? scheme.foreground : scheme.mutedForeground)),
    ));
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({required this.row, required this.now, required this.onTap});
  final Subscription row;
  final DateTime now;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final days = DateTime.utc(row.due.year, row.due.month, row.due.day)
      .difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    final when = !row.active ? tr(context,'Dijeda','Paused') : days < 0 ? tr(context,'Terlambat ${-days} hari','Overdue ${-days} days')
      : days == 0 ? tr(context,'Hari ini','Today') : days == 1 ? tr(context,'Besok','Tomorrow') : dateLabel(row.due,english:MoneyFlowLanguage.maybeOf(context)?.english??false);
    return InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(children: [
        ServiceMark(service: row.service),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(row.wallet,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:12,color:scheme.mutedForeground)),
          const SizedBox(height:3),
          Text(when,style:TextStyle(fontSize:12,color:row.active&&days<0?scheme.destructive:scheme.mutedForeground)),
          if(row.lastPaidAt!=null)Padding(padding:const EdgeInsets.only(top:5),child:_PaidStamp(row:row,compact:true)),
        ])),
        const SizedBox(width: 8),
        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
            child: Text(idr(row.amount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(height: 4),
          Text(billingCycleLabel(context,row.cycle.label), style: TextStyle(fontSize: 11, color: scheme.mutedForeground)),
        ])),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, size: 17, color: scheme.mutedForeground),
      ]),
    ));
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w500))),
    ]));
}

class _PaidStamp extends StatelessWidget{
  const _PaidStamp({required this.row,this.compact=false});
  final Subscription row;
  final bool compact;
  @override Widget build(BuildContext context){
    final dark=Theme.of(context).brightness==Brightness.dark;
    final color=dark?const Color(0xFF8DD7B7):const Color(0xFF237454);
    final stamp=dateLabel(row.lastPaidAt!,english:MoneyFlowLanguage.maybeOf(context)?.english??false);
    return Container(padding:EdgeInsets.symmetric(horizontal:compact?6:10,vertical:compact?4:8),
      decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(8)),
      child:Row(mainAxisSize:MainAxisSize.min,children:[
        Icon(CupertinoIcons.checkmark_circle_fill,size:compact?13:18,color:color),
        const SizedBox(width:6),
        Flexible(child:Text(tr(context,'${compact?'Terakhir dibayar':'Pembayaran terakhir tercatat'} $stamp','${compact?'Last paid':'Last recorded payment'} $stamp'),
          style:TextStyle(fontSize:compact?10:12,fontWeight:FontWeight.w600,color:color))),
      ]));
  }
}
