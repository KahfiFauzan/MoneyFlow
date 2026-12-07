import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'moneyflow_language.dart';
import 'fintech_surface.dart';
import 'flow_glyph.dart';
import 'workspace_motion.dart';

enum GuideDestination { home, wallets, record, bills, simulation, calendar, assistant }
const guideVersion = 1;

/// Only records whether this device/account has seen the guide. No financial
/// data is written and the guide can always be opened again.
Future<void> maybeShowMoneyFlowGuide(BuildContext context, String scope,
    ValueChanged<GuideDestination> onNavigate) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final key = 'moneyflow_guide_v${guideVersion}_$scope';
    if (!context.mounted || prefs.getBool(key) == true) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final result = await openMoneyFlowGuide(context);
    if (result == null) return;
    await prefs.setBool(key,true);
    if (context.mounted) onNavigate(result);
  } catch (_) {
    // A preference error must not block access to the application.
  }
}

Future<void> showMoneyFlowGuide(BuildContext context, ValueChanged<GuideDestination> onNavigate) async {
  final result = await openMoneyFlowGuide(context);
  if(result != null && context.mounted) onNavigate(result);
}

Future<GuideDestination?> openMoneyFlowGuide(BuildContext context) =>
  showDialog<GuideDestination>(context:context,barrierDismissible:false,
    builder:(_)=>const _GuideDialog());

class _Step {
  const _Step(this.icon,this.idTitle,this.enTitle,this.idBody,this.enBody,this.destination);
  final IconData icon;
  final String idTitle,enTitle,idBody,enBody;
  final GuideDestination destination;
}
const _steps=[
  _Step(Icons.dashboard_outlined,'Kenali beranda','Meet your dashboard',
    'Saldo, pemasukan, pengeluaran dan tagihan terdekat ada di sini. Gunakan ikon mata untuk menyembunyikan nominal.',
    'See your balance, income, expenses and upcoming bills. Use the eye icon to hide amounts.',GuideDestination.home),
  _Step(Icons.account_balance_wallet_outlined,'Tambahkan dompet','Add a wallet',
    'Buka Dompet, pilih tambah, lalu beri nama rekening, e-wallet atau uang tunai. Catat saldo awal sebagai transaksi sesuai kebutuhanmu.',
    'Open Wallets, add a bank account, e-wallet or cash wallet. Record your opening balance as a transaction if needed.',GuideDestination.wallets),
  _Step(Icons.add_circle_outline,'Catat transaksi','Record a transaction',
    'Tekan Catat. Pilih pemasukan atau pengeluaran, nominal, dompet, kategori dan tanggal. Transfer memindahkan saldo antar dompet.',
    'Tap Record. Select income or expense, amount, wallet, category and date. Transfers move money between wallets.',GuideDestination.record),
  _Step(Icons.calculate_outlined,'Hitung bunga dan cicilan','Calculate installment interest',
    'Buka Simulasi cicilan. Isi harga, DP, tenor dan biaya. Ketik bunga atau geser slider; pilih flat, efektif, anuitas, tanpa bunga atau nominal manual. Hasil simulasi tidak otomatis disimpan.',
    'Open Installment calculator. Enter price, down payment, term and fees. Type or slide the rate; choose flat, effective, annuity, no interest or manual amount. Simulations are not saved automatically.',GuideDestination.simulation),
  _Step(Icons.receipt_long_outlined,'Kelola tagihan','Manage bills',
    'Pilih Tambah tagihan untuk mencatat PayLater, cicilan emas atau pinjaman. Cocokkan angka dengan kontrak. Tandai lunas hanya setelah kamu benar-benar membayar.',
    'Add a bill to track PayLater, gold installments or a loan. Check the contract and mark installments paid only after you have paid them.',GuideDestination.bills),
  _Step(Icons.notifications_none_rounded,'Jangan lewatkan jatuh tempo','Never miss a due date',
    'Aktifkan pengingat H-7 di Tagihan. Izinkan notifikasi Android/iOS agar pengingat dapat muncul saat aplikasi ditutup. Kalender memperlihatkan jadwal pembayaran.',
    'Enable 7-day reminders in Bills and grant Android/iOS notification permission for alerts while the app is closed. See payment dates in Calendar.',GuideDestination.calendar),
  _Step(Icons.chat_bubble_outline,'Gunakan Asisten','Use the assistant',
    'Tekan AI di navigasi bawah HP atau pilih Asisten di sidebar desktop. Tanyakan cicilan, anggaran atau pengeluaran lewat teks atau dikte suara. Periksa hasil sebelum bertindak.',
    'Tap AI in the mobile dock or Assistant in the desktop sidebar. Ask about bills, budget or spending by text or dictation. Review answers before acting.',GuideDestination.assistant),
];

