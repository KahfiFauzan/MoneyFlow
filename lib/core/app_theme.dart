import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

abstract final class AppTheme {
  // Use the actual Apple platform system font; never redistribute SF files.
  static bool get appleNative => !kIsWeb && (defaultTargetPlatform==TargetPlatform.iOS || defaultTargetPlatform==TargetPlatform.macOS);
  static const appleFont = '.SF UI Text';
  static const brand = Color(0xFF14264A);
  static const income = Color(0xFF2459B8);
  static const expense = Color(0xFFB43A3A);
  static const incomeDark = Color(0xFF9AC8FF);
  static const expenseDark = Color(0xFFF0A0A0);

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;
  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static final light = ShadThemeData(
    brightness: Brightness.light,
    textTheme: appleNative ? ShadTextTheme(family: appleFont) : null,
    colorScheme: const ShadBlueColorScheme.light(
      background: Color(0xFFF4F7FB), foreground: Color(0xFF172437),
      card: Color(0xFFFFFFFF), popover: Color(0xFFFFFFFF),
      primary: Color(0xFF245DC0), primaryForeground: Color(0xFFFFFFFF),
      secondary: Color(0xFFEAF0F7), secondaryForeground: Color(0xFF172437),
      muted: Color(0xFFEAF0F7), mutedForeground: Color(0xFF53657D),
      accent: Color(0xFFE5EEFF), accentForeground: Color(0xFF245DC0),
      border: Color(0xFFD7E1EE), input: Color(0xFFD7E1EE),
      ring: Color(0xFF245DC0),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static final dark = ShadThemeData(
    brightness: Brightness.dark,
    textTheme: appleNative ? ShadTextTheme(family: appleFont) : null,
    colorScheme: const ShadBlueColorScheme.dark(
      background: Color(0xFF12171F), foreground: Color(0xFFF2F4F7),
      card: Color(0xFF1D242E), popover: Color(0xFF1D242E),
      primary: Color(0xFF94BEF5), primaryForeground: Color(0xFF172B48),
      secondary: Color(0xFF252D38), secondaryForeground: Color(0xFFF2F4F7),
      muted: Color(0xFF252D38), mutedForeground: Color(0xFFADB7C4),
      accent: Color(0xFF29384C), accentForeground: Color(0xFFDCE9FA),
      border: Color(0xFF343E4B), input: Color(0xFF343E4B),
      ring: Color(0xFF94BEF5),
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
