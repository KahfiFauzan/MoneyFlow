import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

abstract final class AppTheme {
  static const brand = Color(0xFF142A50);
  static const income = Color(0xFF2453A6);
  static const expense = Color(0xFFB43A3A);
  static const incomeDark = Color(0xFF93C5FD);
  static const expenseDark = Color(0xFFF0A0A0);

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;
  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static final light = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadBlueColorScheme.light(
      background: Color(0xFFF5F6F8), foreground: Color(0xFF1C2736),
      card: Color(0xFFFFFFFF), popover: Color(0xFFFFFFFF),
      primary: Color(0xFF203C65), primaryForeground: Color(0xFFFFFFFF),
      secondary: Color(0xFFECEFF3), secondaryForeground: Color(0xFF1C2736),
      muted: Color(0xFFECEFF3), mutedForeground: Color(0xFF59687D),
      accent: Color(0xFFE9EFF9), accentForeground: Color(0xFF203C65),
      border: Color(0xFFDCE3ED), input: Color(0xFFDCE3ED),
      ring: Color(0xFF203C65),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static final dark = ShadThemeData(
    brightness: Brightness.dark,
    colorScheme: const ShadBlueColorScheme.dark(
      background: Color(0xFF101C30), foreground: Color(0xFFE8EEF8),
      card: Color(0xFF17263D), popover: Color(0xFF17263D),
      primary: Color(0xFF93C5FD), primaryForeground: Color(0xFF142A50),
      secondary: Color(0xFF21334E), secondaryForeground: Color(0xFFE8EEF8),
      muted: Color(0xFF21334E), mutedForeground: Color(0xFFABB9CE),
      accent: Color(0xFF263C5F), accentForeground: Color(0xFFBFDBFE),
      border: Color(0xFF354863), input: Color(0xFF354863),
      ring: Color(0xFF93C5FD),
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
      colorScheme: base.colorScheme.copyWith(
        primary: s.primary, onPrimary: s.primaryForeground,
        surface: s.card, onSurface: s.foreground,
        onSurfaceVariant: s.mutedForeground, outline: s.border,
        error: base.brightness == Brightness.dark ? expenseDark : expense,
      ),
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
