import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/features/auth/domain/auth_actions.dart';
import 'package:moneyflow/features/auth/presentation/sign_in_page.dart';

Future<void> openPreviewAuth(BuildContext context,{AuthMode mode=AuthMode.signIn}) => Navigator.of(context).push<void>(
  MaterialPageRoute(builder: (routeContext) => Scaffold(
    appBar: AppBar(title: const Text('Simulasi autentikasi')),
    body: SignInPage(initialMode:mode,auth: _PreviewAuth(() => Navigator.pop(routeContext))),
  )),
);

class _PreviewAuth implements AuthActions {
  _PreviewAuth(this.finish);
  final VoidCallback finish;
  @override
  bool get supportsGoogle => true;

  @override
  Future<void> reset(String email) async {}
  @override
  Future<void> signIn(String email, String password) async => finish();
  @override
  Future<void> register(String name, String email, String password) async => finish();
  @override
  Future<void> signInWithGoogle() async => finish();
}
