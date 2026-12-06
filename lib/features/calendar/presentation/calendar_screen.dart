import 'package:material_ui/material_ui.dart';
import '../../finance/data/finance_repository.dart';
import '../../finance/domain/finance_entry.dart';
import '../../finance/domain/finance_summary.dart';
import '../../subscriptions/data/subscription_repository.dart';
import '../../subscriptions/domain/subscription.dart';
import 'finance_calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.finance, required this.subscriptions,
    required this.onRecord, required this.onRecurring});
  final FinanceRepository finance;
  final SubscriptionRepository subscriptions;
  final ValueChanged<DateTime> onRecord;
  final VoidCallback onRecurring;
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final entries = widget.finance.watchEntries();
  late final subscriptions = widget.subscriptions.watch();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kalender'), backgroundColor: const Color(0xFF17243A), foregroundColor: Colors.white),
    body: SafeArea(top: false, child: StreamBuilder<List<FinanceEntry>>(
      stream: entries, builder: (context, entrySnapshot) {
        if (entrySnapshot.hasError) return const Center(child: Text('Transaksi gagal dimuat.'));
        if (!entrySnapshot.hasData) return const Center(child: CircularProgressIndicator());
        return StreamBuilder<List<Subscription>>(stream: subscriptions, builder: (context, subscriptionSnapshot) {
          if (subscriptionSnapshot.hasError) return const Center(child: Text('Jadwal langganan gagal dimuat.'));
          if (!subscriptionSnapshot.hasData) return const Center(child: CircularProgressIndicator());
          return FinanceCalendar(summary: FinanceSummary(entrySnapshot.data!), subscriptions: subscriptionSnapshot.data!,
            onRecord: widget.onRecord, onRecurring: widget.onRecurring);
        });
      },
    )),
  );
}
