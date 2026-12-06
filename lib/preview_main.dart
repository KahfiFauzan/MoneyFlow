import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'core/app_theme.dart';
import 'features/wallets/domain/card_catalog.dart';
import 'preview/preview_shell.dart';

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
  @override
  Widget build(BuildContext context) => ShadApp(
    title: 'MoneyFlow Preview',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    materialThemeBuilder: AppTheme.material,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: PreviewShell(dark: dark, onTheme: () => setState(() => dark = !dark),
      initialPreset: CardCatalog.byId(Uri.base.queryParameters['gallery']),
      desktopPreview: const ['desktop','tablet'].contains(Uri.base.queryParameters['layout']),
      initialPage: switch (Uri.base.queryParameters['page']) {
        'home' => 0, 'assistant' => 6, 'bills' => 7, _ => 2,
      }),
  );
}
