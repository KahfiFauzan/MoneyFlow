import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/adaptive_date_picker.dart';
import '../../../shared/layout.dart';
import '../domain/financing_plan.dart';
import '../../../shared/moneyflow_language.dart';

Future<void> openFinancingEditor(BuildContext context, {
  required Future<void> Function(FinancingPlan) onSave,
  FinancingPlan? existing,
  bool simulationOnly=false,
}) => Navigator.of(context).push<void>(MaterialPageRoute(
  fullscreenDialog: true, builder: (_) => _FinancingEditor(onSave: onSave, existing: existing,simulationOnly:simulationOnly)));

class _FinancingEditor extends StatefulWidget {
  const _FinancingEditor({required this.onSave, this.existing,required this.simulationOnly});
  final Future<void> Function(FinancingPlan) onSave;
  final FinancingPlan? existing;
  final bool simulationOnly;
  @override
  State<_FinancingEditor> createState() => _FinancingEditorState();
}

class _FinancingEditorState extends State<_FinancingEditor> {
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late final price = TextEditingController(text: widget.existing?.price.toString() ?? (widget.simulationOnly?'1000000':''));
  late final down = TextEditingController(text: widget.existing?.downPayment.toString() ?? '0');
  late final fee = TextEditingController(text: widget.existing?.fee.toString() ?? '0');
  late final tenor = TextEditingController(text: widget.existing?.months.toString() ?? (widget.simulationOnly?'6':'1'));
  late final rate = TextEditingController(text: widget.existing?.rate.toString() ?? (widget.simulationOnly?'2.95':'0'));
  late final paid = TextEditingController(text: widget.existing?.paid.toString() ?? '0');
  late final grams = TextEditingController(text: widget.existing?.grams?.toString() ?? '');
  late String provider = widget.existing?.provider ?? (widget.simulationOnly?'Custom':financingProviders.first);
  late InterestMethod method = widget.existing?.method ?? InterestMethod.flat;
  late InterestPeriod period = widget.existing?.period ?? InterestPeriod.monthly;
  late DateTime due = widget.existing?.firstDue ?? DateTime.now().add(const Duration(days: 7));
  late final upfront = TextEditingController(text: widget.existing?.upfrontFee.toString() ?? '0');
  late final service = TextEditingController(text: widget.existing?.monthlyServiceFee.toString() ?? '0');
  late final manual = TextEditingController(text: widget.existing?.manualAmount?.toString() ?? '');
  late final manualLast = TextEditingController(text: widget.existing?.manualLastAmount?.toString() ?? '');
  late bool flatOnPrice = widget.existing?.flatOnPrice ?? false;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    for (final controller in [name,price,down,fee,tenor,rate,paid,grams,upfront,service,manual,manualLast]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? decimal(String value) => double.tryParse(value.trim().replaceAll(',', '.'));

  FinancingPlan? get draft {
    final amount = parseRupiah(price.text), dp = parseRupiah(down.text),
      cost = parseRupiah(fee.text), months = int.tryParse(tenor.text),
      interest = method == InterestMethod.manual || method == InterestMethod.none ? 0.0 : decimal(rate.text), count = int.tryParse(paid.text);
    final advance = parseRupiah(upfront.text), monthly = method == InterestMethod.manual ? 0 : parseRupiah(service.text);
    final actual = method == InterestMethod.manual ? parseRupiah(manual.text) : null;
    final last = method == InterestMethod.manual && manualLast.text.trim().isNotEmpty ? parseRupiah(manualLast.text) : null;
    final gold = provider == 'Cicil Emas Pegadaian' && grams.text.trim().isNotEmpty
      ? decimal(grams.text) : null;
    if (amount == null || dp == null || cost == null || months == null ||
        interest == null || count == null || advance == null || monthly == null ||
        (method == InterestMethod.manual && (actual == null || (manualLast.text.trim().isNotEmpty && last == null))) ||
        (provider == 'Cicil Emas Pegadaian' && grams.text.trim().isNotEmpty && gold == null)) {
      return null;
    }
    final plan = FinancingPlan(id: widget.existing?.id ?? '', provider: provider,
      name: name.text.trim().isEmpty ? provider : name.text.trim(), price: amount,
      downPayment: dp, fee: cost, months: months, rate: interest, period: period,
      method: method, firstDue: due, paid: count, grams: gold, upfrontFee: advance,
      monthlyServiceFee: monthly, manualAmount: actual, manualLastAmount: last,
      flatOnPrice: method == InterestMethod.flat && flatOnPrice);
    try {
      plan.validate();
      return plan;
    } on ArgumentError {
      return null;
    }
  }

  Future<void> save() async {
    if (saving) return;
    final plan = draft;
    if (plan == null) {
      setState(() => error = 'Periksa nominal, DP, tenor 1–120 bulan, biaya, dan bunga maksimal 20% per bulan.');
      return;
    }
    setState(() { saving = true; error = null; });
    try {
      await widget.onSave(plan);
      if (mounted) {
        setState(() => saving = false);
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) setState(() { saving = false; error = 'Gagal menyimpan. Periksa koneksi dan akses penyimpanan.'; });
    }
  }

  Widget field(String label, TextEditingController controller, {bool numeric = true, String? hint}) =>
    Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        ShadInput(key: ValueKey('finance-$label'), controller: controller, enabled: !saving,
          keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          placeholder: Text(hint ?? label), onChanged: (_) => setState(() => error = null)),
      ]));

  Widget select<T>(String label, T value, List<T> items, String Function(T) text, ValueChanged<T> change) =>
    Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        DropdownButton<T>(isExpanded: true, value: value,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(text(item),
            maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: saving ? null : (item) {
            if (item != null) setState(() { change(item); error = null; });
          }),
      ]));

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final plan = draft;
    final rateValue = decimal(rate.text);
    final maxRate = period == InterestPeriod.monthly ? 10.0 : 120.0;
    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(widget.simulationOnly?tr(context,'Atur simulasi','Configure simulation'):tr(context,'Detail tagihan','Bill details')),
      if(widget.simulationOnly) Padding(padding:const EdgeInsets.only(top:8),child:Text(tr(context,'Contoh awal bisa diubah. Tidak ada data yang tersimpan dari simulasi ini.','Edit the example inputs. Nothing is saved from this simulation.'),style:TextStyle(color:colors.mutedForeground,fontSize:12))),
      const SizedBox(height: 14),
      select('Provider', provider, financingProviders, (value) => value, (value) => provider = value),
      field('Nama catatan (opsional)', name, numeric: false, hint: 'Contoh: Cicilan laptop'),
      if (provider == 'Cicil Emas Pegadaian') field('Berat emas (gram, opsional)', grams, hint: 'Contoh: 5'),
      field('Harga / nominal awal (Rp)', price, hint: 'Contoh: 6000000'),
      field('Uang muka / DP (Rp)', down),
      field('Biaya yang ikut dicicil (Rp)', fee),
      field('Tenor (bulan)', tenor),
      field(tr(context,'Biaya dibayar di awal (Rp)','Upfront fee (Rp)'), upfront),
      select(tr(context,'Metode perhitungan','Interest method'), method, InterestMethod.values,
        (value) => value.label, (value) => method = value),
      if (method == InterestMethod.manual) ...[
        field(tr(context,'Nominal angsuran aktual (Rp)','Actual installment (Rp)'), manual),
        field(tr(context,'Angsuran terakhir (opsional)','Final installment (optional)'), manualLast),
        Text(tr(context,'Bunga dan rincian pokok tidak diketahui.','Interest and principal breakdown are unknown.'),
          style: TextStyle(color: colors.mutedForeground,fontSize:12)),
      ] else ...[
        field(tr(context,'Biaya layanan per bulan (Rp)','Monthly service fee (Rp)'), service),
        if (method != InterestMethod.none) ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: field('Bunga (%)', rate)),
            const SizedBox(width: 12),
            Expanded(child: select('Periode bunga', period, InterestPeriod.values,
              (value) => value.label, (value) => period = value)),
          ]),
          Slider(min: 0, max: maxRate, divisions: (maxRate * 100).round(),
            value: (rateValue != null && rateValue.isFinite ? rateValue : 0.0).clamp(0.0,maxRate).toDouble(),
            onChanged: saving ? null : (value) => setState(() {rate.text = value.toStringAsFixed(2); error = null;})),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [const Text('0%'),Text('${maxRate.toInt()}%')]),
          Text(tr(context,'Tarif di luar slider dapat diketik. Bunga tahunan menggunakan tarif nominal.','Type rates outside the slider. Annual rates are nominal.'),
            style:TextStyle(color:colors.mutedForeground,fontSize:12)),
          if (method == InterestMethod.flat) SwitchListTile(contentPadding:EdgeInsets.zero,
            title:Text(tr(context,'Bunga dari harga sebelum DP','Interest on price before down payment')),
            subtitle:Text(tr(context,'Aktifkan hanya bila sesuai kontrak.','Enable only if stated in your contract.')),
            value:flatOnPrice,onChanged:saving ? null : (v)=>setState(()=>flatOnPrice=v)),
        ],
      ],
      const SizedBox(height: 12),
      if (widget.existing == null && !widget.simulationOnly) field('Cicilan sudah terbayar (bulan)', paid),
      ListTile(contentPadding: EdgeInsets.zero, title: const Text('Jatuh tempo pertama'),
        subtitle: Text(dateLabel(due)), trailing: const Icon(Icons.calendar_today_outlined),
        onTap: saving ? null : () async {
          final value = await pickBillingDate(context, due);
          if (mounted && value != null) setState(() => due = value);
        }),
    ]);
    final result = Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr(context,'Simulasi cicilan','Installment simulation'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      if (plan == null)
        Text(tr(context,'Masukkan data kontrak untuk melihat perhitungan.','Enter contract details to see the calculation.'), style: TextStyle(color: colors.mutedForeground))
      else ...[
        Text(idr(plan.schedule.first.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
        Text(tr(context,'Estimasi angsuran pertama','Estimated first installment'), style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
        const Divider(height: 24),
        _ResultLine('Pokok dibiayai', idr(plan.principal)),
        _ResultLine('Total bunga', plan.totalInterest == null ? tr(context,'Tidak diketahui','Unknown') : idr(plan.totalInterest!)),
        _ResultLine('Total angsuran', idr(plan.totalRepayment)),
        _ResultLine('Total termasuk DP', idr(plan.totalCost)),
        _ResultLine('Sisa pokok', plan.remainingPrincipal == null ? tr(context,'Tidak diketahui','Unknown') : idr(plan.remainingPrincipal!)),
        _ResultLine('Sisa angsuran', idr(plan.remainingPayment)),
        if (plan.next != null) _ResultLine('Jatuh tempo berikutnya', dateLabel(plan.next!.due)),
        if(!plan.isManual) ...[
          const SizedBox(height:14),
          ClipRRect(borderRadius:BorderRadius.circular(6),child:Row(children:[
            Expanded(flex:plan.principal>0?((plan.principal/plan.totalRepayment)*1000).round().clamp(1,1000).toInt():1,child:Container(height:9,color:colors.primary)),
            if((plan.totalInterest??0)>0) Expanded(flex:((plan.totalInterest!/plan.totalRepayment)*1000).round().clamp(1,1000).toInt(),child:Container(height:9,color:colors.mutedForeground)),
            if(plan.monthlyServiceFee>0) Expanded(flex:((plan.monthlyServiceFee*plan.months/plan.totalRepayment)*1000).round().clamp(1,1000).toInt(),child:Container(height:9,color:const Color(0xFFC68A44))),
          ])),
          const SizedBox(height:6),Text(tr(context,'Pokok · bunga · biaya layanan','Principal · interest · service fees'),style:TextStyle(color:colors.mutedForeground,fontSize:11)),
        ],
        Material(type: MaterialType.transparency, child: ExpansionTile(tilePadding:EdgeInsets.zero,title:Text(tr(context,'Rincian jadwal angsuran','Payment schedule')),children:[
          for(final row in plan.schedule) _ResultLine('${row.number}. ${dateLabel(row.due)}',idr(row.amount)),
        ])),
      ],
      const SizedBox(height: 12),
      Text('Estimasi, bukan penawaran provider. Cocokkan dengan kontrak. Denda keterlambatan dan biaya tambahan di luar input tidak dihitung.',
        style: TextStyle(fontSize: 12, height: 1.4, color: colors.mutedForeground)),
    ]));
    return PopScope(canPop: !saving, child: Scaffold(
      appBar: AppBar(title: Text(widget.simulationOnly?tr(context,'Kalkulator bunga & cicilan','Interest & installment calculator'):widget.existing == null ? 'Tambah tagihan' : 'Ubah rencana'),
        leading: IconButton(tooltip: 'Batal', onPressed: saving ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded))),
      body: SafeArea(top: false, child: Column(children: [
        Expanded(child: LayoutBuilder(builder: (context, constraints) => ListView(
          padding: const EdgeInsets.all(16),
          children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 960),
            child: constraints.maxWidth >= 700
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 6, child: form), const SizedBox(width: 22), Expanded(flex: 5, child: result)])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [form,
                const SizedBox(height: 16), result])))],
        ))),
        const Divider(height: 1),
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 960),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (error != null) Padding(padding: const EdgeInsets.only(bottom: 8),
                child: Text(error!, style: TextStyle(color: colors.destructive))),
              if (plan != null && MediaQuery.sizeOf(context).width < 700 && MediaQuery.viewInsetsOf(context).bottom == 0) ...[
                _ResultLine('Estimasi angsuran pertama', idr(plan.schedule.first.amount)),
                const SizedBox(height: 8),
              ],
              ShadButton(expands: true, height: 48, enabled: !saving, onPressed: widget.simulationOnly?()=>Navigator.pop(context):save,
                child: Text(widget.simulationOnly?tr(context,'Tutup simulasi','Close simulation'):saving ? tr(context,'Menyimpan...','Saving...') : tr(context,'Simpan tagihan','Save installment'))),
            ])))),
      ])),
    ));
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine(this.label,this.value);
  final String label,value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.end,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
    ]));
}
