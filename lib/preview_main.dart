import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'core/app_theme.dart';
import 'preview/subscription_preview.dart';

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
  bool dark = false;
  @override
  Widget build(BuildContext context) => ShadApp(
    title: 'MoneyFlow Preview',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    materialThemeBuilder: AppTheme.material,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: SubscriptionPreview(dark: dark, onToggleTheme: () => setState(() => dark = !dark)),
  );
}
