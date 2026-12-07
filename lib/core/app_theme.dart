import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../shared/workspace_motion.dart';

abstract final class AppTheme {
  // Use the actual Apple platform system font; never redistribute SF files.
  static bool get appleNative => !kIsWeb && (defaultTargetPlatform==TargetPlatform.iOS || defaultTargetPlatform==TargetPlatform.macOS);
  static const appleFont = '.SF UI Text';
  static const brand = Color(0xFF203142);
  static const income = Color(0xFF246650);
  static const expense = Color(0xFFAD4946);
  static const incomeDark = Color(0xFF8CCAB5);
  static const expenseDark = Color(0xFFE8A29F);

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;
  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static final light = ShadThemeData(
    brightness: Brightness.light,
    textTheme: appleNative ? ShadTextTheme(family: appleFont) : null,
    colorScheme: const ShadBlueColorScheme.light(
      background: Color(0xFFF5F5F2), foreground: Color(0xFF20262B),
      card: Color(0xFFFFFFFF), popover: Color(0xFFFFFFFF),
      primary: Color(0xFF345D84), primaryForeground: Color(0xFFFFFFFF),
      secondary: Color(0xFFEBEDEB), secondaryForeground: Color(0xFF20262B),
      muted: Color(0xFFEBEDEB), mutedForeground: Color(0xFF5D666C),
      accent: Color(0xFFE3EBF1), accentForeground: Color(0xFF345D84),
      border: Color(0xFFDADFDA), input: Color(0xFFDADFDA),
      ring: Color(0xFF345D84),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static final dark = ShadThemeData(
    brightness: Brightness.dark,
    textTheme: appleNative ? ShadTextTheme(family: appleFont) : null,
    colorScheme: const ShadBlueColorScheme.dark(
      background: Color(0xFF191C20), foreground: Color(0xFFF0F1EF),
      card: Color(0xFF22262B), popover: Color(0xFF22262B),
      primary: Color(0xFFA4C6E2), primaryForeground: Color(0xFF1B2C3B),
      secondary: Color(0xFF2B3035), secondaryForeground: Color(0xFFF0F1EF),
      muted: Color(0xFF2B3035), mutedForeground: Color(0xFFADB4B9),
      accent: Color(0xFF303B46), accentForeground: Color(0xFFD6E3ED),
      border: Color(0xFF373D43), input: Color(0xFF373D43),
      ring: Color(0xFFA4C6E2),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static ThemeData material(BuildContext context, ThemeData base) {
    final s = (base.brightness == Brightness.dark ? dark : light).colorScheme;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: s.border),
    );
    return base.copyWith(
      textTheme: appleNative ? base.textTheme.apply(fontFamily: appleFont) : base.textTheme,
      colorScheme: base.colorScheme.copyWith(
        primary: s.primary, onPrimary: s.primaryForeground,
        surface: s.card, onSurface: s.foreground,
        onSurfaceVariant: s.mutedForeground, outline: s.border,
        error: base.brightness == Brightness.dark ? expenseDark : expense,
      ),
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        ...base.pageTransitionsTheme.builders,
        TargetPlatform.windows: const WorkspaceRouteMotion(),
        TargetPlatform.linux: const WorkspaceRouteMotion(),
        TargetPlatform.fuchsia: const WorkspaceRouteMotion(),
      }),
      scaffoldBackgroundColor: s.background,
      cardColor: s.card, dividerColor: s.border,
      appBarTheme: AppBarTheme(
        backgroundColor: s.background, foregroundColor: s.foreground,
        surfaceTintColor: Colors.transparent, elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: outline, enabledBorder: outline,
        focusedBorder: outline.copyWith(borderSide: BorderSide(color: s.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68, backgroundColor: s.background, indicatorColor: s.accent,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 10.5, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? s.primary : s.mutedForeground,
        )),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: s.background, indicatorColor: s.accent,
        selectedIconTheme: IconThemeData(color: s.primary),
        selectedLabelTextStyle: TextStyle(color: s.primary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(color: s.mutedForeground),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: s.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
