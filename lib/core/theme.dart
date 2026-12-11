import 'package:material_ui/material_ui.dart';

class EecoColors {
  static const bg = Color(0xFF1B2A3F);
  static const surface = Color(0xFF263752);
  static const splash = Color(0xFF212E4E);
  static const gold = Color(0xFFD9C39A);
}

ThemeData eecoTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: EecoColors.gold, brightness: Brightness.dark).copyWith(
    surface: EecoColors.bg,
    primary: EecoColors.gold,
    onPrimary: EecoColors.bg,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EecoColors.bg,
    appBarTheme: const AppBarTheme(backgroundColor: EecoColors.bg, foregroundColor: EecoColors.gold, elevation: 0),
    cardTheme: const CardThemeData(color: EecoColors.surface),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: EecoColors.surface, indicatorColor: Color(0x33D9C39A)),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}