class _GuideDialog extends StatefulWidget {
  const _GuideDialog();
  @override State<_GuideDialog> createState()=>_GuideDialogState();
}
class _GuideDialogState extends State<_GuideDialog>{
  int index=0;
  @override Widget build(BuildContext context){
    final s=_steps[index], colors=ShadTheme.of(context).colorScheme;
    final end=index==_steps.length-1;
    return Dialog(
      backgroundColor:Colors.transparent, elevation:0,
      insetPadding:const EdgeInsets.all(16),
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:500),
        child:FrostedSurface(radius:26,tintOpacity:.84,blurSigma:20,
          child:Material(type:MaterialType.transparency,child:SingleChildScrollView(padding:const EdgeInsets.all(24),
          child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Expanded(child:Text(tr(context,'PANDUAN MONEYFLOW','MONEYFLOW GUIDE'),
                style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,letterSpacing:1.2,color:colors.mutedForeground))),
              Text('${index+1} / ${_steps.length}',style:TextStyle(color:colors.mutedForeground,fontSize:12)),
            ]),
            const SizedBox(height:12),
            TweenAnimationBuilder<double>(tween:Tween(end:(index+1)/_steps.length),
              duration:motionDuration(context,220),curve:Curves.easeOutCubic,
              builder:(context,value,_)=>LinearProgressIndicator(value:value,minHeight:4,borderRadius:BorderRadius.circular(4))),
            const SizedBox(height:24),
            AnimatedSize(duration:motionDuration(context,260),curve:Curves.easeOutCubic,alignment:Alignment.topLeft,
              child:EntranceMotion(key:ValueKey(index),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Align(alignment:Alignment.centerLeft,child:Container(width:56,height:56,
              decoration:BoxDecoration(color:colors.accent,borderRadius:BorderRadius.circular(14)),
              child:FlowGlyph.fromMaterial(s.icon,color:colors.primary,size:28))),
            const SizedBox(height:16),
            Text(tr(context,s.idTitle,s.enTitle),style:const TextStyle(fontSize:24,fontWeight:FontWeight.w700,letterSpacing:-.5)),
            const SizedBox(height:10),
            Text(tr(context,s.idBody,s.enBody),style:TextStyle(fontSize:14,height:1.55,color:colors.mutedForeground)),
              ]))),
            const SizedBox(height:24),
            ShadButton(expands:true,height:46,onPressed:(){
              if(end){Navigator.pop(context,GuideDestination.home);}
              else{setState(()=>index++);}
            },child:Text(end?tr(context,'Selesai','Finish'):tr(context,'Berikutnya','Next'))),
            const SizedBox(height:6),
            ShadButton.outline(expands:true,height:44,onPressed:()=>Navigator.pop(context,s.destination),
              child:Text(tr(context,'Buka fitur ini','Open this feature'))),
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              TextButton(onPressed:index==0?null:()=>setState(()=>index--),child:Text(tr(context,'Kembali','Back'))),
              TextButton(onPressed:()=>Navigator.pop(context,GuideDestination.home),child:Text(tr(context,'Lewati','Skip'))),
            ]),
          ]))))),
    );
  }
}
