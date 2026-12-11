import 'package:material_ui/material_ui.dart';

/// Палітра коледжу (надана директором): синій, зелений, світло-зелений, білий, жовтий.
class EecoColors {
  static const blue = Color(0xFF0F5A97);
  static const green = Color(0xFF189B6D);
  static const sage = Color(0xFFC6DAB5);
  static const white = Color(0xFFFFFFFF);
  static const yellow = Color(0xFFF3E976);

  /// Темно-синє тло заставки й шапки напрямів (колір із зображення заставки).
  static const splash = Color(0xFF212E4E);

  static const bg = white;
  static const surface = Color(0xFFEAF2E2); // світло-зелений, розбілений для карток
  static const gold = yellow; // акцент на темному тлі
}

ThemeData eecoTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: EecoColors.blue, brightness: Brightness.light).copyWith(
    primary: EecoColors.blue,
    onPrimary: Colors.white,
    secondary: EecoColors.green,
    onSecondary: Colors.white,
    tertiary: EecoColors.yellow,
    onTertiary: const Color(0xFF1B2A3F),
    secondaryContainer: EecoColors.sage,
    onSecondaryContainer: const Color(0xFF16324A),
    surface: EecoColors.bg,
    onSurface: const Color(0xFF1B2A3F),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EecoColors.bg,
    appBarTheme: const AppBarTheme(backgroundColor: EecoColors.blue, foregroundColor: Colors.white, elevation: 0),
    cardTheme: const CardThemeData(color: EecoColors.surface, elevation: 0),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: EecoColors.surface, indicatorColor: EecoColors.yellow),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: EecoColors.green, foregroundColor: Colors.white)),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}
