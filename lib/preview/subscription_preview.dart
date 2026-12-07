import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../features/subscriptions/domain/subscription.dart';
import '../features/subscriptions/presentation/subscriptions_page.dart';

class SubscriptionPreview extends StatefulWidget {
  const SubscriptionPreview({super.key, required this.dark, required this.onToggleTheme});
  final bool dark;
  final VoidCallback onToggleTheme;
  @override
  State<SubscriptionPreview> createState() => _SubscriptionPreviewState();
}

class _SubscriptionPreviewState extends State<SubscriptionPreview> {
  int sequence = 0;
  int paidTotal = 0;
  static const wallets = ['BCA', 'Mandiri', 'GoPay'];
  late List<Subscription> rows = seed();

  List<Subscription> seed() {
    final now = DateTime.now();
    Subscription sample(String name, String service, int amount, int days, String wallet,
      {BillingCycle cycle = BillingCycle.monthly}) {
      final date = DateTime(now.year, now.month, now.day + days);
      return Subscription(id: 'preview-${++sequence}', name: name, service: service,
        amount: amount, wallet: wallet, cycle: cycle, due: date, anchorDay: date.day);
    }
    return [
      sample('YouTube Premium', 'youtube', 69000, 1, 'BCA'),
      sample('Spotify', 'spotify', 55000, 4, 'GoPay'),
      sample('ChatGPT', 'chatgpt', 320000, 10, 'Mandiri'),
      sample('iCloud+', 'icloud', 15000, 15, 'BCA'),
    ];
  }

  Future<void> save(Subscription row) async {
    row.validate();
    setState(() {
      if (row.id.isEmpty) {
        rows.add(row.copyWith(id: 'preview-${++sequence}'));
      } else {
        final index = rows.indexWhere((item) => item.id == row.id);
        if (index != -1) rows[index] = row;
      }
    });
  }

  Future<void> setActive(Subscription row, bool active) async {
    setState(() => rows = rows.map((item) =>
      item.id == row.id ? item.copyWith(active: active) : item).toList());
  }

  Future<void> delete(Subscription row) async {
    setState(() => rows.removeWhere((item) => item.id == row.id));
  }

  Future<void> pay(Subscription row) async {
    final index = rows.indexWhere((item) => item.id == row.id);
    if (index < 0 || !rows[index].active || rows[index].due != row.due) {
      throw StateError('Jadwal telah berubah.');
    }
    setState(() {
      paidTotal += row.amount;
      rows[index] = row.copyWith(due:nextBillingDate(row.due,row.cycle,row.anchorDay),lastPaidAt:DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MoneyFlow · Preview'),
      actions: [
        IconButton(tooltip: widget.dark ? 'Mode terang' : 'Mode gelap',
          onPressed: widget.onToggleTheme, icon: Icon(widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)),
        IconButton(tooltip: 'Reset contoh', onPressed: () => setState(() { rows = seed(); paidTotal = 0; }),
          icon: const Icon(Icons.refresh)),
      ]),
    body: SafeArea(top: false, child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        child: Text('Data contoh · tidak terhubung Firebase · pembayaran simulasi ${idr(paidTotal)}',
          textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall)),
      const Divider(height: 1),
      Expanded(child: SubscriptionsPage(rows: rows, wallets: wallets,
        onSave: save, onActive: setActive, onDelete: delete, onPaid: pay)),
    ])),
  );
}
