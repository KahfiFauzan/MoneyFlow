import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/adaptive_date_picker.dart';
import '../../../shared/layout.dart';
import '../domain/financing_plan.dart';

Future<void> openFinancingEditor(BuildContext context, {
  required Future<void> Function(FinancingPlan) onSave,
  FinancingPlan? existing,
}) => Navigator.of(context).push<void>(MaterialPageRoute(
  fullscreenDialog: true, builder: (_) => _FinancingEditor(onSave: onSave, existing: existing)));

class _FinancingEditor extends StatefulWidget {
  const _FinancingEditor({required this.onSave, this.existing});
  final Future<void> Function(FinancingPlan) onSave;
  final FinancingPlan? existing;
  @override
  State<_FinancingEditor> createState() => _FinancingEditorState();
}

class _FinancingEditorState extends State<_FinancingEditor> {
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late final price = TextEditingController(text: widget.existing?.price.toString() ?? '');
  late final down = TextEditingController(text: widget.existing?.downPayment.toString() ?? '0');
  late final fee = TextEditingController(text: widget.existing?.fee.toString() ?? '0');
  late final tenor = TextEditingController(text: widget.existing?.months.toString() ?? '1');
  late final rate = TextEditingController(text: widget.existing?.rate.toString() ?? '0');
  late final paid = TextEditingController(text: widget.existing?.paid.toString() ?? '0');
  late final grams = TextEditingController(text: widget.existing?.grams?.toString() ?? '');
  late String provider = widget.existing?.provider ?? financingProviders.first;
  late InterestMethod method = widget.existing?.method ?? InterestMethod.flat;
  late InterestPeriod period = widget.existing?.period ?? InterestPeriod.monthly;
  late DateTime due = widget.existing?.firstDue ?? DateTime.now().add(const Duration(days: 7));
  bool saving = false;
  String? error;

  @override
  void dispose() {
    for (final controller in [name,price,down,fee,tenor,rate,paid,grams]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? decimal(String value) => double.tryParse(value.trim().replaceAll(',', '.'));

  FinancingPlan? get draft {
    final amount = parseRupiah(price.text), dp = parseRupiah(down.text),
      cost = parseRupiah(fee.text), months = int.tryParse(tenor.text),
      interest = decimal(rate.text), count = int.tryParse(paid.text);
    final gold = provider == 'Cicil Emas Pegadaian' && grams.text.trim().isNotEmpty
      ? decimal(grams.text) : null;
    if (amount == null || dp == null || cost == null || months == null ||
        interest == null || count == null ||
        (provider == 'Cicil Emas Pegadaian' && grams.text.trim().isNotEmpty && gold == null)) return null;
    final plan = FinancingPlan(id: widget.existing?.id ?? '', provider: provider,
      name: name.text.trim().isEmpty ? provider : name.text.trim(), price: amount,
      downPayment: dp, fee: cost, months: months, rate: interest, period: period,
      method: method, firstDue: due, paid: count, grams: gold);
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
    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SectionTitle('Detail tagihan'),
      const SizedBox(height: 14),
      select('Provider', provider, financingProviders, (value) => value, (value) => provider = value),
      field('Nama catatan (opsional)', name, numeric: false, hint: 'Contoh: Cicilan laptop'),
      if (provider == 'Cicil Emas Pegadaian') field('Berat emas (gram, opsional)', grams, hint: 'Contoh: 5'),
      field('Harga / nominal awal (Rp)', price, hint: 'Contoh: 6000000'),
      field('Uang muka / DP (Rp)', down),
      field('Biaya yang ikut dicicil (Rp)', fee),
      field('Tenor (bulan)', tenor),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: field('Bunga (%)', rate)),
        const SizedBox(width: 12),
        Expanded(child: select('Periode bunga', period, InterestPeriod.values,
          (value) => value.label, (value) => period = value)),
      ]),
      select('Metode perhitungan', method, InterestMethod.values, (value) => value.label, (value) => method = value),
      Text(method == InterestMethod.flat ? 'Flat: bunga dihitung dari pokok awal setiap bulan.' :
        'Anuitas: bunga dihitung dari sisa pokok dengan angsuran yang hampir tetap.',
        style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
      const SizedBox(height: 12),
      if (widget.existing == null) field('Cicilan sudah terbayar (bulan)', paid),
      ListTile(contentPadding: EdgeInsets.zero, title: const Text('Jatuh tempo pertama'),
        subtitle: Text(dateLabel(due)), trailing: const Icon(Icons.calendar_today_outlined),
        onTap: saving ? null : () async {
          final value = await pickBillingDate(context, due);
          if (mounted && value != null) setState(() => due = value);
        }),
    ]);
    final result = Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Simulasi cicilan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      if (plan == null)
        Text('Masukkan data kontrak untuk melihat perhitungan.', style: TextStyle(color: colors.mutedForeground))
      else ...[
        Text(idr(plan.schedule.first.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
        Text('Estimasi angsuran pertama', style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
        const Divider(height: 24),
        _ResultLine('Pokok dibiayai', idr(plan.principal)),
        _ResultLine('Total bunga', idr(plan.totalInterest)),
        _ResultLine('Total angsuran', idr(plan.totalRepayment)),
        _ResultLine('Total termasuk DP', idr(plan.totalRepayment + plan.downPayment)),
        _ResultLine('Sisa pokok', idr(plan.remainingPrincipal)),
        _ResultLine('Sisa angsuran', idr(plan.remainingPayment)),
        if (plan.next != null) _ResultLine('Jatuh tempo berikutnya', dateLabel(plan.next!.due)),
      ],
      const SizedBox(height: 12),
      Text('Estimasi, bukan penawaran provider. Cocokkan dengan kontrak. Denda keterlambatan dan biaya tambahan di luar input tidak dihitung.',
        style: TextStyle(fontSize: 12, height: 1.4, color: colors.mutedForeground)),
    ]));
    return PopScope(canPop: !saving, child: Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Tambah tagihan' : 'Ubah rencana'),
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
                const SizedBox(height: 16), result]))],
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
              ShadButton(expands: true, height: 48, enabled: !saving, onPressed: save,
                child: Text(saving ? 'Menyimpan...' : 'Simpan tagihan')),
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
