import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/flow_glyph.dart';
import '../../finance/domain/finance_summary.dart';
import 'savings_scenario_panel.dart';

class ChatWelcome extends StatelessWidget {
  const ChatWelcome({super.key, required this.summary, required this.budget,
    required this.previewMode, required this.onPrompt, this.accountName,
    this.online = false, this.showInsights = true});
  final FinanceSummary summary;
  final int? budget;
  final bool previewMode, online, showInsights;
  final String? accountName;
  final ValueChanged<String> onPrompt;

  static const suggestions = [
    ('Arus kas bulan ini', 'Bagaimana arus kas saya?', Icons.swap_vert_rounded),
    ('Saldo per dompet', 'Berapa saldo semua dompet?', Icons.account_balance_wallet_outlined),
    ('Jadwal langganan', 'Tagihan apa yang jatuh tempo?', Icons.event_repeat_outlined),
    ('Ringkasan cicilan', 'Ringkasan cicilan saya', Icons.receipt_long_outlined),
    ('Sisa anggaran', 'Berapa sisa anggaran?', Icons.pie_chart_outline),
    ('Cari penghematan', 'Bagaimana cara lebih hemat?', Icons.trending_down_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final name = accountFirstName(accountName);
    final prompts = [
      if (online) ('Tanya Cloudflare AI', 'Bagaimana membangun dana darurat?', Icons.cloud_outlined),
      ...suggestions,
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FrostedSurface(radius: 24,tintOpacity:.68,blurSigma:20,padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const MoneyFlowMark(size:42),const SizedBox(width:10),
            Expanded(child:Text('Asisten keuangan pribadi',style:TextStyle(
              color:colors.foreground,fontSize:14,fontWeight:FontWeight.w600))),
          ]),
          const SizedBox(height: 12),
          Text(name.isEmpty ? 'Mau cek apa hari ini?' : 'Halo, $name.',
            style: TextStyle(color: colors.foreground, fontSize: 26,
              fontWeight: FontWeight.w600, letterSpacing: -.7)),
          const SizedBox(height: 5),
          Text(previewMode ? 'Tanya berdasarkan transaksi contoh MoneyFlow.' :
            'Pahami saldo, pengeluaran, dan rencana keuangan dari catatanmu.',
            style: TextStyle(color: colors.mutedForeground, fontSize: 13, height: 1.45)),
        ])),
      const SizedBox(height: 20),
      Text('Coba tanyakan ini', style: TextStyle(fontSize: 13,
        color: colors.mutedForeground, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth >= 460 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(spacing: 10, runSpacing: 8, children: [
          for (final (label, question, icon) in prompts)
            SizedBox(width: width, child: Material(type:MaterialType.transparency,child:InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onPrompt(question),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  constraints: const BoxConstraints(minHeight: 48),
                  decoration: BoxDecoration(color:colors.card.withValues(alpha:.55),
                    borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Container(width: 30, height: 30, decoration: BoxDecoration(
                      color: colors.accent, borderRadius: BorderRadius.circular(8)),
                      child: FlowGlyph.fromMaterial(icon, size: 19, color: colors.primary)),
                    const SizedBox(width: 10),
                    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Text(label,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
                      const SizedBox(height:3),Text(question,style:TextStyle(fontSize:11,color:colors.mutedForeground),maxLines:2,overflow:TextOverflow.ellipsis),
                    ])),
                    const SizedBox(width: 5),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: colors.mutedForeground),
                  ])),
              ))),
        ]);
      }),
      if (showInsights) ...[
        const SizedBox(height: 18),
        Material(type: MaterialType.transparency, child: ExpansionTile(tilePadding: const EdgeInsets.symmetric(horizontal: 4),
          childrenPadding: const EdgeInsets.only(bottom: 12),
          title: const Text('Ringkasan & simulasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          children: [AssistantInsights(summary: summary, budget: budget, onPrompt: onPrompt)])),
      ],
    ]);
  }
}

/// Financial context stays separate from the chat transcript on wide screens.
class AssistantInsights extends StatelessWidget {
  const AssistantInsights({super.key, required this.summary, required this.budget, required this.onPrompt});
  final FinanceSummary summary;
  final int? budget;
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FrostedSurface(radius: 14, padding: const EdgeInsets.all(14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pengeluaran bulan ini', style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
          const SizedBox(height: 7),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(idr(summary.monthExpense), style: const TextStyle(
              fontSize: 25, fontWeight: FontWeight.w600, letterSpacing: -.6))),
          if (budget != null && budget! > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: (summary.monthExpense / budget!).clamp(0, 1).toDouble(),
              backgroundColor: colors.muted, color: colors.primary),
            const SizedBox(height: 8),
            Text(summary.monthExpense > budget! ? 'Melebihi anggaran' : 'Anggaran ${idr(budget!)}',
              style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
          ],
          const SizedBox(height: 13), const Divider(height: 1),
          const SizedBox(height: 12),
          Text('Arus kas bersih', style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(idr(summary.net), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
        ])),
      if (summary.categories.isNotEmpty) ...[
        const SizedBox(height: 14),
        SavingsScenarioPanel(summary: summary, onPrompt: onPrompt),
      ],
    ]);
  }
}
