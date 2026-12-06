import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../finance/domain/finance_summary.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../wallets/domain/wallet.dart';
import '../domain/finance_assistant.dart';
import '../domain/assistant_context.dart';
import '../data/assistant_client.dart';
import 'chat_message.dart';
import 'chat_welcome.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.summary, required this.budget,
    this.wallets = const [], this.subscriptions, this.previewMode = false});
  final FinanceSummary summary;
  final int? budget;
  final List<Wallet> wallets;
  final List<Subscription>? subscriptions;
  final bool previewMode;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final assistant = const FinanceAssistant();
  final client = AssistantClient();
  final messages = <ChatTurn>[];
  bool online = false, busy = false;
  String? pending, inputError;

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

  Future<void> toggleOnline() async {
    if (busy || widget.previewMode || !client.configured) return;
    if (online) {
      setState(() => online = false);
      return;
    }
    final consent = await showShadDialog<bool>(context: context, builder: (dialog) => ShadDialog(
      title: const Text('Gunakan AI online?'),
      description: const Text('Pertanyaan, riwayat AI terakhir dan ringkasan nominal akan dikirim ke layanan cloud. Data dompet dan jadwal langganan tambahan tetap dihitung secara lokal. Jangan kirim PIN, OTP, atau kata sandi.'),
      actions: [
        ShadButton.outline(onPressed: () => Navigator.pop(dialog, false), child: const Text('Batal')),
        ShadButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Aktifkan')),
      ],
    ));
    if (mounted && consent == true) setState(() => online = true);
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
    if (busy || question.isEmpty) return;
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
    final localAnswer = local.answer(question);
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
        if (source == 'AI online') {
          model = reply.model;
          final budgetNote = budget == null ? '' : ' · Sisa anggaran ${idr(budget - summary.monthExpense)}';
          facts = 'Per ${dateLabel(summary.now)} · Masuk ${idr(summary.monthIncome)} '
            '· Keluar ${idr(summary.monthExpense)} · Arus kas ${idr(summary.net)}$budgetNote';
        }
      } catch (_) {
        answer = 'AI online belum dapat merespons. Berikut hasil analisis lokal:\n\n'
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
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(children: [
          Expanded(child: Row(children: [
            Container(width: 7, height: 7, decoration: BoxDecoration(
              color: colors.primary, shape: BoxShape.circle)),
            const SizedBox(width: 7),
            Flexible(child: Text(widget.previewMode ? 'Demo lokal' : online ? 'AI online aktif' : 'Analisis di perangkat',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.mutedForeground, fontSize: 12))),
          ])),
          if (!widget.previewMode && client.configured)
            ShadButton.outline(height: 32, padding: const EdgeInsets.symmetric(horizontal: 9),
              enabled: !busy, onPressed: toggleOnline,
              child: Text(online ? 'Pakai lokal' : 'AI online', style: const TextStyle(fontSize: 12))),
          const SizedBox(width: 5),
          Tooltip(message: 'Chat baru', child: ShadButton.ghost(width: 36, height: 36,
            padding: EdgeInsets.zero, enabled: !busy && messages.isNotEmpty,
            onPressed: clear, child: const Icon(Icons.edit_note_rounded, size: 22))),
        ])),
      const Divider(height: 1),
      Expanded(child: ListView(controller: scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
        children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (messages.isEmpty && pending == null)
              ChatWelcome(summary: widget.summary, budget: widget.budget,
                previewMode: widget.previewMode, onPrompt: send),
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
            Container(padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: colors.card, border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Expanded(child: ShadInput(controller: input, enabled: !busy,
                  placeholder: const Text('Tanya tentang keuanganmu'),
                  onChanged: (_) { if (inputError != null) setState(() => inputError = null); },
                  onSubmitted: (_) => send())),
                const SizedBox(width: 7),
                ValueListenableBuilder<TextEditingValue>(valueListenable: input, builder: (context, value, _) =>
                  Tooltip(message: 'Kirim pesan', child: ShadButton(width: 44, height: 44, padding: EdgeInsets.zero,
                    enabled: !busy && value.text.trim().isNotEmpty, onPressed: send,
                    child: const Icon(Icons.arrow_upward_rounded, size: 22)))),
              ])),
            const SizedBox(height: 7),
            Text(widget.previewMode ? 'Data contoh · tanpa koneksi AI cloud' :
              online ? 'AI dapat keliru. Periksa angka penting.' : 'Jawaban dari catatan MoneyFlow, bukan rekening bank.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: colors.mutedForeground)),
          ]),
        ))),
    ]);
  }
}
