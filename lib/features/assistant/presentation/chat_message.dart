import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../shared/brand_lockup.dart';
import '../../../shared/moneyflow_language.dart';
import '../../../shared/fintech_surface.dart';
import '../../../shared/workspace_motion.dart';

class ChatTurn {
  const ChatTurn({required this.question, required this.answer, required this.source,
    required this.time, this.facts, this.model});
  final String question, answer, source;
  final DateTime time;
  final String? facts, model;
}

class ChatQuestion extends StatelessWidget {
  const ChatQuestion({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Align(alignment: Alignment.centerRight,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: (MediaQuery.sizeOf(context).width * .74).clamp(160.0, 520.0).toDouble()),
        child: DecoratedBox(decoration: BoxDecoration(
          color: colors.primary, gradient: MediaQuery.highContrastOf(context) ? null : LinearGradient(
            begin: Alignment.topLeft,end: Alignment.bottomRight,
            colors:[colors.primary,Color.lerp(colors.primary,Theme.of(context).brightness==Brightness.dark
              ? const Color(0xFFC7BCEB) : const Color(0xFF51498F),.30)!]),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18), topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18), bottomRight: Radius.circular(5))),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Text(text, style: TextStyle(color: colors.primaryForeground, fontSize: 14, height: 1.45))),
        ),
      ));
  }
}

class ChatAnswer extends StatefulWidget {
  const ChatAnswer({super.key, required this.turn, required this.onRetry});
  final ChatTurn turn;
  final VoidCallback? onRetry;

  @override
  State<ChatAnswer> createState() => _ChatAnswerState();
}

class _ChatAnswerState extends State<ChatAnswer> {
  bool copied = false;
  bool expanded = false;

  Future<void> copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.turn.answer));
      if (mounted) setState(() => copied = true);
    } catch (_) {
      if (mounted) setState(() => copied = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final turn = widget.turn;
    final time = localTimestamp(turn.time,english:MoneyFlowLanguage.maybeOf(context)?.english??false);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const MoneyFlowMark(size: 30),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 3, crossAxisAlignment: WrapCrossAlignment.center, children: [
          const Text('MoneyFlow', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Text('${turn.source} · $time', style: TextStyle(color: colors.mutedForeground, fontSize: 11)),
        ]),
        const SizedBox(height: 9),
        EntranceMotion(child: GlassPanel(radius: 16, padding: const EdgeInsets.all(13),
          child: SelectableText(turn.answer,
            style: TextStyle(color: colors.foreground, fontSize: 14, height: 1.62)))),
        if (turn.facts != null) ...[
          const SizedBox(height: 10),
          TextButton(onPressed: () => setState(() => expanded = !expanded),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(expanded ? Icons.expand_less : Icons.expand_more, size: 17),
              const SizedBox(width: 5),
              const Flexible(child: Text('Dasar perhitungan')),
            ])),
          AnimatedSize(duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
            alignment: Alignment.topLeft,
            child: expanded ? Padding(padding: const EdgeInsets.only(top: 9),
              child: Text(turn.facts!, style: TextStyle(color: colors.mutedForeground, fontSize: 12, height: 1.4)))
              : const SizedBox.shrink()),
        ],
        if (turn.model != null && turn.model!.isNotEmpty) ...[
          const SizedBox(height: 7),
          Text('Model: ${turn.model}', style: TextStyle(fontSize: 10, color: colors.mutedForeground)),
        ],
        const SizedBox(height: 6),
        Row(children: [
          Tooltip(message: copied ? 'Disalin' : 'Salin jawaban',
            child: ShadButton.ghost(width: 38, height: 34, padding: EdgeInsets.zero, onPressed: copy,
              child: Icon(copied ? Icons.check : Icons.copy_outlined, size: 17, color: colors.mutedForeground))),
          Tooltip(message: 'Tanya ulang',
            child: ShadButton.ghost(width: 38, height: 34, padding: EdgeInsets.zero,
              enabled: widget.onRetry != null, onPressed: widget.onRetry,
              child: Icon(Icons.refresh_rounded, size: 19, color: colors.mutedForeground))),
        ]),
      ])),
    ]);
  }
}
