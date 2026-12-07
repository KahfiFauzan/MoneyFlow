import 'package:material_ui/material_ui.dart';
import '../../../shared/moneyflow_language.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../domain/subscription.dart';
import 'service_mark.dart';
import 'subscription_editor.dart';
import '../../../shared/fintech_surface.dart';
import 'subscription_carousel.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key, required this.rows, required this.wallets,
    required this.onSave, required this.onActive, required this.onDelete, required this.onPaid, this.initialWallet});
  final List<Subscription> rows;
  final List<String> wallets;
  final String? initialWallet;
  final Future<void> Function(Subscription) onSave, onDelete, onPaid;
  final Future<void> Function(Subscription, bool) onActive;

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  bool showPaused = false;
  bool busy = false;
  late String? walletFilter=widget.initialWallet;

  Future<void> run(Future<void> Function() action, String success) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Perubahan gagal disimpan. Periksa koneksi atau muat ulang jadwal.')));
      }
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
    final action = await showModalBottomSheet<String>(
      context: context, useSafeArea: true, isScrollControlled: true, showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (sheet) => SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            ServiceMark(service: row.service), const SizedBox(width: 12),
            Expanded(child: Text(row.name, style: Theme.of(sheet).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 24),
          Text(idr(row.amount), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -1)),
          Text(billingCycleLabel(context,row.cycle.label)),
          const SizedBox(height: 20),
          _DetailLine('Tagihan berikutnya', dateLabel(row.due)),
          _DetailLine('Dompet', row.wallet),
          _DetailLine('Status', row.active ? 'Aktif' : 'Dijeda'),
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
      )),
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
        content: Text(paid
          ? '${idr(row.amount)} akan dicatat sebagai pengeluaran hari ini di ${row.wallet}. Jadwal berikutnya akan diperbarui. Tidak ada pembayaran bank otomatis.'
          : 'Riwayat transaksi lama tetap tersimpan. Ini tidak membatalkan langganan pada penyedia layanan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tr(context,'Batal','Cancel'))),
          ShadButton(onPressed: () => Navigator.pop(dialog, true), child: Text(paid ? tr(context,'Konfirmasi','Confirm') : tr(context,'Hapus','Delete'))),
        ],
      ));
      if (!mounted || ok != true) return;
      await run(() => paid ? widget.onPaid(row) : widget.onDelete(row),
        paid ? 'Pembayaran dicatat.' : 'Catatan langganan dihapus.');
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
    final when = !row.active ? 'Dijeda' : days < 0 ? 'Terlambat ${-days} hari'
      : days == 0 ? 'Hari ini' : days == 1 ? 'Besok' : dateLabel(row.due);
    return InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(children: [
        ServiceMark(service: row.service),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('${row.wallet} · $when', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: row.active && days < 0 ? scheme.destructive : scheme.mutedForeground)),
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
