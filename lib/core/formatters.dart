import 'dart:math' as math;

String idr(num value) {
  final digits = value.abs().round().toString();
  final parts = <String>[];
  for (int i = digits.length; i > 0; i -= 3) {
    parts.insert(0, digits.substring(math.max(0, i - 3), i));
  }
  return '${value < 0 ? '−' : ''}Rp ${parts.join('.')}';
}

String monthLabel(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return months[d.month - 1];
}

int? parseRupiah(String value) {
  final text = value.trim();
  if (!RegExp(r'^[0-9]+$|^[0-9]{1,3}(\.[0-9]{3})+$').hasMatch(text)) return null;
  final amount = int.tryParse(text.replaceAll('.', ''));
  return amount != null && amount <= 999999999999 ? amount : null;
}

String dateLabel(DateTime value) =>
    value.day.toString() + ' ' + monthLabel(value) + ' ' + value.year.toString();
String monthKey(DateTime value) =>
    value.year.toString() + '-' + value.month.toString().padLeft(2, '0');
