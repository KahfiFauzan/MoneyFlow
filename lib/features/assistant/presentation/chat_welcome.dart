import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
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
          Icon(CupertinoIcons.arrow_up_right,size:17,color:colors.mutedForeground),
        ])))));
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:12),
      const Center(child:MoneyFlowMark(size:48)),
      const SizedBox(height:12),
      Text('MoneyFlow AI',textAlign:TextAlign.center,style:TextStyle(color:colors.foreground,fontSize:24,fontWeight:FontWeight.w600)),
      const SizedBox(height:5),
      Text(name.isEmpty?'Asisten finansial pribadi':'Halo, $name. Mau cek apa hari ini?',textAlign:TextAlign.center,
        style:TextStyle(color:colors.mutedForeground,fontSize:13,height:1.4)),
      if(previewMode)Padding(padding:const EdgeInsets.only(top:5),child:Text('Berdasarkan transaksi contoh.',
        textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:colors.mutedForeground))),
      const SizedBox(height:22),
      LayoutBuilder(builder:(context,b){
        final width=(b.maxWidth-14)/3;
        return Wrap(spacing:7,runSpacing:7,children:[
          for(final item in prompts.take(3))
            SizedBox(
              width:width,
              child:Material(
                color:colors.card,borderRadius:BorderRadius.circular(12),
                child:PressMotion(
                  child:InkWell(
                    onTap:()=>onPrompt(item.$2),borderRadius:BorderRadius.circular(12),
                    child:Container(
                      padding:const EdgeInsets.symmetric(vertical:12,horizontal:5),
                      decoration:BoxDecoration(border:Border.all(color:colors.border),borderRadius:BorderRadius.circular(12)),
                      child:Column(children:[
                        FlowGlyph.fromMaterial(item.$3,size:24,color:colors.primary),const SizedBox(height:8),
                        SizedBox(height:34,child:Center(child:Text(item.$1,maxLines:2,overflow:TextOverflow.ellipsis,
                          textAlign:TextAlign.center,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w500)))),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ]);
      }),
      const SizedBox(height:8),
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
