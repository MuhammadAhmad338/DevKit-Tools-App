import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color brand = Color(0xFF2563EB);
  static const Color brandDark = Color(0xFF60A5FA);
  static const Color accent = Color(0xFF14B8A6);
  static const Color accentDark = Color(0xFF2DD4BF);
  static const Color highlight = Color(0xFF06B6D4);
  static const Color favorite = Color(0xFFF59E0B);
  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static Color toolColor(BuildContext context, Color color) {
    return Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(color, Colors.white, .28)!
        : color;
  }

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final generated = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
    );
    final scheme = generated.copyWith(
      primary: dark ? brandDark : brand,
      onPrimary: dark ? const Color(0xFF07111F) : Colors.white,
      secondary: dark ? accentDark : accent,
      onSecondary: dark ? const Color(0xFF042F2E) : Colors.white,
      tertiary: highlight,
      surface: dark ? const Color(0xFF080D17) : const Color(0xFFF5F7FB),
      onSurface: dark ? const Color(0xFFF1F5F9) : const Color(0xFF172033),
      onSurfaceVariant: dark
          ? const Color(0xFFA8B3C5)
          : const Color(0xFF5B677A),
      outline: dark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
      outlineVariant: dark ? const Color(0xFF263348) : const Color(0xFFD8E0EC),
      surfaceContainerLowest: dark ? const Color(0xFF060A12) : Colors.white,
      surfaceContainerLow: dark
          ? const Color(0xFF0D1524)
          : const Color(0xFFF8FAFC),
      surfaceContainer: dark
          ? const Color(0xFF111B2D)
          : const Color(0xFFF0F4F9),
      surfaceContainerHigh: dark
          ? const Color(0xFF172235)
          : const Color(0xFFEBF0F7),
      surfaceContainerHighest: dark
          ? const Color(0xFF1D2A3E)
          : const Color(0xFFE8EEF8),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? const Color(0xFF0F1828) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF101A2B) : Colors.white,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: dark ? const Color(0xFF0D1524) : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: dark ? .22 : .13),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: dark ? const Color(0xFF0F1828) : Colors.white,
        selectedColor: scheme.primary.withValues(alpha: dark ? .2 : .12),
        disabledColor: scheme.surfaceContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: TextStyle(
          color: dark ? const Color(0xFFDCE9FF) : brand,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.primary,
        brightness: brightness,
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark
            ? const Color(0xFFE2E8F0)
            : const Color(0xFF172033),
        contentTextStyle: TextStyle(
          color: dark ? const Color(0xFF0F172A) : Colors.white,
          fontFamily: 'PlusJakartaSans',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: .3),
        selectionHandleColor: scheme.primary,
      ),
    );
  }
}
