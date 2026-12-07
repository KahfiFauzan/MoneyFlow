import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'core/app_theme.dart';
import 'features/wallets/domain/card_catalog.dart';
import 'preview/preview_shell.dart';
import 'shared/moneyflow_language.dart';
import 'shared/first_run_welcome.dart';
import 'package:shared_preferences/shared_preferences.dart';

// This entry point never initializes Firebase or touches account data.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PreviewApp());
}

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});
  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  bool dark = Uri.base.queryParameters['theme'] == 'dark';
  bool english=Uri.base.queryParameters['lang']=='en';
  bool languageChanged=false;
  bool showIntro=Uri.base.queryParameters['page']=='welcome';
  @override void initState(){super.initState();_loadLanguage();}
  Future<void> _loadLanguage() async {try{final prefs=await SharedPreferences.getInstance();if(mounted&&!languageChanged&&!const ['id','en'].contains(Uri.base.queryParameters['lang']))setState(()=>english=prefs.getBool('moneyflow_preview_english')??false);}catch(_){}}
  Future<void> _setLanguage(bool value) async {setState((){english=value;languageChanged=true;});try{final prefs=await SharedPreferences.getInstance();await prefs.setBool('moneyflow_preview_english',value);}catch(_){}}
  @override
  Widget build(BuildContext context) => MoneyFlowLanguage(english:english,onChange:_setLanguage,child:ShadApp(
    title: 'MoneyFlow Preview',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    materialThemeBuilder: AppTheme.material,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: showIntro ? FirstRunWelcome(onContinue:()=>setState(()=>showIntro=false)) : PreviewShell(dark: dark, onTheme: () => setState(() => dark = !dark),
      initialPreset: CardCatalog.byId(Uri.base.queryParameters['gallery']),
      desktopPreview: const ['desktop','tablet'].contains(Uri.base.queryParameters['layout']),
      showGuideOnStart:Uri.base.queryParameters['guide']=='on' && Uri.base.queryParameters['page']==null && Uri.base.queryParameters['gallery']==null,
      initialPage: switch (Uri.base.queryParameters['page'] ?? (Uri.base.queryParameters['gallery']!=null?'wallets':null)) {
        'wallets' || 'wallet' || 'wallet-picker' => 2, 'assistant' => 6, 'bills' => 7, 'subscriptions'=>4, 'installments'=>9, 'reports'=>3, 'transactions'=>1, 'calendar'=>5, 'nfc'=>8, _ => 0,
      }),
  ));
}
