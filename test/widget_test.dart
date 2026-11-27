import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/main.dart';

void main() {
  test('formats rupiah values correctly', () {
    expect(idr(0), 'Rp 0');
    expect(idr(1250000), 'Rp 1.250.000');
    expect(idr(-15000), '−Rp 15.000');
  });

  test('shows Indonesian abbreviated month labels', () {
    expect(monthLabel(DateTime(2026, 1, 1)), 'Jan');
    expect(monthLabel(DateTime(2026, 11, 28)), 'Nov');
  });
}
