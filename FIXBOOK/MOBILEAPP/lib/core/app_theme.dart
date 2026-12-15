import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const ink = Color(0xFFEAF6F1);
  static const muted = Color(0xFF91A59F);
  static const line = Color(0x21B8FFE6);
  static const panel = Color(0xD10C1819);
  static const panelLight = Color(0xEB122323);
  static const acid = Color(0xFFC8FF45);
  static const aqua = Color(0xFF75F5D2);
  static const warning = Color(0xFFFFBD78);
  static const danger = Color(0xFFFF8585);
  static const background = Color(0xFF071011);
  static const input = Color(0xB8040B0C);

  static ThemeData get light {
    const scheme = ColorScheme.dark(
      primary: acid,
      onPrimary: Color(0xFF142000),
      secondary: aqua,
      onSecondary: Color(0xFF06201A),
      surface: panel,
      onSurface: ink,
      error: danger,
      onError: Color(0xFF240707),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      dividerColor: line,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: input,
        labelStyle: const TextStyle(color: muted, fontSize: 13),
        hintStyle: const TextStyle(color: Color(0xFF60736D), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: aqua),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: danger),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: danger),
        ),
      ),
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: acid,
          foregroundColor: const Color(0xFF142000),
          minimumSize: const Size.fromHeight(44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: .5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: aqua,
          minimumSize: const Size.fromHeight(42),
          side: const BorderSide(color: line),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: aqua,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xF2071011),
        indicatorColor: aqua.withValues(alpha: .1),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected) ? aqua : muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? aqua : muted,
          ),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        dividerColor: line,
        indicatorColor: aqua,
        labelColor: aqua,
        unselectedLabelColor: muted,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: ink,
          fontWeight: FontWeight.w600,
          letterSpacing: -2,
          height: .98,
        ),
        headlineSmall: TextStyle(
          color: ink,
          fontWeight: FontWeight.w600,
          letterSpacing: -1,
          height: 1.05,
        ),
        titleLarge: TextStyle(
          color: ink,
          fontWeight: FontWeight.w500,
          letterSpacing: -.7,
        ),
        titleMedium: TextStyle(color: ink, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: ink, height: 1.5),
        bodyMedium: TextStyle(color: muted, height: 1.55),
        bodySmall: TextStyle(color: muted, fontSize: 11),
      ),
    );
  }
}
