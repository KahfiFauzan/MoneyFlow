import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/layout.dart';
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
        const Icon(Icons.nfc_rounded, color: Color(0xFFC7DAFF), size: 34),
        const SizedBox(height: 16),
        Text(tr(context,'NFC & kartu e-money','NFC & e-money cards'),
          style: const TextStyle(color: Color(0xFFF1F5FF), fontSize: 23, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(tr(context,'Tautkan kartu fisik ke catatan MoneyFlow.','Link a physical card to your MoneyFlow records.'),
          style: const TextStyle(color: Color(0xFFCAD7ED), fontSize: 13, height: 1.45)),
        const SizedBox(height: 16),
        ShadButton(expands: true, height: 45, onPressed: onScan,
          leading: const Icon(Icons.contactless_outlined, size: 20),
          child: Text(tr(context,'Pindai kartu NFC','Scan NFC card'))),
        if (onScan == null) Padding(padding: const EdgeInsets.only(top: 10),
          child: Text(preview
            ? tr(context,'Preview Chrome · membutuhkan HP fisik','Chrome preview · physical phone required')
            : tr(context,'NFC tidak tersedia di platform ini.','NFC is unavailable on this platform.'),
            style: const TextStyle(color: Color(0xFFCAD7ED), fontSize: 12))),
      ])),
      const SizedBox(height: 16),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(context,'Cara menggunakan NFC','How to use NFC'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (final item in [
          (Icons.phone_android, tr(context,'Siapkan perangkat','Prepare your phone'),
            tr(context,'Aktifkan NFC di Samsung. Gunakan iPhone dengan Core NFC dan izin yang sesuai.','Enable NFC on Samsung. Use an iPhone with Core NFC and appropriate entitlements.')),
          (Icons.contactless_outlined, tr(context,'Tempelkan kartu','Hold the card nearby'),
            tr(context,'Tempelkan satu kartu yang kompatibel dan tunggu tag dikenali.','Hold one compatible card near the reader and wait for identification.')),
          (Icons.credit_card, tr(context,'Konfirmasi catatan','Confirm the record'),
            tr(context,'Pilih penerbit, beri nama, dan masukkan saldo manual jika diketahui.','Select the issuer, name the card, and enter its balance manually if known.')),
        ]) ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(item.$1, size: 20, color: colors.primary),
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
      Text(tr(context,'NFC hanya membaca identitas tag yang kompatibel, bukan saldo chip. MoneyFlow tidak menulis kartu atau melakukan pembayaran.','NFC reads a compatible tag identifier only, not its chip balance. MoneyFlow never writes cards or makes payments.'),
        style: TextStyle(color: colors.mutedForeground, fontSize: 12, height: 1.45)),
      const SizedBox(height: 16),
    ]);
  }
}
