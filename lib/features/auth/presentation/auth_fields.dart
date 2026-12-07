import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AuthField extends StatelessWidget {
  const AuthField({super.key, required this.label, required this.controller,
    required this.placeholder, this.enabled = true, this.keyboardType,
    this.autofillHints = const [], this.onSubmitted, this.obscure = false,
    this.trailing});

  final String label, placeholder;
  final TextEditingController controller;
  final bool enabled, obscure;
  final TextInputType? keyboardType;
  final List<String> autofillHints;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 7),
      ShadInput(controller: controller, enabled: enabled, keyboardType: keyboardType ?? TextInputType.text,
        autofillHints: autofillHints, obscureText: obscure,
        autocorrect: !obscure && keyboardType != TextInputType.emailAddress,
        enableSuggestions: !obscure, onSubmitted: onSubmitted,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        placeholder: Text(placeholder), trailing: trailing),
    ],
  );
}

class AuthNotice extends StatelessWidget {
  const AuthNotice({super.key, required this.message, this.success = false});
  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final ink = success ? colors.foreground : colors.destructive;
    return Semantics(liveRegion: true, child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: success ? colors.muted : ink.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: success ? colors.border : ink.withValues(alpha: .35))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(success ? Icons.check_circle_outline : Icons.info_outline, size: 19, color: ink),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: TextStyle(color: ink, fontSize: 13, height: 1.5))),
      ]),
    ));
  }
}

// The service's standard four-colour mark, not the MoneyFlow logo.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(width: 18, height: 18,
    child: CustomPaint(painter: _GooglePainter()));
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    const rect = Rect.fromLTWH(7, 7, 34, 34);
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 8;
    canvas.drawArc(rect, -1.57, -0.96, false, stroke..color = const Color(0xFFEA4335));
    canvas.drawArc(rect, -2.53, -1.12, false, stroke..color = const Color(0xFFFBBC05));
    canvas.drawArc(rect, 2.63, -1.05, false, stroke..color = const Color(0xFFFBBC05));
    canvas.drawArc(rect, 1.58, 1.05, false, stroke..color = const Color(0xFF34A853));
    canvas.drawArc(rect, 0, 1.58, false, stroke..color = const Color(0xFF4285F4));
    canvas.drawArc(rect, -1.57, .86, false, stroke..color = const Color(0xFFEA4335));
    canvas.drawLine(const Offset(24, 24), const Offset(45, 24),
      stroke..color = const Color(0xFF4285F4));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GooglePainter oldDelegate) => false;
}
