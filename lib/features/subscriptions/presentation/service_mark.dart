import 'package:material_ui/material_ui.dart';

class ServiceMark extends StatelessWidget {
  const ServiceMark({super.key, required this.service});
  final String service;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (IconData icon, Color color) = switch (service) {
      'youtube' => (Icons.play_circle_filled, const Color(0xFFD52D32)),
      'netflix' => (Icons.movie_outlined, const Color(0xFFB91C32)),
      'spotify' => (Icons.music_note_rounded, const Color(0xFF287D57)),
      'apple' => (Icons.devices_other_outlined, scheme.onSurface),
      'icloud' || 'google-one' => (Icons.cloud_outlined, const Color(0xFF4678B7)),
      'chatgpt' || 'claude' => (Icons.forum_outlined, scheme.onSurface),
      'canva' || 'adobe' => (Icons.design_services_outlined, const Color(0xFF6862A6)),
      'github' || 'microsoft' => (Icons.code_rounded, scheme.onSurface),
      'internet' => (Icons.wifi, scheme.onSurface),
      'electricity' => (Icons.bolt_outlined, const Color(0xFF9A681D)),
      _ => (Icons.receipt_outlined, scheme.onSurface),
    };
    return Container(width: 42, height: 42,
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 22));
  }
}
