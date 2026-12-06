import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/formatters.dart';
import '../../../shared/layout.dart';
import '../../finance/domain/finance_summary.dart';
import '../domain/finance_assistant.dart';
import '../data/assistant_client.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.summary, required this.budget});
  final FinanceSummary summary;
  final int? budget;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final assistant = const FinanceAssistant();
  final client = AssistantClient();
  final messages = <({String question, String answer, String source, String? facts})>[];
  bool online = false, busy = false;
  String? pending;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<void> send([String? prompt]) async {
    final question = (prompt ?? input.text).trim();
    if (busy || question.isEmpty || question.length > 1000) return;
    // Avoid sending common credential patterns even to the assistant server.
    final credential = RegExp(r'\b(?:PIN|OTP|CVV|CVC|password|kata sandi)\b\s*[:=]\s*\S+|(?:\d[ -]?){12,19}', caseSensitive: false);
    if (credential.hasMatch(question)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Jangan masukkan nomor kartu lengkap, PIN, OTP, atau kata sandi.')));
      return;
    }
    input.clear();
    final summary = widget.summary;
    final budget = widget.budget;
    setState(() { busy = true; pending = question; });
    scrollToLatest();
    String answer, source;
    String? facts;
    if (online && client.configured) {
      try {
        final history = messages.where((m) => m.source == 'AI generatif').toList();
        final recent = history.length > 4 ? history.sublist(history.length - 4) : history;
        final reply = await client.ask(question, assistant.contextFor(summary, budget: budget),
          history: recent.map((m) => {'question':m.question, 'answer':m.answer}).toList());
        answer = reply.answer;
        source = reply.source == 'scope' ? 'Batas topik' : 'AI generatif';
        if (source == 'AI generatif') {
          facts = 'Per ' + dateLabel(summary.now) +
            ' · Masuk ' + idr(summary.monthIncome) +
            ' · Keluar ' + idr(summary.monthExpense) +
            ' · Arus kas ' + idr(summary.net) +
            (budget == null ? '' : ' · Sisa anggaran ' + idr(budget - summary.monthExpense));
        }
      } catch (_) {
        answer = 'Layanan AI tidak dapat merespons. Hasil analisis lokal:\n\n' +
            assistant.answer(question, summary, budget: budget);
        source = 'Analisis lokal';
      }
    } else {
      answer = assistant.answer(question, summary, budget: budget);
      source = 'Analisis lokal';
    }
    if (mounted) {
      setState(() {
        messages.add((question:question, answer:answer, source:source, facts:facts));
        busy = false;
        pending = null;
      });
      scrollToLatest();
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Expanded(child: ListView(controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Asisten', action: ShadButton.ghost(
            onPressed: busy || messages.isEmpty ? null : () => setState(messages.clear),
            child: const Text('Bersihkan'))),
          const SizedBox(height: 6),
          Text(online ? 'MoneyFlow · AI generatif' : 'Analisis lokal · data transaksi tercatat'),
          if (!client.configured) const Padding(padding: EdgeInsets.only(top: 8),
            child: Text('Server AI belum terhubung. Analisis lokal tetap tersedia.')),
          if (client.configured) SwitchListTile(contentPadding: EdgeInsets.zero,
            value: online, title: const Text('Gunakan AI online'),
            subtitle: const Text('Pertanyaan, riwayat AI terakhir, dan ringkasan nominal dikirim ke model cloud. Jangan sertakan kredensial.'),
            onChanged: busy ? null : (value) => setState(() => online = value)),
          const Divider(height: 32),
          if (messages.isEmpty && pending == null) ...[
            const Text('Tanyakan transaksi, anggaran, kartu, atau cara menggunakan MoneyFlow.'),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final question in ['Bagaimana arus kas saya?', 'Bandingkan dengan bulan lalu',
                'Berapa sisa anggaran?', 'Bagaimana cara lebih hemat?', 'Cara menggunakan kartu NFC?'])
                ShadButton.outline(onPressed: () => send(question), child: Text(question)),
            ]),
          ],
          for (final message in messages) ...[
            _Question(text: message.question),
            const SizedBox(height: 6),
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(message.source, style: Theme.of(context).textTheme.labelSmall)),
                IconButton(tooltip: 'Salin jawaban', icon: const Icon(Icons.copy_outlined, size: 18),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: message.answer));
                    if (context.mounted) notify(context, 'Jawaban disalin.');
                  }),
              ]),
              const SizedBox(height: 4), SelectableText(message.answer, style: const TextStyle(height: 1.55)),
              if (message.facts != null) ...[
                const SizedBox(height: 12),
                ExpansionTile(tilePadding: EdgeInsets.zero, childrenPadding: const EdgeInsets.only(bottom: 12),
                  title: const Text('Data perhitungan aplikasi',style:TextStyle(fontSize:12,fontWeight:FontWeight.w600)),
                  children: [Align(alignment:Alignment.centerLeft,child:Text(message.facts!,style:Theme.of(context).textTheme.bodySmall))]),
              ],
            ])),
            const SizedBox(height: 16),
          ],
          if (pending != null) ...[
            _Question(text: pending!),
            const SizedBox(height: 10),
            const LinearProgressIndicator(),
          ],
        ]),
      ))],
    )),
    SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (online) const Padding(padding: EdgeInsets.only(bottom: 8),
          child: Text('Periksa angka penting. AI tidak mengakses rekening atau melakukan pembayaran.',
            style: TextStyle(fontSize: 11))),
        Row(children: [
          Expanded(child: ShadInput(controller: input, enabled: !busy, maxLength: 1000,
            placeholder: const Text('Tulis pertanyaan'), onSubmitted: (_) => send())),
          const SizedBox(width: 8),
          ShadButton(onPressed: busy ? null : () => send(), child: const Icon(Icons.arrow_upward, size: 20)),
        ]),
      ]),
    )),
  ]);
}

class _Question extends StatelessWidget {
  const _Question({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.centerRight,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: ShadTheme.of(context).colorScheme.muted,
          borderRadius: BorderRadius.circular(8)),
        child: Text(text),
      )));
}
