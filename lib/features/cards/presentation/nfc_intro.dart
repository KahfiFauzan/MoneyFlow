import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/flow_glyph.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/workspace_motion.dart';
import '../data/nfc_service.dart';

/// Shared by real card management and the isolated preview. No simulated
/// NFC readings or fake balances.
class NfcIntro extends StatelessWidget {
  const NfcIntro({super.key, required this.onScan, required this.onAdd, this.preview = false});
  final VoidCallback? onScan, onAdd;
  final bool preview;
  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GlassHero(radius:20,child: Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        const Center(child:_NfcEmblem()),
        const SizedBox(height: 16),
        Text(tr(context,'Tempelkan kartu di belakang ponsel','Hold your card behind the phone'),textAlign:TextAlign.center,
          style: const TextStyle(color: Color(0xFFF1F5FF), fontSize:21,fontWeight:FontWeight.w600)),
        const SizedBox(height: 6),
        Text(tr(context,'Lihat saldo kartu yang kompatibel atau simpan saldo terbaru ke MoneyFlow. Tidak mengisi ulang kartu.','View a compatible card balance or save it to MoneyFlow. No card top-ups.'),textAlign:TextAlign.center,
          style: const TextStyle(color: Color(0xFFCAD7ED), fontSize: 13, height: 1.45)),
        const SizedBox(height: 16),
        ShadButton(expands: true, height: 45, onPressed: onScan,
          leading: const FlowGlyph(FlowGlyphKind.nfc, color: Color(0xFF142B50), size: 22),
          child: Text(tr(context,'Cek saldo NFC','Check NFC balance'))),
        if (onScan == null) Padding(padding: const EdgeInsets.only(top: 10),
          child: Text(preview
            ? tr(context,'Preview Chrome · membutuhkan HP fisik','Chrome preview · physical phone required')
            : tr(context,'NFC tidak tersedia di platform ini.','NFC is unavailable on this platform.'),
            style: const TextStyle(color: Color(0xFFCAD7ED), fontSize: 12))),
      ])),
      const SizedBox(height: 16),
      FrostedSurface(radius:15,tintOpacity:.96,blurSigma:12,
        padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(context,'Kompatibilitas kartu','Card compatibility'),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)),
        const SizedBox(height:9),
        for(final name in NfcService.balanceIssuers)
          _compatibilityRow(context,name,const NfcService().supportsBalance(name)),
        const SizedBox(height:12),const Divider(),const SizedBox(height:10),
        Text(tr(context,'Cara menggunakan NFC','How to use NFC'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (final item in [
          (Icons.phone_android, tr(context,'Siapkan perangkat','Prepare your phone'),
            tr(context,'Aktifkan NFC di Samsung. Gunakan iPhone dengan Core NFC dan izin yang sesuai.','Enable NFC on Samsung. Use an iPhone with Core NFC and appropriate entitlements.')),
          (Icons.contactless_outlined, tr(context,'Tempelkan kartu','Hold the card nearby'),
            tr(context,'Tempelkan satu kartu yang kompatibel dan tunggu tag dikenali.','Hold one compatible card near the reader and wait for identification.')),
          (Icons.credit_card, tr(context,'Konfirmasi catatan','Confirm the record'),
            tr(context,'Bandingkan saldo sebelumnya, lalu pilih cek saja atau perbarui catatan. Kartu lain dapat dicatat manual.','Compare the previous balance, then view only or update the record. Other cards can be recorded manually.')),
        ]) ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(13),
              border: Border.all(color: colors.primary.withValues(alpha: .22))),
              child: Center(child: FlowGlyph.fromMaterial(item.$1, size: 23, color: colors.primary))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 3),
              Text(item.$3, style: TextStyle(color: colors.mutedForeground, fontSize: 12, height: 1.4)),
            ])),
          ]),
          const SizedBox(height: 13),
        ],
        if(onAdd != null) ShadButton.outline(expands: true, onPressed: onAdd,
          child: Text(tr(context,'Tambah kartu manual','Add card manually'))),
      ])),
      const SizedBox(height: 12),
      Text(tr(context,'Pembacaan saldo eksperimental: Android mendukung percobaan baca Mandiri, Flazz, BRIZZI, dan TapCash. iOS masih Mandiri dengan izin NFC. Kartu terenkripsi atau generasi lain mungkin belum terbaca. Tidak ada top-up atau perubahan saldo fisik.','Experimental balance reading: Android attempts Mandiri, Flazz, BRIZZI and TapCash. iOS remains Mandiri with NFC permission. Encrypted or other generations may not be readable. No top-ups or physical balance changes.'),
        style: TextStyle(color: colors.mutedForeground, fontSize: 12, height: 1.45)),
      const SizedBox(height: 16),
    ]);
  }

  Widget _compatibilityRow(BuildContext context,String name,bool supported) {
    final colors=ShadTheme.of(context).colorScheme;
    return Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[
      Icon(supported?Icons.check_circle_outline:Icons.info_outline,size:18,color:supported?colors.primary:colors.mutedForeground),
      const SizedBox(width:8),Expanded(child:Text(name,style:const TextStyle(fontSize:13))),
      Text(supported?tr(context,'Eksperimental','Experimental'):tr(context,'Catat manual','Manual record'),
        style:TextStyle(fontSize:11,color:colors.mutedForeground)),
    ]));
  }
}

class _NfcEmblem extends StatelessWidget {
  const _NfcEmblem();
  @override Widget build(BuildContext context)=>SizedBox(
    height:158,width:230,
    child:Center(
      child:Stack(alignment:Alignment.center,children:[
        for(final size in [148.0,120.0,92.0])Container(width:size,height:size,
          decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFF8AB4E3).withValues(alpha:.22)))),
        TweenAnimationBuilder<double>(
          tween:Tween(begin:0.0,end:1.0),duration:motionDuration(context,500),curve:Curves.easeOutCubic,
          builder:(context,value,child)=>Transform.rotate(angle:-.12*value,
            child:Transform.translate(offset:Offset(0,9*(1-value)),child:child)),
          child:FrostedSurface(navy:true,radius:16,tintOpacity:.76,blurSigma:10,liquid:true,
            child:const SizedBox(width:126,height:78,child:Center(child:Icon(Icons.contactless_outlined,color:Color(0xFFE2F0FF),size:42)))),
        ),
      ]),
    ),
  );
}
