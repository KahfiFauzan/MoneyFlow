import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

abstract final class AppTheme {
  static const income = Color(0xFF15803D);
  static const expense = Color(0xFFB91C1C);
  static const incomeDark = Color(0xFF86EFAC);
  static const expenseDark = Color(0xFFFCA5A5);
  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;
  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static ShadThemeData light = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadBlueColorScheme.light(
      background: Color(0xFFFAFBFC), foreground: Color(0xFF172033),
      primary: Color(0xFF1D4ED8), border: Color(0xFFDFE4EC),
      mutedForeground: Color(0xFF526176),
    ),
    radius: const BorderRadius.all(Radius.circular(8)),
  );
  static ShadThemeData dark = ShadThemeData(
    brightness: Brightness.dark,
    colorScheme: const ShadBlueColorScheme.dark(
      background: Color(0xFF101827), card: Color(0xFF182335),
      popover: Color(0xFF182335), foreground: Color(0xFFE8EEF8),
      border: Color(0xFF334155), primary: Color(0xFF93C5FD),
      primaryForeground: Color(0xFF14213B),
    ),
    radius: const BorderRadius.all(Radius.circular(8)),
  );

  static ThemeData material(BuildContext context, ThemeData base) {
    final s = (base.brightness == Brightness.dark ? dark : light).colorScheme;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: s.border),
    );
    return base.copyWith(
      scaffoldBackgroundColor: s.background,
      cardColor: s.card,
      dividerColor: s.border,
      appBarTheme: AppBarTheme(
        backgroundColor: s.background, foregroundColor: s.foreground,
        surfaceTintColor: Colors.transparent, elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: outline, enabledBorder: outline,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68, backgroundColor: s.background,
        indicatorColor: s.accent, surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: s.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
