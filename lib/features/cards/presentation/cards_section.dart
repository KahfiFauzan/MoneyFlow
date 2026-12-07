import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../../shared/action_feedback.dart';
import 'nfc_balance_preview.dart';
import '../../../shared/moneyflow_language.dart';
import 'nfc_intro.dart';
import 'emoney_card_face.dart';
import 'nfc_motion.dart';
import '../data/card_repository.dart';
import '../data/nfc_service.dart';
import '../domain/emoney_card.dart';

Future<void> openEmoneyCards(BuildContext context, CardRepository repository) =>
  Navigator.of(context).push<void>(MaterialPageRoute(builder: (context) => Scaffold(
    appBar: AppBar(title: Text(tr(context,'NFC & kartu e-money','NFC & e-money cards'))),
    body: PageBody(children: [CardsSection(repository: repository)]),
  )));

class CardsSection extends StatefulWidget {
  const CardsSection({super.key, required this.repository});
  final CardRepository repository;
  @override
  State<CardsSection> createState() => _CardsSectionState();
}
class _CardsSectionState extends State<CardsSection> {
  late final stream = widget.repository.watchCards();
  bool editorOpen=false;
  Future<void> edit([EmoneyCard? card, bool startScan = false, String? selectedIssuer]) async {
    if(editorOpen || !mounted) return;
    editorOpen=true;
    try {
      final saved = await showDialog<bool>(context: context, barrierDismissible: false,
        builder: (_) => _CardEditor(repository: widget.repository, card: card, startScan: startScan, selectedIssuer: selectedIssuer));
      if (saved == true && mounted) {
        showActionFeedback(context, startScan
          ? tr(context,'Saldo kartu diperbarui di MoneyFlow.','Card balance saved in MoneyFlow.')
          : tr(context,'Catatan kartu disimpan.','Card record saved.'));
      }
    } finally {
      editorOpen=false;
    }
  }
  Future<void> remove(EmoneyCard card) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus kartu?'), content: Text(card.name),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))]));
    if (ok != true || !mounted) return;
    try { await widget.repository.delete(card.id); }
    catch (_) { if (mounted) notify(context, 'Kartu gagal dihapus.'); }
  }
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    NfcIntro(onScan: const NfcService().supportedPlatform ? (issuer) => edit(null, true, issuer) : null, onAdd: (issuer) => edit(null, false, issuer)),
    SectionTitle(tr(context,'Kartu tersimpan','Saved cards'), action: ShadButton.outline(onPressed: () => edit(), child: Text(tr(context,'Tambah','Add')))),
    const SizedBox(height: 8),
    Text(tr(context,'Saldo kartu dicatat terpisah agar tidak dihitung dua kali.','Card balances are recorded separately to avoid double counting.')),
    const SizedBox(height: 12),
    StreamBuilder<List<EmoneyCard>>(stream: stream, builder: (context, snapshot) {
      if (snapshot.hasError) return const EmptyState('Data kartu gagal dimuat. Periksa koneksi dan izin Firestore.');
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final cards = snapshot.data!;
      if (cards.isEmpty) return const EmptyState('Belum ada kartu tersimpan.');
      return LayoutBuilder(builder:(context,bounds){
        final columns=bounds.maxWidth>=620?2:1;
        final width=(bounds.maxWidth-(columns-1)*12)/columns;
        return Wrap(spacing:12,runSpacing:14,children:[
          for(final card in cards)
            SizedBox(width:width,child:Surface(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Row(children:[
                Expanded(child:Text(card.name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600),maxLines:1,overflow:TextOverflow.ellipsis)),
                PopupMenuButton<String>(onSelected:(v){if(v=='edit'){edit(card);}else{remove(card);}},
                  itemBuilder:(_)=>[
                    PopupMenuItem(value:'edit',child:Text(tr(context,'Ubah / catat saldo','Edit / record balance'))),
                    PopupMenuItem(value:'delete',child:Text(tr(context,'Hapus','Delete'))),
                  ]),
              ]),
              Center(child:EmoneyCardFace(key:ValueKey('saved-nfc-card-${card.id}'),issuer:card.issuer,name:card.name,balance:card.balance)),
              const SizedBox(height:12),
              Row(children:[
                Icon(card.fingerprint==null?Icons.edit_outlined:Icons.link,size:17,color:Theme.of(context).colorScheme.primary),
                const SizedBox(width:6),
                Expanded(child:Text(card.fingerprint==null?tr(context,'Catatan manual','Manual record'):tr(context,'Tag tertaut','Linked tag'),
                  style:Theme.of(context).textTheme.bodySmall)),
                Flexible(child:Text(card.observedAt==null?tr(context,'Belum diperbarui','Not updated'):dateLabel(card.observedAt!),
                  textAlign:TextAlign.end,style:Theme.of(context).textTheme.bodySmall)),
              ]),
              if(card.balance==null) Padding(padding:const EdgeInsets.only(top:8),
                child:Text(tr(context,'Saldo belum diketahui','Balance unknown'))),
              const SizedBox(height:10),
              if(const NfcService().supportsBalance(card.issuer))
                OutlinedButton.icon(onPressed:()=>edit(card,true),
                  icon:const Icon(Icons.contactless_outlined,size:19),
                  label:Text(tr(context,'Cek & perbarui saldo','Check & refresh balance'),textAlign:TextAlign.center))
              else
                OutlinedButton(onPressed:()=>edit(card),child:Text(tr(context,'Catat saldo manual','Record balance manually'))),
            ]))),
        ]);
      });
    }),
  ]);
}
class _CardEditor extends StatefulWidget {
  const _CardEditor({required this.repository, this.card, this.startScan = false, this.selectedIssuer});
  final CardRepository repository;
  final EmoneyCard? card;
  final bool startScan;
  final String? selectedIssuer;
  @override
  State<_CardEditor> createState() => _CardEditorState();
}
class _CardEditorState extends State<_CardEditor> {
  late final name = TextEditingController(text: widget.card?.name ?? '');
  late final amount = TextEditingController(text: widget.card?.balance?.toString() ?? '');
  late String issuer = widget.card?.issuer ?? widget.selectedIssuer ?? 'Mandiri e-money';
  late String? fingerprint = widget.card?.fingerprint;
  final nfc = NfcService();
  bool busy = false, scanning = false, cancelling = false, nfcDisabled = false, readerReady = false;
  NfcBalanceReading? reading;
  EmoneyCard? matched;
  bool lookingUp = false, lookupComplete = false;
  EmoneyCard? get updateTarget => matched ?? widget.card;
  int scanGeneration = 0;
  String? error;
  @override
  void initState() {
    super.initState();
    if(widget.startScan) {
      // The user already requested a scan on the card page. Start the native
      // session as soon as the dialog is mounted, with no second tap or delay.
      WidgetsBinding.instance.addPostFrameCallback((_){
        if(mounted && (ModalRoute.of(context)?.isCurrent ?? false) && nfc.supportsBalance(issuer)) {
          scan(checkBalance:true);
        }
      });
    }
  }
  @override
  void dispose() {
    if (scanning && !cancelling) { nfc.cancel().catchError((Object _) {}); }
    name.dispose();
    amount.dispose();
    super.dispose();
  }
  Future<void> cancelScan() async {
    if (cancelling) return;
    scanGeneration++;
    setState(() => cancelling = true);
    try {
      await nfc.cancel();
    } catch (_) {
      if (mounted) setState(() => error = tr(context,'Pemindaian belum dapat dihentikan. Coba lagi.','Could not stop the scan. Try again.'));
    } finally {
      if (mounted) setState(() { scanning = false; cancelling = false; });
    }
  }
  Future<void> openNfcSettings() async {
    try {
      await nfc.openSettings();
    } catch (_) {
      if (mounted) setState(() => error = tr(context,'Buka Pengaturan > Koneksi > NFC secara manual.','Open Settings > Connections > NFC manually.'));
    }
  }
  Future<void> scan({bool checkBalance = false}) async {
    if (scanning || cancelling || busy || lookingUp) { return; }
    if (checkBalance && !nfc.supportsBalance(issuer)) {
      setState(() => error = tr(context,'Cek saldo otomatis belum tersedia untuk kartu ini.','Automatic balance reading is not available for this issuer.'));
      return;
    }
    final generation = ++scanGeneration;
    final english = MoneyFlowLanguage.maybeOf(context)?.english ?? false;
    setState(() { scanning = true; readerReady = false; nfcDisabled = false; error = null; reading = null; matched = null; lookupComplete = false; });
    try {
      final status = await nfc.availability();
      if (!mounted || generation != scanGeneration) { return; }
      if (status != NfcAvailability.available) {
        setState(() { nfcDisabled = status == NfcAvailability.disabled; error = switch(status){
          NfcAvailability.disabled=>tr(context,'Aktifkan NFC di pengaturan Android.','Enable NFC in Android settings.'),
          NfcAvailability.bridgeUnavailable=>tr(context,'Komponen NFC native tidak terhubung. Pasang build perangkat yang terbaru.','Native NFC bridge unavailable. Install the latest device build.'),
          _ when defaultTargetPlatform==TargetPlatform.iOS=>tr(context,'Core NFC belum tersedia untuk aplikasi ini. IPA yang di-sign ulang perlu izin NFC dari provisioning Apple. Kamu masih bisa mencatat saldo manual.','Core NFC unavailable for this app. Re-signed IPAs need Apple NFC provisioning. Manual balance entry is available.'),
          _=>tr(context,'NFC tidak tersedia. Periksa dukungan perangkat.','NFC unavailable. Check device support.'),
        }; });
        return;
      }
      setState(() => readerReady = true);
      final result = checkBalance ? await nfc.readBalance(issuer: issuer, english: english) : null;
      final value = result?.fingerprint ?? await nfc.scan(english: english);
      if (!mounted || generation != scanGeneration) { return; }
      if (fingerprint != null && fingerprint != value) {
        setState(() => error = tr(context,'Kartu berbeda dari tag tersimpan.','This is not the saved card.'));
        return;
      }
      if (result != null) {
        // A scan is only a preview. Do not change the saved record or manual
        // amount until the user chooses the explicit persistence action.
        setState(() { reading = result; scanning = false; });
        HapticFeedback.lightImpact();
        await lookupMatch(result, generation);
      } else {
        setState(() => fingerprint = value);
        HapticFeedback.lightImpact();
      }
    } on PlatformException catch (e) {
      if (mounted && generation == scanGeneration && e.code != 'CANCELLED') {
        setState(() {
          nfcDisabled = e.code == 'NFC_DISABLED';
          error = switch (e.code) {
            'TIMEOUT' => tr(context,'Belum ada kartu terbaca. Lepas casing tebal, tempelkan satu kartu, lalu coba lagi.','No card detected. Remove thick cases, hold one card near the reader and retry.'),
            'TAG_LOST' => tr(context,'Kartu terlepas sebelum saldo terbaca. Dekatkan lagi ke sensor hingga muncul hasil atau getaran.','Card connection lost. Hold the card still against the reader and retry.'),
            'NFC_IO' => tr(context,'Koneksi ke kartu terganggu. Jauhkan kartu lain dan coba lagi.','Card communication failed. Remove other cards and try again.'),
            'BUSY' => tr(context,'Sesi NFC sebelumnya belum selesai. Coba lagi.','The previous NFC session is still closing. Try again.'),
            'NFC_DISABLED' => tr(context,'Aktifkan NFC di pengaturan Android, lalu coba lagi.','Enable NFC in Android settings, then retry.'),
            'NFC_PERMISSION' => defaultTargetPlatform == TargetPlatform.iOS
              ? tr(context,'Profil signing Apple tidak mengizinkan NFC. Gunakan build dengan capability NFC yang valid.','Apple signing profile does not authorize NFC. Use a build with valid NFC capability.')
              : tr(context,'Akses NFC ditolak. Periksa pengaturan dan pasang APK terbaru.','NFC access was denied. Check settings and install the latest APK.'),
            'BALANCE_UNSUPPORTED' => tr(context,'Tag terdeteksi, tetapi saldo belum terbaca. Pastikan penerbit sesuai kartu, tahan kartu lalu coba lagi. Catatan manual tetap tersedia.','Tag detected, but balance could not be read. Check the issuer, hold the card steady and retry. Manual recording remains available.') +
              (e.details is Map && (e.details as Map)['stage'] is String
                ? '\nNFC: ${(e.details as Map)['stage']}${(e.details as Map)['status'] == null ? '' : ' / ${(e.details as Map)['status']}'}'
                : ''),
            'SCAN_FAILED' => tr(context,'Sesi pemindaian gagal dimulai. Coba tutup dan buka kembali halaman ini.','Could not start the reader session. Reopen this page and retry.'),
            _ => tr(context,'Tag tidak dapat dibaca. Coba kartu yang kompatibel.','Could not read tag. Try a compatible card.'),
          };
        });
      }
    } catch (_) {
      if (mounted && generation == scanGeneration) setState(() => error = tr(context,'Hasil NFC tidak valid atau layanan tidak tersedia. Saldo tidak diubah.','Invalid NFC result or unavailable service. Balance was not changed.'));
    } finally { if (mounted && generation == scanGeneration) setState(() => scanning = false); }
  }
  Future<void> lookupMatch(NfcBalanceReading result, int generation) async {
    if (!mounted || generation != scanGeneration || lookingUp) return;
    setState(() { lookingUp = true; lookupComplete = false; error = null; matched = null; });
    try {
      final found = await widget.repository.findLinkedCard(result.fingerprint).timeout(const Duration(seconds: 10));
      if (!mounted || generation != scanGeneration) return;
      if (found != null && (found.issuer != result.issuer ||
          (widget.card != null && found.id != widget.card!.id))) {
        setState(() => error = tr(context,'Tag ini terdaftar pada kartu lain. Buka catatan kartu yang sesuai.','This tag belongs to another saved card. Open its matching record.'));
        return;
      }
      if (widget.card != null && widget.card!.fingerprint != null && found == null) {
        setState(() => error = tr(context,'Tautan kartu sudah berubah. Buka ulang catatan sebelum memperbarui.','The saved card link changed. Reopen its record before updating.'));
        return;
      }
      setState(() { matched = found; lookupComplete = true; });
    } catch (_) {
      if (mounted && generation == scanGeneration) {
        setState(() => error = tr(context,'Saldo terbaca, tetapi pencarian kartu tersimpan gagal. Kamu dapat melihat saldo tanpa menyimpan atau coba lagi.','Balance read, but saved-card lookup failed. View without saving or retry.'));
      }
    } finally {
      if (mounted && generation == scanGeneration) {
        setState(() => lookingUp = false);
      }
    }
  }

