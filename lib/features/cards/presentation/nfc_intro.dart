import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/flow_glyph.dart';
import '../../../shared/moneyflow_language.dart';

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
      GlassHero(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _NfcEmblem(),
        const SizedBox(height: 16),
        Text(tr(context,'NFC & kartu e-money','NFC & e-money cards'),
          style: const TextStyle(color: Color(0xFFF1F5FF), fontSize: 23, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(tr(context,'Cek saldo kartu yang kompatibel atau tautkan kartu ke catatanmu.','Read supported balances or link physical cards to your records.'),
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
      FrostedSurface(radius: 20, tintOpacity: .65, blurSigma: 18,
        padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(context,'Cara menggunakan NFC','How to use NFC'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (final item in [
          (Icons.phone_android, tr(context,'Siapkan perangkat','Prepare your phone'),
            tr(context,'Aktifkan NFC di Samsung. Gunakan iPhone dengan Core NFC dan izin yang sesuai.','Enable NFC on Samsung. Use an iPhone with Core NFC and appropriate entitlements.')),
          (Icons.contactless_outlined, tr(context,'Tempelkan kartu','Hold the card nearby'),
            tr(context,'Tempelkan satu kartu yang kompatibel dan tunggu tag dikenali.','Hold one compatible card near the reader and wait for identification.')),
          (Icons.credit_card, tr(context,'Konfirmasi catatan','Confirm the record'),
            tr(context,'Periksa saldo yang terbaca, lalu simpan bila sesuai. Kartu lain dapat dicatat manual.','Review the balance before saving. Other cards may be recorded manually.')),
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
      Text(tr(context,'Pembacaan saldo eksperimental: Mandiri e-money yang kompatibel. Belum semua generasi kartu didukung. NFC hanya membaca, tidak mengisi ulang atau mengubah saldo kartu.','Experimental balance reading: compatible Mandiri e-money cards. Not all generations are supported. Read-only, no top-ups or card changes.'),
        style: TextStyle(color: colors.mutedForeground, fontSize: 12, height: 1.45)),
      const SizedBox(height: 16),
    ]);
  }
}

class _NfcEmblem extends StatelessWidget {
  const _NfcEmblem();
  @override
  Widget build(BuildContext context) => Container(
    width: 62, height: 62, decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF5A85C5),Color(0xFF303F70),Color(0xFF62528F)]),
      border: Border.all(color: const Color(0xAAACD4FF)),
      boxShadow: const [BoxShadow(color: Color(0x334C8FE0), blurRadius: 12, offset: Offset(0,4))],
    ), child: const Center(child: FlowGlyph(FlowGlyphKind.nfc, size: 33, color: Color(0xFFE1EDFF))));
}
