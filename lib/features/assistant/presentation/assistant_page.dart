import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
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
  final assistant = const FinanceAssistant();
  final client = AssistantClient();
  final messages = <({String question, String answer, String source})>[];
  bool online = false, busy = false;
  @override
  void dispose() { input.dispose(); super.dispose(); }
  Future<void> send([String? prompt]) async {
    final question = (prompt ?? input.text).trim();
    if (busy || question.isEmpty || question.length > 1000) return;
    input.clear();
    setState(() => busy = true);
    String answer, source;
    if (online && client.configured) {
      try {
        answer = await client.ask(question, assistant.contextFor(widget.summary, budget: widget.budget));
        source = 'AI online';
      } catch (_) {
        answer = 'Layanan AI gagal merespons. Hasil analisis lokal:\n\n' +
          assistant.answer(question, widget.summary, budget: widget.budget);
        source = 'Analisis lokal';
      }
    } else {
      answer = assistant.answer(question, widget.summary, budget: widget.budget);
      source = 'Analisis lokal';
    }
    if (mounted) setState(() { messages.add((question: question, answer: answer, source: source)); busy = false; });
  }
  @override
  Widget build(BuildContext context) => Column(children: [
    Expanded(child: PageBody(children: [
      SectionTitle('Asisten', action: ShadButton.ghost(onPressed: busy || messages.isEmpty ? null : () => setState(messages.clear), child: const Text('Bersihkan'))),
      const SizedBox(height: 6),
      Text(online ? 'Mode AI online' : 'Mode analisis lokal · data transaksi tercatat'),
      if (client.configured) SwitchListTile(contentPadding: EdgeInsets.zero, value: online,
        title: const Text('Gunakan AI online'),
        subtitle: const Text('Mengirim pertanyaan dan ringkasan nominal per kategori ke server yang dikonfigurasi.'),
        onChanged: busy ? null : (value) => setState(() => online = value)),
      const Divider(height: 32),
      if (messages.isEmpty) ...[
        const Text('Tanyakan kondisi keuanganmu.'),
        const SizedBox(height: 12),
        for (final question in ['Bagaimana arus kas saya?', 'Bandingkan dengan bulan lalu', 'Berapa sisa anggaran?', 'Bagaimana cara lebih hemat?'])
          Align(alignment: Alignment.centerLeft, child: ShadButton.outline(onPressed: busy ? null : () => send(question), child: Text(question))),
      ],
      for (final message in messages) ...[
        Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(message.question, style: const TextStyle(fontWeight: FontWeight.w600)))),
        Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(message.source, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8), SelectableText(message.answer),
        ])),
      ],
      if (busy) const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator()),
    ])),
    SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
      Expanded(child: ShadInput(controller: input, placeholder: const Text('Tulis pertanyaan'), onSubmitted: (_) => send())),
      const SizedBox(width: 8), ShadButton(onPressed: busy ? null : () => send(), child: const Icon(Icons.arrow_upward, size: 20)),
    ]))),
  ]);
}
