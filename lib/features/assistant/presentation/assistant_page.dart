import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/moneyflow_language.dart';
import 'voice_draft.dart';
import '../../finance/domain/finance_summary.dart';
import '../../financing/domain/financing_plan.dart';
import '../../financing/domain/financing_insights.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../wallets/domain/wallet.dart';
import '../domain/finance_assistant.dart';
import '../domain/assistant_context.dart';
import '../domain/savings_scenario.dart';
import '../data/assistant_client.dart';
import 'chat_message.dart';
import 'chat_welcome.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.summary, required this.budget,
    this.wallets = const [], this.subscriptions, this.previewMode = false, this.client, this.accountName, this.financing,this.voiceInput});
  final FinanceSummary summary;
  final int? budget;
  final List<Wallet> wallets;
  final List<Subscription>? subscriptions;
  final bool previewMode;
  final AssistantClient? client;
  final String? accountName;
  final Future<String?> Function(BuildContext)? voiceInput;
  final List<FinancingPlan>? financing;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final assistant = const FinanceAssistant();
  late final client = widget.client ?? AssistantClient();
  final messages = <ChatTurn>[];
  bool online = false, busy = false;
  String? pending, inputError, connectionError;
  bool checking = false;
  bool voiceOpen=false;
  Future<void> dictate() async {
    if(busy||checking||voiceOpen) { return; }
    setState(()=>voiceOpen=true);
    try {
      final words=await (widget.voiceInput?.call(context) ?? openVoiceDraft(context,preview:widget.previewMode));
      if(!mounted||words==null||words.trim().isEmpty) { return; }
      final draft=[input.text.trim(),words.trim()].where((s)=>s.isNotEmpty).join(' ');
      if(draft.length>1000){setState(()=>inputError='Pertanyaan maksimal 1.000 karakter.');return;}
      input.value=TextEditingValue(text:draft,selection:TextSelection.collapsed(offset:draft.length));
      setState(()=>inputError=null);
    } catch (_) {
      if(mounted){setState(()=>inputError=tr(context,'Dikte suara tidak tersedia. Ketik pesan sebagai gantinya.','Voice dictation is unavailable. Type your message instead.'));}
    } finally {
      if(mounted){setState(()=>voiceOpen=false);}
    }
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final end = scroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        scroll.jumpTo(end);
      } else {
        scroll.animateTo(end, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
      }
    });
  }

  void chooseLocal() {
    if (busy || checking) return;
    setState(() { online = false; connectionError = null; });
  }

  Future<void> chooseCloud() async {
    if (busy || checking || online) return;
    if (widget.previewMode) {
      setState(() => connectionError = 'Preview tidak memakai Firebase. Buka aplikasi asli, masuk, lalu pilih Cloudflare AI.');
      return;
    }
    if (!client.configured) {
      setState(() => connectionError = 'URL Cloudflare Worker belum dikonfigurasi.');
      return;
    }
    // The inline disclosure is visible before this explicit opt-in.
    // Nothing is transmitted until the user activates the online mode.
    setState(() { checking = true; connectionError = null; });
    try {
      await client.checkHealth();
      if (mounted) setState(() => online = true);
    } catch (e) {
      if (mounted) setState(() => connectionError = e is AssistantFailure ? e.message : 'Worker tidak dapat dijangkau.');
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  void clear() {
    if (busy) return;
    setState(() {
      messages.clear();
      pending = null;
      inputError = null;
      input.clear();
    });
  }

  Future<void> send([String? prompt]) async {
    final question = (prompt ?? input.text).trim();
    if (busy || checking || voiceOpen || question.isEmpty) return;
    if (question.length > 1000) {
      setState(() => inputError = 'Pertanyaan maksimal 1.000 karakter.');
      return;
    }
    final credential = RegExp(r'\b(?:PIN|OTP|CVV|CVC|password|kata sandi)\b\s*[:=]\s*\S+|(?:\d[ -]?){12,19}', caseSensitive: false);
    if (credential.hasMatch(question)) {
      setState(() => inputError = 'Jangan masukkan nomor kartu lengkap, PIN, OTP, atau kata sandi.');
      return;
    }
    final summary = widget.summary;
    final budget = widget.budget;
    final local = AssistantContext(summary: summary, wallets: widget.wallets, subscriptions: widget.subscriptions);
    final localAnswer = financingAnswer(question, widget.financing, summary.now) ??
      SavingsScenario.answer(question, summary) ?? local.answer(question);
    input.clear();
    setState(() { busy = true; pending = question; inputError = null; });
    scrollToLatest();
    String answer, source;
    String? facts, model;
    if (localAnswer != null) {
      answer = localAnswer;
      source = 'Data lokal';
    } else if (online && !widget.previewMode && client.configured) {
      try {
        final history = messages.where((m) => m.source == 'AI online').toList();
        final recent = history.length > 4 ? history.sublist(history.length - 4) : history;
        final reply = await client.ask(question, assistant.contextFor(summary, budget: budget),
          history: recent.map((m) => {'question': m.question, 'answer': m.answer}).toList());
        answer = reply.answer;
        source = reply.source == 'scope' ? 'Batas topik' : 'AI online';
        if (mounted) setState(() => connectionError = null);
        if (source == 'AI online') {
          model = reply.model;
          final budgetNote = budget == null ? '' : ' · Sisa anggaran ${idr(budget - summary.monthExpense)}';
          facts = 'Per ${dateLabel(summary.now)} · Masuk ${idr(summary.monthIncome)} '
            '· Keluar ${idr(summary.monthExpense)} · Arus kas ${idr(summary.net)}$budgetNote';
        }
      } catch (e) {
        final reason = e is AssistantFailure ? e.message : 'Permintaan AI gagal. Periksa koneksi dan sesi akun.';
        if (mounted) setState(() => connectionError = reason);
        answer = '$reason\n\nBerikut hasil analisis lokal:\n\n'
          '${assistant.answer(question, summary, budget: budget)}';
        source = 'Data lokal';
      }
    } else {
      answer = assistant.answer(question, summary, budget: budget);
      source = 'Data lokal';
    }
    if (!mounted) return;
    setState(() {
      messages.add(ChatTurn(question: question, answer: answer, source: source,
        time: DateTime.now(), facts: facts, model: model));
      busy = false;
      pending = null;
    });
    scrollToLatest();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, bounds) {
      final wide = bounds.maxWidth >= 880;
      final conversation = Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(18, 10, 14, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            if(wide) Expanded(child: Text('MoneyFlow AI', style: TextStyle(
              color: colors.foreground, fontSize: 17, fontWeight: FontWeight.w600,letterSpacing:-.3))),
            Expanded(child: Text(widget.previewMode ? 'Demo lokal' : checking
              ? 'Memeriksa Worker…' : online ? 'Cloud terpilih' : 'Di perangkat',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.mutedForeground, fontSize: 11))),
            const SizedBox(width: 5),
            Tooltip(message: 'Chat baru', child: ShadButton.ghost(width: 36, height: 36,
              padding: EdgeInsets.zero, enabled: !busy && messages.isNotEmpty,
              onPressed: clear, child: const Icon(Icons.edit_note_rounded, size: 22))),
          ]),
          FrostedSurface(radius: 14, tintOpacity: .88, blurSigma: 12, padding: const EdgeInsets.all(4),
            child: Row(children: [
              Expanded(child: _ModeChoice(label: 'Lokal', selected: !online,
                enabled: !busy && !checking, onTap: chooseLocal)),
              const SizedBox(width: 5),
              Expanded(child: _ModeChoice(label: checking ? 'Memeriksa…' : 'Cloudflare AI',
                selected: online, enabled: !busy && !checking, onTap: chooseCloud)),
            ])),
          const SizedBox(height: 7),
          Text(widget.previewMode
            ? 'Cloudflare AI memerlukan login di aplikasi asli. Preview tetap menggunakan data contoh.'
            : online
              ? 'Cloud dipilih. Pertanyaan umum dikirim ke Worker; perhitungan tertentu tetap lokal.'
              : 'Pilih Cloudflare AI untuk mengirim pertanyaan, riwayat AI terakhir dan ringkasan nominal ke Worker. Lokal tidak mengirim data tersebut.',
            style: TextStyle(color: colors.mutedForeground, fontSize: 11, height: 1.35)),
        ])),
      const Divider(height: 1),
      if (connectionError != null)
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(connectionError!, style: TextStyle(color: colors.destructive, fontSize: 12))),
      Expanded(child: ListView(key: const ValueKey('assistant-transcript'), controller: scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(wide?28:18,18,wide?28:18,24),
        children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (messages.isEmpty && pending == null)
              ChatWelcome(summary: widget.summary, budget: widget.budget,
                previewMode: widget.previewMode, accountName: widget.accountName, online: online,
                showInsights: !wide, onPrompt: send),
            for (int i = 0; i < messages.length; i++) ...[
              ChatQuestion(text: messages[i].question),
              const SizedBox(height: 18),
              ChatAnswer(key: ObjectKey(messages[i]), turn: messages[i],
                onRetry: busy || i != messages.length - 1 ? null : () => send(messages[i].question)),
              const SizedBox(height: 24),
            ],
            if (pending != null) ...[
              ChatQuestion(text: pending!),
              const SizedBox(height: 18),
              Row(children: [
                SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary)),
                const SizedBox(width: 10),
                Text('Menyiapkan jawaban…', style: TextStyle(color: colors.mutedForeground, fontSize: 13)),
              ]),
            ],
            if (messages.isNotEmpty && !busy)
              Wrap(spacing: 7, runSpacing: 7, children: [
                ShadButton.outline(height: 34, onPressed: () => send('Bagaimana cara lebih hemat?'),
                  child: const Text('Saran hemat')),
                ShadButton.outline(height: 34, onPressed: () => send('Tagihan apa yang jatuh tempo?'),
                  child: const Text('Cek tagihan')),
                ShadButton.outline(height: 34, onPressed: () => send('Ringkasan cicilan saya'),
                  child: const Text('Cek cicilan')),
              ]),
          ]),
        ))],
      )),
      Padding(padding: const EdgeInsets.fromLTRB(14, 5, 14, 10),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (inputError != null) Padding(padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(liveRegion: true,
                child: Text(inputError!, style: TextStyle(color: colors.destructive, fontSize: 12)))),
            FrostedSurface(radius: 24, tintOpacity: .92, blurSigma: 18, liquid:true,padding: const EdgeInsets.all(7),
              child: Row(children: [
                Expanded(child: ShadInput(controller: input, enabled: !busy && !checking && !voiceOpen,
                  placeholder: Text(online ? 'Tanya Cloudflare AI…' : 'Tanya catatan keuanganmu'),
                  onChanged: (_) { if (inputError != null) setState(() => inputError = null); },
                  onSubmitted: (_) => send())),
                const SizedBox(width: 4),
                Tooltip(message:tr(context,'Dikte suara','Voice dictation'),child:ShadButton.ghost(
                  width:40,height:44,padding:EdgeInsets.zero,enabled:!busy&&!checking&&!voiceOpen,
                  onPressed:dictate,child:Icon(Icons.mic_none_rounded,size:23,color:colors.primary))),
                const SizedBox(width: 4),
                ValueListenableBuilder<TextEditingValue>(valueListenable: input, builder: (context, value, _) =>
                  Tooltip(message: 'Kirim pesan', child: ShadButton(width: 44, height: 44, padding: EdgeInsets.zero,
                    enabled: !busy && !checking && !voiceOpen && value.text.trim().isNotEmpty, onPressed: send,
                    child: const Icon(Icons.arrow_upward_rounded, size: 22)))),
              ])),
            const SizedBox(height: 7),
            Text(widget.previewMode ? 'Demo tanpa login. Cloudflare AI tersedia di aplikasi asli setelah masuk.' :
              online ? 'AI dapat keliru. Periksa angka penting.' : 'Jawaban dari catatan MoneyFlow, bukan rekening bank.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: colors.mutedForeground)),
          ]),
        ))),
      ]);
      if (!wide) return conversation;
      return Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: GlassPanel(radius: 24, padding: EdgeInsets.zero,
            child: ClipRRect(borderRadius: BorderRadius.circular(24), child: conversation))),
          const SizedBox(width: 18),
          SizedBox(width: 290, child: ListView(padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
            children: [
              const Text('Konteks keuangan', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Text('Berdasarkan catatan MoneyFlow', style: TextStyle(color: colors.mutedForeground, fontSize: 12)),
              const SizedBox(height: 14),
              AssistantInsights(summary: widget.summary, budget: widget.budget, onPrompt: send),
            ])),
        ]));
    });
  }
}

/// Both modes remain discoverable; the selected style describes routing,
/// not a guarantee that the provider's inference service is healthy.
class _ModeChoice extends StatelessWidget {
  const _ModeChoice({required this.label, required this.selected, required this.enabled,
    required this.onTap});
  final String label;
  final bool selected, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Semantics(selected: selected, button: true,
      child: ShadButton.ghost(height: 38, expands: true,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        backgroundColor: selected ? colors.primary : Colors.transparent,
        foregroundColor: selected ? colors.primaryForeground : colors.foreground,
        enabled: enabled, onPressed: onTap,
        child: FittedBox(fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 13,
            fontWeight: FontWeight.w600)))));
  }
}
