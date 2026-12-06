import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
import 'savings_scenario_panel.dart';
import '../../../shared/fintech_surface.dart';
import '../../finance/domain/finance_summary.dart';

class ChatWelcome extends StatelessWidget {
  const ChatWelcome({super.key, required this.summary, required this.budget,
    required this.previewMode, required this.onPrompt, this.accountName, this.online = false});
  final FinanceSummary summary;
  final int? budget;
  final bool previewMode, online;
  final String? accountName;
  final ValueChanged<String> onPrompt;

  static const suggestions = [
    ('Arus kas bulan ini', 'Bagaimana arus kas saya?', Icons.swap_vert_rounded),
    ('Saldo per dompet', 'Berapa saldo semua dompet?', Icons.account_balance_wallet_outlined),
    ('Jadwal langganan', 'Tagihan apa yang jatuh tempo?', Icons.event_repeat_outlined),
    ('Sisa anggaran', 'Berapa sisa anggaran?', Icons.pie_chart_outline),
    ('Cari penghematan', 'Bagaimana cara lebih hemat?', Icons.trending_down_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final name = accountFirstName(accountName);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Align(alignment: Alignment.centerLeft, child: MoneyFlowMark(size: 44)),
      const SizedBox(height: 19),
      Text(name.isEmpty ? 'Ada yang ingin kamu\ntanyakan?' : 'Halo, $name.\nMau cek apa hari ini?', style: const TextStyle(
        fontSize: 29, fontWeight: FontWeight.w600, letterSpacing: -.9, height: 1.15)),
      const SizedBox(height: 10),
      Text(previewMode ? 'Coba tanya berdasarkan transaksi contoh MoneyFlow.' :
        'Pahami pengeluaran, saldo, dan rencana keuangan dari catatanmu.',
        style: TextStyle(color: colors.mutedForeground, fontSize: 14, height: 1.5)),
      const SizedBox(height: 25),
      FrostedSurface(radius: 16, padding: const EdgeInsets.all(14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pengeluaran bulan ini', style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(idr(summary.monthExpense), style: const TextStyle(
              fontSize: 25, fontWeight: FontWeight.w600, letterSpacing: -.6))),
          if (budget != null && budget! > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: (summary.monthExpense / budget!).clamp(0, 1).toDouble(),
              backgroundColor: colors.muted, color: colors.primary),
            const SizedBox(height: 7),
            Text(summary.monthExpense > budget! ? 'Melebihi anggaran' : 'Anggaran ${idr(budget!)}',
              style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
          ],
        ])),
      const SizedBox(height: 16),
      if (summary.categories.isNotEmpty) ...[
        SavingsScenarioPanel(summary: summary, onPrompt: onPrompt),
        const SizedBox(height: 20),
      ],
      Text('Mulai dari sini', style: TextStyle(fontSize: 12, color: colors.mutedForeground, fontWeight: FontWeight.w500)),
      const SizedBox(height: 9),
      if (online) Padding(padding: const EdgeInsets.only(bottom: 7),
        child: ShadButton.outline(expands: true, height: 48,
          onPressed: () => onPrompt('Bagaimana membangun dana darurat?'),
          leading: Icon(Icons.chat_bubble_outline_rounded, size: 18, color: colors.primary),
          child: const Text('Tanya Cloudflare AI', maxLines: 1, overflow: TextOverflow.ellipsis))),
      for (final (label, question, icon) in suggestions)
        Padding(padding: const EdgeInsets.only(bottom: 7),
          child: ShadButton.outline(width: double.infinity, height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            expands: true,
            onPressed: () => onPrompt(question),
            leading: Icon(icon, size: 18, color: colors.primary),
            trailing: Icon(Icons.arrow_forward_rounded, size: 15, color: colors.mutedForeground),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis))),
    ]);
  }
}
