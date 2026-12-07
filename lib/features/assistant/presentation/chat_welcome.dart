import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/flow_glyph.dart';
import '../../../shared/workspace_motion.dart';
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
    Widget promptRow((String,String,IconData) item)=>Material(type:MaterialType.transparency,
      child:PressMotion(child:InkWell(onTap:()=>onPrompt(item.$2),borderRadius:BorderRadius.circular(10),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:4,vertical:15),child:Row(children:[
          FlowGlyph.fromMaterial(item.$3,size:22,color:colors.primary),const SizedBox(width:13),
          Expanded(child:Text(item.$1,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w500))),
          Icon(Icons.arrow_outward_rounded,size:17,color:colors.mutedForeground),
        ])))));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height:8),
      Text(name.isEmpty ? 'Mau cek apa hari ini?' : 'Halo, $name.',
        style:TextStyle(color:colors.foreground,fontSize:27,fontWeight:FontWeight.w600,letterSpacing:-.45)),
      const SizedBox(height:10),
      Text(previewMode?'Tanya berdasarkan transaksi contoh MoneyFlow.':
        'Tanyakan saldo, pengeluaran atau rencana keuanganmu.',
        style:TextStyle(fontSize:15,height:1.5,color:colors.mutedForeground)),
      const SizedBox(height:28),
      Text('Coba tanyakan ini',style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:colors.mutedForeground)),
      const SizedBox(height:8),
      for(final item in prompts.take(3))...[promptRow(item),const Divider(height:1)],
      Material(type:MaterialType.transparency,child:ExpansionTile(
        key:const ValueKey('assistant-more-prompts'),tilePadding:EdgeInsets.zero,
        expansionAnimationStyle:AnimationStyle(duration:motionDuration(context,260)),
        title:const Text('Pertanyaan lainnya',style:TextStyle(fontSize:14)),
        children:[for(final item in prompts.skip(3))promptRow(item)])),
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
