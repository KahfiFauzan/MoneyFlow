import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyflow/core/app_theme.dart';
import 'package:moneyflow/features/auth/domain/auth_actions.dart';
import 'package:moneyflow/features/auth/presentation/sign_in_page.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class TestAuth implements AuthActions {
  int resetCalls = 0;
  int loginCalls=0,registerCalls=0,googleCalls=0;
  String? submittedName,submittedEmail;
  bool failLogin=false,failRegister=false;
  bool failReset = false;
  bool failGoogle = false;
  @override
  bool get supportsGoogle => true;
  @override
  Future<void> signIn(String email, String password) async {loginCalls++;submittedEmail=email;if(failLogin)throw FirebaseAuthException(code:'invalid-credential');}
  @override
  Future<void> register(String name, String email, String password) async {registerCalls++;submittedName=name;submittedEmail=email;if(failRegister)throw FirebaseAuthException(code:'email-already-in-use');}
  @override
  Future<void> reset(String email) async {
    resetCalls++;
    if (failReset) throw FirebaseAuthException(code: 'network-request-failed');
  }
  @override
  Future<void> signInWithGoogle() async {
    googleCalls++;
    if (failGoogle) throw FirebaseAuthException(code: 'google-not-configured');
  }
}

Future<void> openAuth(WidgetTester tester, TestAuth auth) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ShadApp(theme: AppTheme.light,
    materialThemeBuilder: AppTheme.material, home: SignInPage(auth: auth)));
  await tester.pumpAndSettle();
}

Future<void> resetForm(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Lupa kata sandi?'));
  await tester.tap(find.text('Lupa kata sandi?'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), 'demo@example.com');
  await tester.ensureVisible(find.text('Kirim tautan reset'));
  await tester.tap(find.text('Kirim tautan reset'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login retries a credential error with trimmed email',(tester)async{
    final auth=TestAuth()..failLogin=true;
    await openAuth(tester,auth);
    await tester.enterText(find.byType(EditableText).at(0),' demo@example.com ');
    await tester.enterText(find.byType(EditableText).at(1),'password123');
    final submit=find.text('Masuk').last;
    await tester.ensureVisible(submit);await tester.pumpAndSettle();
    await tester.tap(submit.hitTestable());await tester.pumpAndSettle();
    expect(auth.loginCalls,1);expect(auth.submittedEmail,'demo@example.com');
    expect(find.textContaining('Email atau kata sandi MoneyFlow tidak cocok'),findsOneWidget);
    auth.failLogin=false;
    await tester.ensureVisible(submit);await tester.pumpAndSettle();
    await tester.tap(submit.hitTestable());await tester.pumpAndSettle();
    expect(auth.loginCalls,2);expect(tester.takeException(),isNull);
  });
  testWidgets('register calls auth and handles existing email',(tester)async{
    final auth=TestAuth()..failRegister=true;
    await openAuth(tester,auth);
    final link=find.text('Belum punya akun? Daftar');
    await tester.ensureVisible(link);await tester.pumpAndSettle();
    await tester.tap(link.hitTestable());await tester.pumpAndSettle();
    final fields=find.byType(EditableText);
    await tester.enterText(fields.at(0),'Kahfi');
    await tester.enterText(fields.at(1),'demo@example.com');
    await tester.enterText(fields.at(2),'password123');
    final submit=find.text('Buat akun').last;
    await tester.ensureVisible(submit);await tester.pumpAndSettle();
    await tester.tap(submit.hitTestable());await tester.pumpAndSettle();
    expect(auth.registerCalls,1);expect(auth.submittedName,'Kahfi');
    expect(find.textContaining('Email sudah terdaftar'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('Google action invokes provider once',(tester)async{
    final auth=TestAuth();
    await openAuth(tester,auth);
    await tester.tap(find.text('Lanjutkan dengan Google'));await tester.pumpAndSettle();
    expect(auth.googleCalls,1);expect(tester.takeException(),isNull);
  });
  testWidgets('password reset success is not presented as an error', (tester) async {
    final auth = TestAuth();
    await openAuth(tester, auth);
    await resetForm(tester);
    expect(auth.resetCalls, 1);
    expect(find.textContaining('Permintaan reset berhasil'), findsOneWidget);
    expect(find.textContaining('Gagal memproses'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset failure remains visible with no success message', (tester) async {
    final auth = TestAuth()..failReset = true;
    await openAuth(tester, auth);
    await resetForm(tester);
    expect(find.textContaining('Koneksi gagal'), findsOneWidget);
    expect(find.textContaining('Permintaan reset berhasil'), findsNothing);
  });

  testWidgets('Google configuration failure is actionable', (tester) async {
    final auth = TestAuth()..failGoogle = true;
    await openAuth(tester, auth);
    await tester.tap(find.text('Lanjutkan dengan Google'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SHA-1 APK'), findsOneWidget);
  });
}
