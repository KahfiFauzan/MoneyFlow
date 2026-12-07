import 'package:material_ui/material_ui.dart';
import '../../../shared/workspace_motion.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../domain/wallet.dart';
import '../domain/card_catalog.dart';
import 'bank_card_preview.dart';
import 'card_finish.dart';
import 'wallet_card_gallery.dart';
import '../../../shared/fintech_surface.dart';

Future<void> openWalletEditor(BuildContext context, {
  required Future<void> Function(Wallet) onSave, Wallet? existing, CardPreset? initialPreset, String? accountName,
}) => pushFeature<void>(context, (_) => _WalletEditor(onSave: onSave, existing: existing, initialPreset: initialPreset,
    accountName: accountName));

class _WalletEditor extends StatefulWidget {
  const _WalletEditor({required this.onSave, this.existing, this.initialPreset, this.accountName});
  final Future<void> Function(Wallet) onSave;
  final Wallet? existing;
  final CardPreset? initialPreset;
  final String? accountName;
  @override
  State<_WalletEditor> createState() => _WalletEditorState();
}

class _WalletEditorState extends State<_WalletEditor> {
  late final name = TextEditingController(text: widget.existing?.name ?? widget.initialPreset?.issuer ?? '');
  late String type = widget.existing == null ? widget.initialPreset?.walletType ?? 'Bank' :
    CardCatalog.types.contains(widget.existing!.type) ? widget.existing!.type : 'Lainnya';
  late CardPreset card = widget.existing == null ? widget.initialPreset ?? CardCatalog.byId('bca-xpresi')! :
    CardCatalog.resolve(type, name.text, widget.existing?.cardPreset);
  late String style = CardCatalog.resolveStyle(card, widget.existing?.cardPreset, widget.existing?.cardStyle);
  late final lockedIssuer=widget.existing==null?null:card.issuer;
  bool busy = false;
  String? error;

  @override
  void dispose() { name.dispose(); super.dispose(); }

  void choose(CardPreset next) {
    if(lockedIssuer!=null&&(next.issuer!=lockedIssuer||next.walletType!=type))return;
    setState(() {
    final replaceName = widget.existing == null &&
      (name.text.trim().isEmpty || name.text.trim() == card.issuer);
    card = next;
    type = next.walletType;
    style = next.finish;
    error = null;
    if (replaceName) {
      name.text = next.issuer;
    }
    });
  }

  Future<void> save() async {
    if (busy) return;
    final title = name.text.trim();
    if (title.isEmpty || title.length > 32) {
      setState(() => error = 'Nama dompet harus 1–32 karakter.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.onSave(Wallet(id: widget.existing?.id ?? '', name: title,
        type: widget.existing?.type ?? type, cardPreset: card.id, cardStyle: style));
      if (mounted) {
        setState(() => busy = false);
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(() { busy = false; error = 'Dompet gagal disimpan. Periksa nama atau koneksi.'; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return PopScope(canPop: !busy, child: Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Tambah dompet' : 'Ubah tampilan dompet'),
        leading: IconButton(tooltip: 'Batal', onPressed: busy ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded))),
      body: SafeArea(top: false, child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600), child: Column(children: [
          if (MediaQuery.viewInsetsOf(context).bottom == 0 && MediaQuery.sizeOf(context).height > 520)
            Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: NavyAtmosphere(radius: 18, child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    const Expanded(child: Text('Pratinjau kartu', style: TextStyle(
                      fontSize: 11, color: Color(0xFFABBBD1)))),
                    Flexible(child: Text(card.issuer, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFF5F8FF),
                        fontWeight: FontWeight.w600))),
                  ]),
                  const SizedBox(height: 8),
                  Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 270),
                    child: AnimatedSwitcher(duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero : const Duration(milliseconds: 180),
                      child: BankCardPreview(key: ValueKey('${card.id}-$style'),
                        name: name.text.trim().isEmpty ? card.issuer : name.text.trim(),
                        preset: card, type: type, style: style, compactFace: true,
                        accountName: widget.accountName)))),
                ]),
              ))),
          const Divider(height: 1),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), children: [
            Text('Nama dompet', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
            const SizedBox(height: 6),
            ShadInput(controller: name, enabled: !busy && widget.existing == null,
              placeholder: const Text('Contoh: BCA pribadi'), onChanged: (_) => setState(() {})),
            if (widget.existing != null) ...[
              const SizedBox(height: 5),
              Text('Nama dan jenis dompet lama dipertahankan agar riwayat transaksi tetap terhubung.',
                style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
            ],
            const SizedBox(height: 16),
            const Text('Warna kartu', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              for (final finish in {...CardCatalog.issuerFinishes(card),style})
                Padding(padding: const EdgeInsets.only(right: 8), child: Tooltip(message: finish, child: Semantics(button: true, selected: finish == style,
                  label: 'Warna $finish', child: InkWell(
                    onTap: busy ? null : () => setState(() => style = finish),
                    customBorder: const CircleBorder(),
                    child: Container(width: 36, height: 36, decoration: BoxDecoration(
                      color: CardFinish.resolve(card, finish).base, shape: BoxShape.circle,
                      border: Border.all(color: finish == style ? colors.primary : colors.border,
                        width: finish == style ? 3 : 1)),
                      child: finish == style ? Icon(Icons.check_rounded, size: 19,
                        color: CardFinish.resolve(card, finish).foreground) : null),
                  )))),
            ])),
            const SizedBox(height: 16),
            WalletCardGallery(type: type, selected: card.id, lockedType: widget.existing != null,lockedIssuer:lockedIssuer,
              enabled: !busy, onType: (value) => choose(CardCatalog.forType(value).first),
              onSelect: choose),
            const SizedBox(height: 12),
            Text('Ilustrasi kartu untuk pencatatan saldo, bukan kartu pembayaran atau koneksi bank.',
              style: TextStyle(fontSize: 11, color: colors.mutedForeground)),
          ])),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (error != null) Padding(padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(liveRegion: true, child: Text(error!, style: TextStyle(color: colors.destructive)))),
              ShadButton(expands: true, height: 48, enabled: !busy, onPressed: save,
                child: Text(busy ? 'Menyimpan...' : 'Simpan dompet')),
            ])),
        ]),
      ))),
    ));
  }
}
