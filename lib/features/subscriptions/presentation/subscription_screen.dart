import 'package:material_ui/material_ui.dart';
import '../../../shared/layout.dart';
import '../data/subscription_repository.dart';
import '../domain/subscription.dart';
import 'subscriptions_page.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key, required this.repository, required this.wallets, this.initialWallet,this.balances,this.onPaid});
  final SubscriptionRepository repository;
  final List<String> wallets;
  final String? initialWallet;
  final Map<String,double>? balances;
  final Future<void> Function(Subscription)? onPaid;
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  late final stream = widget.repository.watch();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Langganan')),
    body: SafeArea(top: false, child: StreamBuilder<List<Subscription>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Padding(padding: EdgeInsets.all(24),
            child: EmptyState('Langganan tidak dapat dimuat. Periksa koneksi dan izin Firestore.')));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return SubscriptionsPage(rows: snapshot.data!, wallets: widget.wallets, initialWallet:widget.initialWallet,balances:widget.balances,
          onSave: widget.repository.save, onActive: widget.repository.setActive,
          onPaid: widget.onPaid??widget.repository.confirmPayment, onDelete: widget.repository.delete);
      },
    )),
  );
}
