import 'package:material_ui/material_ui.dart';

/// Фірмова палітра коледжу (брендбук): синій, зелений, салатовий, білий, жовтий.
/// Ролі: синій — основний (шапка, головні кнопки, активне меню); зелений — підтримка
/// (прогрес, успіх, іконки); салатовий і білий — поверхні; жовтий — рідкісний акцент.
/// Палітра НЕ стосується п'яти первоелементів: для них окремі токени [ElementColors].
class EecoColors {
  // Брендбук (кольори зняті з файлу палітри піксель у піксель).
  static const blue = Color(0xFF0F5A97);
  static const green = Color(0xFF189B6D);
  static const sage = Color(0xFFC6DAB5);
  static const white = Color(0xFFFFFFFF);
  static const yellow = Color(0xFFF3E976);

  // Похідні відтінки для доступності (WCAG AA) і поверхонь.
  /// Зелений для тексту: білий на [green] лише 3,5:1, а [greenText] на білому 5,8:1.
  static const greenText = Color(0xFF11744F);
  static const blueDeep = Color(0xFF0B3F6B);
  static const sageSoft = Color(0xFFE6F0DD);
  static const bg = Color(0xFFF5F8F1); // тло екранів: розбілений салатовий
  static const surface = white; // картки, листи, поля
  static const outline = Color(0xFF6F8360); // межі полів вводу, 4,1:1 на білому
  static const outlineSoft = Color(0xFFD5E3C9); // декоративні межі карток і роздільники
  static const ink = Color(0xFF14283C); // основний текст, 15:1 на білому
  static const inkMuted = Color(0xFF4A5A6A); // підписи, 7:1 на білому
  static const error = Color(0xFFB3261E);
  static const successBg = Color(0xFFE3F4EC);
  static const errorBg = Color(0xFFFBE9E7);
  static const disabledBg = Color(0xFFE3E8E0);
  static const disabledFg = Color(0xFF6B7680);

  /// Темно-синє тло заставки й шапки напрямів (колір заставки коледжу).
  static const splash = Color(0xFF212E4E);
  static const gold = yellow; // акцент на темному тлі (10,7:1 на [splash])
}

/// Кольори п'яти первоелементів (У-Сін) для атласу й калькуляторів.
/// Окрема система, не змішується з брендом: Дерево зелений, Вогонь червоний,
/// Земля жовтий, Метал білий, Вода чорний (не синій, щоб не плутати з брендовим синім).
@immutable
class ElementColors extends ThemeExtension<ElementColors> {
  const ElementColors({
    this.wood = const Color(0xFF2E7D32),
    this.fire = const Color(0xFFC62828),
    this.earth = const Color(0xFFE8B500),
    this.metal = const Color(0xFFFFFFFF),
    this.water = const Color(0xFF1B1F24),
    this.unknown = const Color(0xFF9E9E9E),
  });

  final Color wood, fire, earth, metal, water, unknown;

  static const standard = ElementColors();

  static ElementColors of(BuildContext context) => Theme.of(context).extension<ElementColors>() ?? standard;

  Color byCode(String? e) => switch (e) {
        'wood' => wood,
        'fire' => fire,
        'earth' => earth,
        'metal' => metal,
        'water' => water,
        _ => unknown,
      };

  /// Колір тексту поверх кольору елемента (контраст ≥ 4,5:1).
  static Color onColor(Color c) => c.computeLuminance() > 0.35 ? EecoColors.ink : Colors.white;

  /// Обвідка для світлих кольорів (Метал, Земля), щоб вони читалися на білому тлі.
  static Color? edgeFor(Color c) => c.computeLuminance() > 0.35 ? Color.lerp(c, Colors.black, 0.4) : null;

  @override
  ElementColors copyWith({Color? wood, Color? fire, Color? earth, Color? metal, Color? water, Color? unknown}) => ElementColors(
        wood: wood ?? this.wood,
        fire: fire ?? this.fire,
        earth: earth ?? this.earth,
        metal: metal ?? this.metal,
        water: water ?? this.water,
        unknown: unknown ?? this.unknown,
      );

  @override
  ElementColors lerp(ElementColors? other, double t) => other == null
      ? this
      : ElementColors(
          wood: Color.lerp(wood, other.wood, t)!,
          fire: Color.lerp(fire, other.fire, t)!,
          earth: Color.lerp(earth, other.earth, t)!,
          metal: Color.lerp(metal, other.metal, t)!,
          water: Color.lerp(water, other.water, t)!,
          unknown: Color.lerp(unknown, other.unknown, t)!,
        );
}

/// Колір із сервера (#RRGGBB) або null.
Color? parseHexColor(Object? v) {
  if (v is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(v)) return null;
  return Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
}

/// Колір елемента: колір із сервера має пріоритет (палітру веде коледж), інакше токен теми.
Color elementColor(String? e, [Object? serverColor]) => parseHexColor(serverColor) ?? ElementColors.standard.byCode(e);

