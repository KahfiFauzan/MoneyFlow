import 'package:flutter_test/flutter_test.dart';
import 'package:moneyflow/features/auth/domain/auth_messages.dart';

void main() {
  test('credential failure provides recovery options without exposing backend errors', () {
    expect(authMessage('invalid-credential'), contains('atur ulang kata sandi'));
    expect(authMessage('wrong-password'), authMessage('user-not-found'));
  });
  test('Google setup and browser errors have actionable messages', () {
    expect(authMessage('unauthorized-domain'), contains('Domain'));
    expect(authMessage('operation-not-allowed'), contains('Firebase'));
    expect(authMessage('popup-blocked'), contains('pop-up'));
    expect(authMessage('google-canceled'), 'Proses masuk dibatalkan.');
  });
}
