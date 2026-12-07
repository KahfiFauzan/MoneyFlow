import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/app_theme.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/sign_in_page.dart';
import 'workspace.dart';
import '../shared/moneyflow_language.dart';
import '../shared/first_run_welcome.dart';

class MoneyFlowApp extends StatefulWidget {
  const MoneyFlowApp({super.key, required this.preferences});
  final SharedPreferences preferences;
  @override
  State<MoneyFlowApp> createState() => _MoneyFlowAppState();
}
class _MoneyFlowAppState extends State<MoneyFlowApp> {
  late bool dark = widget.preferences.getBool('moneyflow_dark') ?? false;
  late bool english = widget.preferences.getBool('moneyflow_english') ?? false;
  late bool introSeen = widget.preferences.getBool('moneyflow_intro_seen_v1') ?? false;
  Future<void> finishIntro() async {
    try { await widget.preferences.setBool('moneyflow_intro_seen_v1', true); } catch (_) {}
    if(mounted) { setState(()=>introSeen=true); }
  }
  final auth = AuthRepository();
  late final changes = auth.changes;
  @override
  Widget build(BuildContext context) => MoneyFlowLanguage(english:english,onChange:(value){setState(()=>english=value);widget.preferences.setBool('moneyflow_english',value);},child:ShadApp(
    theme: AppTheme.light, darkTheme: AppTheme.dark,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    debugShowCheckedModeBanner: false, title: 'MoneyFlow',
    materialThemeBuilder: AppTheme.material,
    home: !introSeen ? FirstRunWelcome(onContinue:finishIntro) : StreamBuilder<User?>(stream: changes, builder: (context, snapshot) {
        if (snapshot.hasError) return const Scaffold(body: Center(child: Text('Sesi gagal dimuat. Buka ulang aplikasi.')));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) return SignInPage(auth: auth);
        return Workspace(key: ValueKey(user.uid), user: user, auth: auth,
          dark: dark, onThemeChanged: (value) {
            setState(() => dark = value);
            widget.preferences.setBool('moneyflow_dark', value);
          });
      }),
  ));
}