/// Кружок елемента з обвідкою для світлих кольорів.
class ElementDot extends StatelessWidget {
  const ElementDot({super.key, required this.color, this.size = 16});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    final edge = ElementColors.edgeFor(color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: edge == null ? null : Border.all(color: edge, width: 1.5)),
    );
  }
}

ThemeData eecoTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: EecoColors.blue,
    onPrimary: Colors.white,
    primaryContainer: EecoColors.sageSoft,
    onPrimaryContainer: EecoColors.blue,
    secondary: EecoColors.greenText,
    onSecondary: Colors.white,
    secondaryContainer: EecoColors.sage,
    onSecondaryContainer: EecoColors.ink,
    tertiary: EecoColors.yellow,
    onTertiary: EecoColors.ink,
    tertiaryContainer: EecoColors.yellow,
    onTertiaryContainer: EecoColors.ink,
    error: EecoColors.error,
    onError: Colors.white,
    errorContainer: EecoColors.errorBg,
    onErrorContainer: EecoColors.error,
    surface: EecoColors.surface,
    onSurface: EecoColors.ink,
    onSurfaceVariant: EecoColors.inkMuted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: EecoColors.bg,
    surfaceContainer: EecoColors.bg,
    surfaceContainerHigh: EecoColors.sageSoft,
    surfaceContainerHighest: EecoColors.sageSoft,
    outline: EecoColors.outline,
    outlineVariant: EecoColors.outlineSoft,
    inverseSurface: EecoColors.ink,
    onInverseSurface: Colors.white,
    inversePrimary: EecoColors.yellow,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );
  const radius12 = BorderRadius.all(Radius.circular(12));
  const minTap = Size(64, 48);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: EecoColors.bg,
    extensions: const [ElementColors.standard],
    textTheme: base.textTheme.apply(bodyColor: EecoColors.ink, displayColor: EecoColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: EecoColors.blue,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    cardTheme: const CardThemeData(
      color: EecoColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)), side: BorderSide(color: EecoColors.outlineSoft)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: EecoColors.sage,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? EecoColors.blue : EecoColors.inkMuted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12,
            color: s.contains(WidgetState.selected) ? EecoColors.blue : EecoColors.inkMuted,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          )),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EecoColors.blue,
        foregroundColor: Colors.white,
        disabledBackgroundColor: EecoColors.disabledBg,
        disabledForegroundColor: EecoColors.disabledFg,
        minimumSize: minTap,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: EecoColors.blue, minimumSize: minTap, shape: const StadiumBorder()),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: EecoColors.blue,
        minimumSize: minTap,
        side: const BorderSide(color: EecoColors.blue, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: EecoColors.blue, minimumSize: const Size(48, 48))),
    chipTheme: const ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: EecoColors.sage,
      checkmarkColor: EecoColors.ink,
      side: BorderSide(color: EecoColors.sage),
      labelStyle: TextStyle(color: EecoColors.ink, fontWeight: FontWeight.w500),
      shape: StadiumBorder(),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: EecoColors.outline)),
      enabledBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: EecoColors.outline)),
      focusedBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: EecoColors.blue, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: EecoColors.error)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: EecoColors.error, width: 2)),
      labelStyle: TextStyle(color: EecoColors.inkMuted),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: EecoColors.yellow, textColor: EecoColors.ink),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: EecoColors.green, linearTrackColor: EecoColors.sageSoft, circularTrackColor: EecoColors.sageSoft),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: EecoColors.ink,
      contentTextStyle: TextStyle(color: Colors.white),
      actionTextColor: EecoColors.yellow,
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: EecoColors.outlineSoft, space: 1),
    listTileTheme: const ListTileThemeData(iconColor: EecoColors.blue),
    dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
    tabBarTheme: const TabBarThemeData(labelColor: EecoColors.blue, unselectedLabelColor: EecoColors.inkMuted, indicatorColor: EecoColors.blue),
  );
}

/// Плашка-сповіщення у фірмових кольорах (попередження — жовтий, успіх — зелений, помилка — червоний).
enum NoticeKind { warning, success, error }

class EecoNotice extends StatelessWidget {
  const EecoNotice({super.key, required this.text, this.kind = NoticeKind.warning, this.margin, this.textKey});
  final String text;
  final NoticeKind kind;
  final EdgeInsetsGeometry? margin;
  final Key? textKey;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (kind) {
      NoticeKind.warning => (EecoColors.yellow, EecoColors.ink),
      NoticeKind.success => (EecoColors.successBg, EecoColors.greenText),
      NoticeKind.error => (EecoColors.errorBg, EecoColors.error),
    };
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: radius12Geometry),
      child: Text(text, key: textKey, style: TextStyle(color: fg, fontWeight: FontWeight.w500)),
    );
  }
}

const radius12Geometry = BorderRadius.all(Radius.circular(12));
