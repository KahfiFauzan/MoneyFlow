
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'brand_lockup.dart';
import 'fintech_surface.dart';
import 'moneyflow_language.dart';
import 'workspace_motion.dart';

/// An introduction shown before sign-in on a new installation. No permissions,
/// demo transactions or account mutations are performed during onboarding.
class FirstRunWelcome extends StatelessWidget {
  const FirstRunWelcome({super.key,required this.onContinue});
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) {
    final c=ShadTheme.of(context).colorScheme;
    final steps=[
      (Icons.account_balance_wallet_outlined,tr(context,'Tambahkan dompet','Add a wallet'),
        tr(context,'Pisahkan rekening bank, e-wallet dan uang tunai.','Separate bank accounts, e-wallets and cash.')),
      (Icons.swap_vert_rounded,tr(context,'Catat transaksi','Record transactions'),
        tr(context,'Masukkan pemasukan, pengeluaran dan transfer.','Record income, expenses and transfers.')),
      (Icons.event_note_outlined,tr(context,'Atur tagihan & cicilan','Manage bills & installments'),
        tr(context,'Simulasikan bunga, lalu aktifkan pengingat H-7 bila diperlukan.','Calculate interest and enable 7-day reminders if needed.')),
      (Icons.chat_bubble_outline,tr(context,'Tanya MoneyFlow AI','Ask MoneyFlow AI'),
        tr(context,'Analisis catatanmu melalui teks atau dikte suara.','Explore your records using text or voice dictation.')),
    ];
    return Scaffold(
      bottomNavigationBar: SafeArea(top:false,child:Center(heightFactor:1,
        child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:510),
          child:Padding(padding:const EdgeInsets.fromLTRB(24,10,24,16),
            child:ShadButton(expands:true,height:48,onPressed:onContinue,
              child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                Text(tr(context,'Mulai sekarang','Get started')),const SizedBox(width:8),
                const Icon(Icons.arrow_forward_rounded,size:18),
              ])))))),
      body:GlassWorkspace(animateColors:false,child:SafeArea(bottom:false,
      child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:510),
        child:ListView(padding:const EdgeInsets.fromLTRB(24,16,24,24),children:[
          Row(children:[
            const Expanded(child:BrandLockup()),
            TextButton.icon(onPressed:()=>openLanguageMenu(context),
              icon:CountryFlag(english:MoneyFlowLanguage.maybeOf(context)?.english??false),
              label:Text(tr(context,'ID','EN'))),
          ]),
          const SizedBox(height:28),
          EntranceMotion(child:GlassHero(radius:26,padding:const EdgeInsets.all(22),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const MoneyFlowMark(size:58),const SizedBox(height:18),
              Text(tr(context,'Selamat datang di MoneyFlow','Welcome to MoneyFlow'),
                style:const TextStyle(fontSize:29,letterSpacing:-.8,fontWeight:FontWeight.w600,
                  color:Color(0xFFF3F7FF),height:1.12)),
              const SizedBox(height:10),
              Text(tr(context,'Kenali keuanganmu, satu catatan pada satu waktu.',
                'Understand your finances, one record at a time.'),
                style:const TextStyle(fontSize:14,height:1.5,color:Color(0xFFCDDAEB))),
            ]))),
          const SizedBox(height:24),
          Text(tr(context,'Mulai dengan empat langkah','Get started in four steps'),
            style:const TextStyle(fontSize:19,fontWeight:FontWeight.w600,letterSpacing:-.3)),
          const SizedBox(height:10),
          for(var i=0;i<steps.length;i++)...[
            Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(
              crossAxisAlignment:CrossAxisAlignment.start,children:[
                Container(width:40,height:40,decoration:BoxDecoration(
                  color:c.accent,borderRadius:BorderRadius.circular(13)),
                  child:Icon(steps[i].$1,size:21,color:c.primary)),
                const SizedBox(width:12),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(steps[i].$2,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600)),
                  const SizedBox(height:4),
                  Text(steps[i].$3,style:TextStyle(fontSize:13,height:1.4,color:c.mutedForeground)),
                ])),
              ])),
            if(i<steps.length-1) const Divider(height:1),
          ],
          const SizedBox(height:18),
          Text(tr(context,'Panduan tersedia di Semua fitur pada Beranda atau menu akun. MoneyFlow tidak terhubung langsung ke saldo bank.',
            'Reopen the guide from All features on Home or the account menu. MoneyFlow does not connect directly to bank balances.'),
            textAlign:TextAlign.center,style:TextStyle(fontSize:11,height:1.4,color:c.mutedForeground)),
        ]),
      )),
    )));
  }
}
