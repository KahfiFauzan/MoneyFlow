import 'package:material_ui/material_ui.dart';
import '../../../core/formatters.dart';
import '../domain/subscription.dart';
import 'service_mark.dart';

class SubscriptionCarousel extends StatelessWidget {
  const SubscriptionCarousel({super.key, required this.rows, required this.onSelect});
  final List<Subscription> rows;
  final ValueChanged<Subscription> onSelect;

  Color _background(String service) => switch (service) {
    'youtube' => const Color(0xFFC62933),
    'netflix' => const Color(0xFF7B202B),
    'spotify' => const Color(0xFF225447),
    'icloud' => const Color(0xFF27558E),
    'chatgpt' || 'claude' => const Color(0xFF313D52),
    _ => const Color(0xFF374B70),
  };

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return SizedBox(height: 176, child: ListView.separated(
      scrollDirection: Axis.horizontal, itemCount: rows.length,
      separatorBuilder: (_, i) => const SizedBox(width: 12),
      itemBuilder: (context, i) {
        final row = rows[i];
        return Material(color: _background(row.service), borderRadius: BorderRadius.circular(20),
          child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () => onSelect(row),
            child: SizedBox(width: 172, child: Padding(padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(dateLabel(row.due), style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const Spacer(),
                ServiceMark(service: row.service),
                const SizedBox(height: 10),
                Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: Text(idr(row.amount), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
                Text(row.cycle.label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
              ]),
            )),
          ));
      },
    ));
  }
}
