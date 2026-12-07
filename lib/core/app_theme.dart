import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../shared/workspace_motion.dart';

abstract final class AppTheme {
  // Use the actual Apple platform system font; never redistribute SF files.
  static bool get appleNative => !kIsWeb && (defaultTargetPlatform==TargetPlatform.iOS || defaultTargetPlatform==TargetPlatform.macOS);
  static const appleFont = '.SF UI Text';
  static String get interfaceFont => appleNative ? appleFont : !kIsWeb && defaultTargetPlatform==TargetPlatform.windows ? 'Segoe UI' : 'Roboto';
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
    textTheme: ShadTextTheme(family: interfaceFont),
    colorScheme: const ShadBlueColorScheme.light(
      background: Color(0xFFF8F9FB), foreground: Color(0xFF202632),
      card: Color(0xFFFFFFFF), popover: Color(0xFFFFFFFF),
      primary: Color(0xFF205C92), primaryForeground: Color(0xFFFFFFFF),
      secondary: Color(0xFFEAF0F6), secondaryForeground: Color(0xFF172A3D),
      muted: Color(0xFFEAF0F6), mutedForeground: Color(0xFF536678),
      accent: Color(0xFFDDEBF8), accentForeground: Color(0xFF205C92),
      border: Color(0xFFDCE5EE), input: Color(0xFFDCE5EE),
      ring: Color(0xFF205C92),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static final dark = ShadThemeData(
    brightness: Brightness.dark,
    textTheme: ShadTextTheme(family: interfaceFont),
    colorScheme: const ShadBlueColorScheme.dark(
      // A single steel-navy palette: surfaces are lighter than the canvas,
      // rather than black/gray panels dropped over a blue background.
      background: Color(0xFF142638), foreground: Color(0xFFEFF5FC),
      card: Color(0xFF20364B), popover: Color(0xFF263D53),
      primary: Color(0xFFB7D9FA), primaryForeground: Color(0xFF152D45),
      secondary: Color(0xFF294258), secondaryForeground: Color(0xFFEFF5FC),
      muted: Color(0xFF294258), mutedForeground: Color(0xFFB8CDDF),
      accent: Color(0xFF34526D), accentForeground: Color(0xFFE2F0FF),
      border: Color(0xFF3B536B), input: Color(0xFF3B536B),
      ring: Color(0xFFB7D9FA),
    ),
    radius: const BorderRadius.all(Radius.circular(12)),
  );

  static ThemeData material(BuildContext context, ThemeData base) {
    final isDark=base.brightness==Brightness.dark;
    final s = (isDark ? dark : light).colorScheme;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: s.border),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: interfaceFont,bodyColor:s.foreground,displayColor:s.foreground),
      colorScheme: base.colorScheme.copyWith(
        primary: s.primary, onPrimary: s.primaryForeground,
        surface: s.card, onSurface: s.foreground,
        onSurfaceVariant: s.mutedForeground, outline: s.border,
        secondary: isDark?s.secondary:base.colorScheme.secondary,
        onSecondary: isDark?s.secondaryForeground:base.colorScheme.onSecondary,
        secondaryContainer: isDark?s.accent:base.colorScheme.secondaryContainer,
        onSecondaryContainer: isDark?s.accentForeground:base.colorScheme.onSecondaryContainer,
        surfaceContainerLowest: isDark?s.background:base.colorScheme.surfaceContainerLowest,
        surfaceContainerLow: isDark?s.card:base.colorScheme.surfaceContainerLow,
        surfaceContainer: isDark?s.card:base.colorScheme.surfaceContainer,
        surfaceContainerHigh: isDark?s.secondary:base.colorScheme.surfaceContainerHigh,
        surfaceContainerHighest: isDark?s.muted:base.colorScheme.surfaceContainerHighest,
        surfaceTint: isDark?Colors.transparent:base.colorScheme.surfaceTint,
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
