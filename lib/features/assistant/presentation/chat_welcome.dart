import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/app_identity.dart';
import '../../../shared/brand_lockup.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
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
    ('Arus kas bulan ini','Monthly cash flow','Bagaimana arus kas saya?',CupertinoIcons.chart_bar),
    ('Saldo per dompet','Wallet balances','Berapa saldo semua dompet?',CupertinoIcons.rectangle_stack),
    ('Jadwal langganan','Upcoming bills','Tagihan apa yang jatuh tempo?',CupertinoIcons.calendar),
    ('Ringkasan cicilan','Installment summary','Ringkasan cicilan saya',CupertinoIcons.doc_text),
    ('Sisa anggaran','Remaining budget','Berapa sisa anggaran?',CupertinoIcons.number_square),
    ('Cari penghematan','Find savings','Bagaimana cara lebih hemat?',CupertinoIcons.arrow_down_right),
  ];
  @override
  Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final name=accountFirstName(accountName);
    final dark=Theme.of(context).brightness==Brightness.dark;
    final prompts=[
      if(online)('Tanya Cloudflare AI','Ask Cloudflare AI','Bagaimana membangun dana darurat?',CupertinoIcons.cloud),
      ...suggestions,
    ];
    Widget promptRow((String,String,String,IconData) item)=>Material(type:MaterialType.transparency,
      child:PressMotion(child:InkWell(onTap:()=>onPrompt(item.$3),borderRadius:BorderRadius.circular(12),
        child:Padding(padding:const EdgeInsets.symmetric(vertical:12,horizontal:4),
          child:Row(children:[
            Icon(item.$4,size:21,color:c.primary),const SizedBox(width:13),
            Expanded(child:Text(tr(context,item.$1,item.$2),style:const TextStyle(fontSize:14,fontWeight:FontWeight.w500))),
            Icon(CupertinoIcons.chevron_right,size:16,color:c.mutedForeground),
          ])))));
    final featured=prompts.first;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:4),
      Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        FrostedSurface(radius:23,liquid:true,tintOpacity:.62,padding:const EdgeInsets.all(8),
          child:const MoneyFlowMark(size:47)),
        const SizedBox(width:13),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('MoneyFlow AI',style:TextStyle(color:c.foreground,fontSize:22,fontWeight:FontWeight.w600,letterSpacing:-.5)),
          const SizedBox(height:4),
          Text(tr(context,'Asisten finansial pribadi','Your financial assistant'),style:TextStyle(fontSize:12,color:c.mutedForeground)),
        ])),
      ]),
      const SizedBox(height:18),
      Text(name.isEmpty?tr(context,'Apa yang ingin kamu pahami hari ini?','What would you like to understand today?'):
        tr(context,'Halo, $name.\nMau cek apa hari ini?','Hi, $name.\nWhat shall we review today?'),
        style:TextStyle(fontSize:25,height:1.16,fontWeight:FontWeight.w600,letterSpacing:-.65,color:c.foreground)),
      const SizedBox(height:7),
      Text(previewMode?tr(context,'Gunakan transaksi contoh untuk mencoba fitur asisten.','Explore the assistant using demo transactions.'):
        tr(context,'Tanya tentang saldo, pengeluaran, anggaran, atau rencana pembayaran.','Ask about balances, spending, budgets or upcoming payments.'),
        style:TextStyle(color:c.mutedForeground,fontSize:13,height:1.5)),
      const SizedBox(height:18),
      PressMotion(child:Material(type:MaterialType.transparency,child:InkWell(
        borderRadius:BorderRadius.circular(20),onTap:()=>onPrompt(featured.$3),
        child:GlassHero(radius:20,padding:const EdgeInsets.all(15),
          child:Row(children:[
            FrostedSurface(radius:14,liquid:true,tintOpacity:.48,padding:const EdgeInsets.all(11),
              child:Icon(featured.$4,size:24,color:c.primary)),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr(context,'Mulai dari sini','Start here'),style:TextStyle(fontSize:11,color:c.mutedForeground)),
              const SizedBox(height:5),
              Text(tr(context,featured.$1,featured.$2),style:TextStyle(fontSize:16,fontWeight:FontWeight.w600,color:c.foreground)),
            ])),
            const SizedBox(width:8),
            Icon(CupertinoIcons.arrow_up_right,color:c.primary,size:20),
          ]))))),
      const SizedBox(height:12),
      Text(tr(context,'Pertanyaan cepat','Quick questions'),style:TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:c.mutedForeground)),
      const SizedBox(height:4),
      for(final item in prompts.skip(1).take(2))...[
        promptRow(item),
        Divider(height:1,color:c.border.withValues(alpha:dark ? .7 : .85)),
      ],
      Material(type:MaterialType.transparency,child:ExpansionTile(
        key:const ValueKey('assistant-more-prompts'),tilePadding:EdgeInsets.zero,
        expansionAnimationStyle:AnimationStyle(duration:motionDuration(context,220)),
        title:Text(tr(context,'Pertanyaan lainnya','More questions'),style:const TextStyle(fontSize:14)),
        children:[for(final item in prompts.skip(3))promptRow(item)])),
      if(showInsights)Material(type:MaterialType.transparency,child:ExpansionTile(
        tilePadding:EdgeInsets.zero,childrenPadding:const EdgeInsets.only(bottom:12),
        title:Text(tr(context,'Ringkasan & simulasi','Overview & simulations'),style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
        children:[AssistantInsights(summary:summary,budget:budget,onPrompt:onPrompt)])),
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
      FrostedSurface(radius: 16, liquid:true,tintOpacity:.84,padding: const EdgeInsets.all(14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(context,'Pengeluaran bulan ini','Monthly expenses'), style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
          const SizedBox(height: 7),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(idr(summary.monthExpense), style: const TextStyle(
              fontSize: 25, fontWeight: FontWeight.w600, letterSpacing: -.6))),
          if (budget != null && budget! > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(value: (summary.monthExpense / budget!).clamp(0, 1).toDouble(),
              backgroundColor: colors.muted, color: colors.primary),
            const SizedBox(height: 8),
            Text(summary.monthExpense > budget! ? tr(context,'Melebihi anggaran','Over budget') : tr(context,'Anggaran ${idr(budget!)}','Budget ${idr(budget!)}'),
              style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
          ],
          const SizedBox(height: 13), const Divider(height: 1),
          const SizedBox(height: 12),
          Text(tr(context,'Arus kas bersih','Net cash flow'), style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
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
