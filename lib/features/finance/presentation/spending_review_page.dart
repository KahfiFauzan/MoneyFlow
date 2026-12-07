import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import '../../financing/data/financing_notifications.dart';
import '../data/spending_notifications.dart';
import '../data/transaction_notifications.dart';
import '../domain/finance_entry.dart';
import '../domain/spending_review.dart';

Future<void> openSpendingReview(BuildContext context,List<FinanceEntry> entries,
    {int? budget,SpendingNotifications? service,TransactionNotifications? transactionNotices})=>Navigator.of(context).push<void>(
  MaterialPageRoute(builder:(_)=>SpendingReviewPage(entries:entries,budget:budget,service:service,transactionNotices:transactionNotices)));

class SpendingReviewPage extends StatelessWidget {
  const SpendingReviewPage({super.key,required this.entries,this.budget,this.service,this.transactionNotices});
  final List<FinanceEntry> entries;
  final int? budget;
  final SpendingNotifications? service;
  final TransactionNotifications? transactionNotices;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final now=DateTime.now();
    final reviews=spendingReviews(entries,now,monthlyBudget:budget);
    final warnings=reviews.where((r)=>r.needsAttention).length;
    return Scaffold(appBar:AppBar(title:Text(tr(context,'Evaluasi pengeluaran','Spending review'))),
      body:GlassWorkspace(animateColors:false,child:SafeArea(top:false,
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),
          child:ListView(padding:const EdgeInsets.fromLTRB(18,16,18,24),children:[
            GlassHero(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Icon(Icons.insights_rounded,color:Color(0xFFC2D6FB),size:30),
              const SizedBox(height:12),
              Text(tr(context,'Kenali pola pengeluaran','Understand spending patterns'),
                style:const TextStyle(fontSize:22,fontWeight:FontWeight.w600,color:Color(0xFFF2F5FC))),
              const SizedBox(height:7),
              Text(warnings>0?tr(context,'Ada perubahan yang perlu ditinjau.','There are changes worth reviewing.'):
                tr(context,'Belum ada kenaikan yang melewati batas peringatan.','No increase exceeds the alert threshold.'),
                style:const TextStyle(color:Color(0xFFD2DFF2),fontSize:13,height:1.4)),
              const SizedBox(height:8),
              Text(tr(context,'Berdasarkan catatan hingga saat halaman ini dibuka.','Based on records available when this page opened.'),
                style:const TextStyle(color:Color(0xFFCDD9EC),fontSize:11)),
            ])),
            const SizedBox(height:18),
            if(transactionNotices!=null)...[TransactionNoticeSettings(service:transactionNotices!),const SizedBox(height:12)],
            if(service!=null)_ReviewToggle(service:service!)
            else GlassPanel(child:Text(tr(context,'Preview · notifikasi perangkat hanya tersedia pada aplikasi asli.','Preview · device notifications require the installed app.'),
              style:TextStyle(color:c.mutedForeground,fontSize:13))),
            const SizedBox(height:18),
            for(final r in reviews)...[
              _ReviewRow(review:r),
              const SizedBox(height:10),
            ],
            Text(tr(context,'Perbandingan menggunakan jumlah hari kalender setara termasuk hari ini; transfer antar-dompet tidak dihitung. Peringatan kenaikan membutuhkan sedikitnya Rp25.000 dan 20% dibanding periode sebelumnya (minimal Rp10.000 tercatat), atau melampaui anggaran. Periode yang tidak setara tidak dibandingkan.',
              'Comparisons use equal calendar days including today; wallet transfers are excluded. An increase alert requires at least Rp25,000 and 20% above the preceding period (at least Rp10,000 recorded), or exceeding budget. Unequal periods are not compared.'),
              style:TextStyle(color:c.mutedForeground,fontSize:12,height:1.5)),
            const SizedBox(height:10),
            Text(tr(context,'Jadwal rutin tersedia untuk 30 hari ke depan dan diperbarui saat aplikasi dibuka. Evaluasi terbaru dihitung saat data tersinkron; aplikasi tidak memantau transaksi baru di perangkat lain ketika ditutup.',
              'Routine reviews are scheduled up to 30 days ahead and refreshed when the app opens. The latest assessment is computed on sync; the closed app does not monitor new activity on other devices.'),
              style:TextStyle(color:c.mutedForeground,fontSize:12,height:1.5)),
          ]))))));
  }
}
class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});
  final SpendingReview review;
  @override Widget build(BuildContext context){
    final c=ShadTheme.of(context).colorScheme;
    final r=review;
    final label=switch(r.period){
      SpendingPeriod.threeDays=>tr(context,'3 hari terakhir','Last 3 days'),
      SpendingPeriod.week=>tr(context,'7 hari terakhir','Last 7 days'),
      SpendingPeriod.month=>tr(context,'Bulan berjalan','Month to date'),
    };
    final note=r.overBudget?tr(context,'Melebihi batas anggaran','Over budget'):
      r.overPace?tr(context,'Laju pengeluaran di atas anggaran','Above budget pace'):
      r.increased?tr(context,'Kenaikan pengeluaran','Spending increased'):
      r.previous==null||r.previous!<=0?tr(context,'Data pembanding belum cukup','Not enough comparable data'):
      tr(context,'Tidak melewati batas peringatan','Below alert threshold');
    final change=r.changePercent;
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Expanded(child:Text(label,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600))),
        Icon(r.needsAttention?Icons.trending_up_rounded:Icons.analytics_outlined,
          color:r.needsAttention?c.destructive:c.primary,size:21),
      ]),
      const SizedBox(height:7),
      Text(idr(r.current),style:const TextStyle(fontSize:23,fontWeight:FontWeight.w700,letterSpacing:-.5)),
      const SizedBox(height:5),
      Text(note,style:TextStyle(fontSize:13,color:r.needsAttention?c.destructive:c.mutedForeground)),
      if(change!=null&&change.isFinite)Text(
        tr(context,'Periode sebelumnya: ${idr(r.previous!)} (${change>=0?'+':''}${change.toStringAsFixed(1)}%)',
          'Previous period: ${idr(r.previous!)} (${change>=0?'+':''}${change.toStringAsFixed(1)}%)'),
        style:TextStyle(fontSize:12,color:c.mutedForeground)),
      if(r.budget!=null&&r.budget!>0)Text(tr(context,'Anggaran bulan ini: ${idr(r.budget!)}','Monthly budget: ${idr(r.budget!)}'),
        style:TextStyle(fontSize:12,color:c.mutedForeground)),
    ]));
  }
}
class _ReviewToggle extends StatelessWidget {
  const _ReviewToggle({required this.service});
  final SpendingNotifications service;
  @override Widget build(BuildContext context)=>GlassPanel(
    child:ValueListenableBuilder<bool>(valueListenable:service.enabled,builder:(context,enabled,_) =>
      ValueListenableBuilder<String>(valueListenable:service.status,builder:(context,status,_){
        final label=switch(status){
          'unsupported'=>tr(context,'Tidak tersedia pada platform ini.','Unavailable on this platform.'),
          'denied'=>tr(context,'Izin notifikasi belum diberikan.','Notification permission not granted.'),
          'error'=>tr(context,'Gagal menjadwalkan. Coba lagi.','Scheduling failed. Try again.'),
          'pending'=>tr(context,'Menyiapkan jadwal…','Preparing schedule…'),
          'scheduled'=>tr(context,'Jadwal sekitar pukul 19.00 waktu lokal.','Scheduled around 19:00 local time.'),
          _=>tr(context,'Aktifkan untuk evaluasi 3 harian, mingguan, dan bulanan.','Enable 3-day, weekly, and monthly reviews.'),
        };
        return SwitchListTile(contentPadding:EdgeInsets.zero,value:enabled,
          title:Text(tr(context,'Notifikasi pengeluaran','Spending notifications')),
          subtitle:Text(label),onChanged:FinancingNotifications.supported&&status!='pending'?
            (value)async{await service.setEnabled(value);}:null);
      })));
}