  Future<void> saveReading() async {
    final result = reading;
    if (busy || scanning || lookingUp || !lookupComplete || result == null) return;
    final target = updateTarget;
    setState(() { busy = true; error = null; });
    try {
      if (target != null) {
        await widget.repository.refreshNfcBalance(card: target, reading: result);
      } else {
        await widget.repository.save(name: name.text.trim().isEmpty ? result.issuer : name.text,
          issuer: result.issuer, balance: result.balance, fingerprint: result.fingerprint);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() { busy = false; error = tr(context,'Saldo belum tersimpan. Periksa koneksi atau buka ulang catatan kartu jika sudah berubah.','Balance was not saved. Check the connection or reopen the card if its record changed.'); });
      }
    }
  }

  Future<void> save() async {
    final balance = amount.text.trim().isEmpty ? null : parseRupiah(amount.text);
    if (name.text.trim().isEmpty || (amount.text.trim().isNotEmpty && balance == null)) {
      setState(() => error = 'Periksa nama dan nominal saldo.'); return;
    }
    setState(() { busy = true; error = null; });
    try {
      await widget.repository.save(id: widget.card?.id, name: name.text, issuer: issuer,
        balance: balance, fingerprint: fingerprint, balanceChanged: balance != widget.card?.balance);
      if (mounted) Navigator.pop(context, true);
    } catch (e) { if (mounted) setState(() { busy = false; error = e.toString(); }); }
  }
  @override
  Widget build(BuildContext context) {
    final check = widget.startScan;
    final target = updateTarget;
    final result = reading;
    final disabled = busy || scanning || cancelling || lookingUp;
    return PopScope(canPop: !busy, child: AlertDialog(
      title: Text(check
        ? tr(context,'Cek saldo kartu NFC','Check NFC card balance')
        : widget.card == null ? tr(context,'Tambah kartu e-money','Add e-money card') : tr(context,'Ubah kartu','Edit card')),
      content: SizedBox(width: 380, child: SingleChildScrollView(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if (check) ...[
          if(result==null && !scanning) ...[
            Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:250),
              child:EmoneyCardFace(issuer:issuer,catalog:true))),
            const SizedBox(height:12),
          ],
          Text(tr(context,'Cek saja atau simpan saldo terbaru ke MoneyFlow. Saldo fisik tidak berubah.','View only or save the latest balance to MoneyFlow. The physical balance does not change.')),
          const SizedBox(height: 10),
          if (widget.card != null) ...[
            Text(widget.card!.name,style:const TextStyle(fontWeight:FontWeight.w600)),
            const SizedBox(height: 8),
          ],
        ] else ...[
          ShadInput(controller:name,enabled:!disabled,placeholder:Text(tr(context,'Nama kartu','Card name'))),
          const SizedBox(height:12),
        ],
        DropdownButtonFormField<String>(initialValue:issuer,isExpanded:true,
          decoration:InputDecoration(labelText:tr(context,'Penerbit','Issuer')),
          items:{...EmoneyCardDesign.issuers,issuer}
            .map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
          onChanged:disabled || fingerprint!=null || (check && widget.card!=null) ? null : (v){
            setState(() { issuer=v??issuer; reading=null; matched=null; lookupComplete=false; error=null; });
          }),
        if (!check) ...[
          const SizedBox(height:12),
          ShadInput(controller:amount,keyboardType:TextInputType.number,enabled:!disabled,
            placeholder:Text(tr(context,'Saldo tercatat (opsional)','Recorded balance (optional)'))),
        ],
        const SizedBox(height:16),
        if (nfc.supportedPlatform) ...[
          if (check)
            FilledButton(onPressed:busy||cancelling||lookingUp ? null : scanning ? cancelScan
              : nfc.supportsBalance(issuer) ? () => scan(checkBalance:true) : null,
              child:Text(cancelling ? tr(context,'Menghentikan...','Stopping...') : scanning
                ? tr(context,'Batalkan pemindaian','Cancel scan') : result==null
                ? tr(context,'Cek saldo via NFC','Check balance via NFC') : tr(context,'Pindai ulang','Scan again')))
          else
            OutlinedButton(onPressed:busy||cancelling ? null : scanning ? cancelScan : () => scan(),
              child:Text(cancelling ? tr(context,'Menghentikan...','Stopping...') : scanning
                ? tr(context,'Batalkan pemindaian','Cancel scan') : tr(context,'Tautkan tag saja','Link tag only'))),
          if (nfcDisabled && !scanning && defaultTargetPlatform==TargetPlatform.android)
            OutlinedButton(onPressed:busy ? null : openNfcSettings,
              child:Text(tr(context,'Buka pengaturan NFC','Open NFC settings'))),
          if (check && !nfc.supportsBalance(issuer))
            Text(tr(context,'Pembacaan saldo otomatis belum tersedia untuk penerbit ini. Gunakan tambah kartu manual.','Automatic balance reading is unavailable for this issuer. Add the card manually.')),
        ] else Text(tr(context,'NFC belum didukung pada platform ini. Gunakan pencatatan manual.','NFC is unavailable on this platform. Use manual recording.')),
        if (scanning) ...[
          const SizedBox(height:12),
          NfcScanMotion(key:const ValueKey('nfc-active-motion'),accent:EmoneyCardDesign.palette(issuer).$3),
          const SizedBox(height:6),
          Text(cancelling?tr(context,'Menghentikan sesi','Stopping session'):readerReady
            ?tr(context,'Siap membaca kartu','Ready to read'):tr(context,'Menyiapkan NFC','Preparing NFC'),
            textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w600)),
          const SizedBox(height:5),
          Text(defaultTargetPlatform==TargetPlatform.iOS
            ? tr(context,'Dekatkan satu kartu ke bagian atas iPhone. Angkat saat saldo muncul atau ada getaran.','Bring one card near the top of your iPhone. Remove it when the balance appears or the phone vibrates.')
            : tr(context,'Dekatkan satu kartu ke belakang ponsel. Angkat saat saldo muncul atau ada getaran.','Bring one card behind your phone. Remove it when the balance appears or the phone vibrates.')),
        ],
        if (check && result!=null) ...[
          const SizedBox(height:16),
          Row(children:[const NfcSuccessMotion(key:ValueKey('nfc-success-motion')),const SizedBox(width:7),
            Expanded(child:Text(tr(context,'Saldo terbaca · kartu boleh diangkat','Balance read · remove the card'),style:const TextStyle(fontWeight:FontWeight.w600,fontSize:13)))]),
          const SizedBox(height:10),
          NfcBalancePreview(issuer:result.issuer,balance:result.balance,previousBalance:target?.balance),
          if (lookingUp) ...[
            const SizedBox(height:12),const LinearProgressIndicator(),
            Text(tr(context,'Mencari kartu yang sudah terdaftar...','Checking for a saved card...')),
          ] else if (lookupComplete) ...[
            const SizedBox(height:12),
            if (target!=null)
              Text(target.fingerprint==null
                ? tr(context,'Simpan untuk menautkan tag ini dan memperbarui saldo kartu yang dipilih.','Save to link this tag and refresh the selected card.')
                : tr(context,'Kartu terdaftar: ${target.name}. Simpan untuk memperbarui catatan yang sama.','Saved card: ${target.name}. Save to update the same record.'))
            else ...[
              Text(tr(context,'Kartu belum terdaftar. Simpan hanya jika ingin menambahkannya.','Card not saved yet. Save only if you want to add it.')),
              const SizedBox(height:8),
              ShadInput(controller:name,enabled:!busy,
                placeholder:Text(tr(context,'Nama kartu (opsional)','Card name (optional)'))),
            ],
          ] else TextButton(onPressed:busy ? null : () => lookupMatch(result,scanGeneration),
            child:Text(tr(context,'Coba cari kartu lagi','Retry card lookup'))),
        ],
        if (!check && fingerprint!=null) ...[
          Text(tr(context,'Tag tertaut. Ini bukan hasil pembacaan saldo.','Tag linked. This is not a balance reading.')),
          if (!scanning) TextButton(onPressed:busy ? null : ()=>setState(() {
            fingerprint=null; error=null;
          }),child:Text(tr(context,'Lepas tag untuk mengganti kartu/penerbit','Unlink tag to change card or issuer'))),
        ],
        if (error!=null) Padding(padding:const EdgeInsets.only(top:10),
          child:Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error))),
      ]))),
      // Stack actions and allow multiline labels instead of squeezing two
      // intrinsic-width ShadButton rows into a narrow mobile dialog.
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions:[
        SizedBox(width:double.infinity, child:Column(
          mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if (!check || result!=null) ...[
            FilledButton(onPressed:disabled || (check && !lookupComplete) ? null : check ? saveReading : save,
              child:Text(busy ? tr(context,'Menyimpan...','Saving...') : check
                ? target==null ? tr(context,'Simpan kartu','Save card') : tr(context,'Perbarui saldo','Update balance')
                : tr(context,'Simpan','Save'),textAlign:TextAlign.center)),
            const SizedBox(height:8),
          ],
          OutlinedButton(onPressed:busy ? null : ()=>Navigator.pop(context,false),
            child:Text(check ? tr(context,'Tutup tanpa menyimpan','Close without saving') : tr(context,'Batal','Cancel'),
              textAlign:TextAlign.center)),
        ])),
      ],
    ));
  }
}
