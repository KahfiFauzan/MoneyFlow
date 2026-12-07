import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/adaptive_date_picker.dart';
import '../../../shared/workspace_motion.dart';
import '../../../shared/fintech_surface.dart';
import '../domain/service_catalog.dart';
import '../domain/subscription.dart';

Future<Subscription?> openSubscriptionEditor(BuildContext context, List<String> wallets,
    {Subscription? existing, String? initialWallet}) {
  return showModalBottomSheet<Subscription>(
    context: context, isScrollControlled: true, useSafeArea: true,
    showDragHandle:false,constraints:const BoxConstraints(maxWidth:540),
    sheetAnimationStyle:sheetMotion(context),backgroundColor:Colors.transparent,
    builder:(_) => FrostedSurface(radius:26,tintOpacity:.88,blurSigma:24,liquid:true,
      child:Material(type:MaterialType.transparency,child:_SubscriptionEditor(wallets:wallets,existing:existing,initialWallet:initialWallet))),
  );
}

class _SubscriptionEditor extends StatefulWidget {
  const _SubscriptionEditor({required this.wallets, this.existing, this.initialWallet});
  final List<String> wallets;
  final Subscription? existing;
  final String? initialWallet;

  @override
  State<_SubscriptionEditor> createState() => _SubscriptionEditorState();
}

class _SubscriptionEditorState extends State<_SubscriptionEditor> {
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late final amount = TextEditingController(text: widget.existing?.amount.toString() ?? '');
  late final names = {...widget.wallets, if (widget.existing != null) widget.existing!.wallet}.toList();
  late String wallet = widget.existing?.wallet ?? (names.contains(widget.initialWallet) ? widget.initialWallet! : names.isEmpty ? '' : names.first);
  late String service = serviceById(widget.existing?.service ?? '')?.id ?? 'custom';
  late BillingCycle cycle = widget.existing?.cycle ?? BillingCycle.monthly;
  late DateTime due = widget.existing?.due ?? calendarDay(DateTime.now());
  String? error;

  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    super.dispose();
  }

  void submit() {
    final nominal = parseRupiah(amount.text);
    if (nominal == null || nominal <= 0) {
      setState(() => error = 'Masukkan nominal lebih dari Rp 0.');
      return;
    }
    final original = widget.existing;
    final sameDate = original != null && billingDateKey(due) == billingDateKey(original.due);
    final row = Subscription(
      id: original?.id ?? '', name: name.text.trim(), service: service,
      amount: nominal, wallet: wallet, cycle: cycle, due: calendarDay(due),
      anchorDay: sameDate ? original.anchorDay : due.day, active: original?.active ?? true,
      lastPaidAt:original?.lastPaidAt,
    );
    try {
      row.validate();
      Navigator.pop(context, row);
    } on ArgumentError catch (_) {
      setState(() => error = 'Lengkapi nama, nominal, dompet, dan tanggal.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text(widget.existing == null ? 'Langganan baru' : 'Ubah langganan',
            style: style.headlineSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -.7)),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            initialValue: service, isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pilih layanan'),
            items: serviceCatalog.map((item) => DropdownMenuItem(value: item.id,
              child: Text(item.name, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                service = value;
                if (value != 'custom') name.text = serviceById(value)!.name;
              });
            }),
          const SizedBox(height: 16),
          Text('Nama', style: style.labelLarge),
          const SizedBox(height: 6),
          ShadInput(controller: name, placeholder: const Text('Contoh: YouTube Premium')),
          const SizedBox(height: 20),
          Text('Biaya setiap periode', style: style.labelLarge),
          const SizedBox(height: 6),
          TextField(controller: amount, keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -.7),
            decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0')),
          const SizedBox(height: 16),
          DropdownButtonFormField<BillingCycle>(initialValue: cycle,
            decoration: const InputDecoration(labelText: 'Siklus penagihan'),
            items: BillingCycle.values.map((item) => DropdownMenuItem(value: item, child: Text(item.label))).toList(),
            onChanged: (value) => setState(() => cycle = value ?? cycle)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(initialValue: names.contains(wallet) ? wallet : null,
            isExpanded: true, decoration: const InputDecoration(labelText: 'Dompet pembayaran',prefixIcon:Icon(Icons.account_balance_wallet_outlined,size:20)),
            items: names.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (value) => setState(() => wallet = value ?? '')),
          const SizedBox(height: 12),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Tagihan berikutnya'),
            subtitle: Text(dateLabel(due)), trailing: const Icon(Icons.calendar_today_outlined, size: 20),
            onTap: () async {
              final value = await pickBillingDate(context, due);
              if (mounted && value != null) setState(() => due = calendarDay(value));
            }),
          const SizedBox(height: 8),
          Text('Saldo hanya berubah setelah pembayaran dikonfirmasi.', style: style.bodySmall),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 22),
          ShadButton(onPressed: submit, child: const Text('Simpan langganan')),
        ]),
      )),
    );
  }
}
