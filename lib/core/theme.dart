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
  /// У темній темі темні кольори (Вода) отримують світлу обвідку, щоб не зливатися з тлом.
  static Color? edgeFor(Color c, [Brightness brightness = Brightness.light]) {
    final lum = c.computeLuminance();
    if (lum > 0.35) return Color.lerp(c, Colors.black, 0.4);
    if (brightness == Brightness.dark && lum < 0.08) return const Color(0xFF8497A8);
    return null;
  }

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
    final edge = ElementColors.edgeFor(color, Theme.of(context).brightness);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: edge == null ? null : Border.all(color: edge, width: 1.5)),
    );
  }
}

/// Палітра поверхонь і тексту однієї з двох тем. Бренд (шапка, акценти) однаковий; у темній темі
/// синій/зелений для тексту й кнопок світліші, щоб контраст лишався ≥ 4,5:1 (WCAG AA).
class _Palette {
  const _Palette({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.bg,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.outlineSoft,
    required this.sage,
    required this.sageSoft,
    required this.error,
    required this.errorBg,
    required this.disabledBg,
    required this.disabledFg,
    required this.onInverse,
    required this.inversePrimary,
  });
  final Brightness brightness;
  final Color primary, onPrimary, secondary, bg, surface, ink, inkMuted, outline, outlineSoft, sage, sageSoft, error, errorBg, disabledBg, disabledFg, onInverse, inversePrimary;

  _Palette withAccent({required Color primary, required Color onPrimary, required Color secondary}) => _Palette(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        bg: bg,
        surface: surface,
        ink: ink,
        inkMuted: inkMuted,
        outline: outline,
        outlineSoft: outlineSoft,
        sage: sage,
        sageSoft: sageSoft,
        error: error,
        errorBg: errorBg,
        disabledBg: disabledBg,
        disabledFg: disabledFg,
        onInverse: onInverse,
        inversePrimary: inversePrimary,
      );

  static const light = _Palette(
    brightness: Brightness.light,
    primary: EecoColors.blue,
    onPrimary: Colors.white,
    secondary: EecoColors.greenText,
    bg: EecoColors.bg,
    surface: EecoColors.surface,
    ink: EecoColors.ink,
    inkMuted: EecoColors.inkMuted,
    outline: EecoColors.outline,
    outlineSoft: EecoColors.outlineSoft,
    sage: EecoColors.sage,
    sageSoft: EecoColors.sageSoft,
    error: EecoColors.error,
    errorBg: EecoColors.errorBg,
    disabledBg: EecoColors.disabledBg,
    disabledFg: EecoColors.disabledFg,
    onInverse: Colors.white,
    inversePrimary: EecoColors.yellow,
  );

  /// Темна тема: тло #0E1822, текст #E6EDF3 (≈15:1), світлий синій #8CC3F0 (≈9:1 на поверхні).
  static const dark = _Palette(
    brightness: Brightness.dark,
    primary: Color(0xFF8CC3F0),
    onPrimary: Color(0xFF0A2540),
    secondary: Color(0xFF6FD6A6),
    bg: Color(0xFF0E1822),
    surface: Color(0xFF16242F),
    ink: Color(0xFFE6EDF3),
    inkMuted: Color(0xFFA8B8C6),
    outline: Color(0xFF8497A8),
    outlineSoft: Color(0xFF2B3C4A),
    sage: Color(0xFF2C4A3A),
    sageSoft: Color(0xFF1D3228),
    error: Color(0xFFFFB4AB),
    errorBg: Color(0xFF4A1F1B),
    disabledBg: Color(0xFF24323D),
    disabledFg: Color(0xFF8796A3),
    onInverse: Color(0xFF0E1822),
    inversePrimary: EecoColors.blue,
  );
}

/// Акцент факультету: шапка, активне меню й головні кнопки. Остеопатія — синій, акупунктура — зелений
/// (для тексту й шапки темніший зелений [EecoColors.greenText], бо білий на #189B6D дає лише 3,5:1).
/// Розділи, плитки й поверхні однакові для обох факультетів.
Color directionBarColor(String? direction) => direction == 'acupuncture' ? EecoColors.greenText : EecoColors.blue;

Color directionAccent(String? direction) => direction == 'acupuncture' ? EecoColors.greenText : EecoColors.blue;

/// Кольори плитки розділу головного екрана за брендбуком: розклад — синій, бібліотека — зелений,
/// «Моє навчання» — жовтий із темним значком; решта (інструменти) — світло-салатова підкладка.
(Color bg, Color fg)? sectionTileColors(String id) => switch (id) {
      'schedule' => (EecoColors.blue, Colors.white),
      'library' => (EecoColors.greenText, Colors.white),
      'study' => (EecoColors.yellow, EecoColors.ink),
      _ => null,
    };

ThemeData eecoTheme({String? direction}) => _build(_Palette.light, direction);

ThemeData eecoDarkTheme({String? direction}) => _build(_Palette.dark, direction);

ThemeData _build(_Palette p, [String? direction]) {
  final acu = direction == 'acupuncture';
  // Акупунктура: зелений акцент замість синього; у темній темі — світлий зелений для тексту, світло-синій стає другим.
  if (acu) {
    p = p.brightness == Brightness.dark
        ? p.withAccent(primary: p.secondary, onPrimary: const Color(0xFF06281A), secondary: p.primary)
        : p.withAccent(primary: EecoColors.greenText, onPrimary: Colors.white, secondary: EecoColors.blue);
  }
  final scheme = ColorScheme(
    brightness: p.brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.sageSoft,
    onPrimaryContainer: p.primary,
    secondary: p.secondary,
    onSecondary: p.onPrimary,
    secondaryContainer: p.sage,
    onSecondaryContainer: p.ink,
    tertiary: EecoColors.yellow,
    onTertiary: EecoColors.ink,
    tertiaryContainer: EecoColors.yellow,
    onTertiaryContainer: EecoColors.ink,
    error: p.error,
    onError: p.brightness == Brightness.light ? Colors.white : const Color(0xFF3B0A06),
    errorContainer: p.errorBg,
    onErrorContainer: p.error,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.inkMuted,
    surfaceContainerLowest: p.surface,
    surfaceContainerLow: p.bg,
    surfaceContainer: p.bg,
    surfaceContainerHigh: p.sageSoft,
    surfaceContainerHighest: p.sageSoft,
    outline: p.outline,
    outlineVariant: p.outlineSoft,
    inverseSurface: p.ink,
    onInverseSurface: p.onInverse,
    inversePrimary: p.inversePrimary,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );
  const radius12 = BorderRadius.all(Radius.circular(12));
  const minTap = Size(64, 48);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    extensions: const [ElementColors.standard],
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: directionBarColor(direction),
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: const BorderRadius.all(Radius.circular(16)), side: BorderSide(color: p.outlineSoft)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.sage,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? p.primary : p.inkMuted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12,
            color: s.contains(WidgetState.selected) ? p.primary : p.inkMuted,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          )),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        disabledBackgroundColor: p.disabledBg,
        disabledForegroundColor: p.disabledFg,
        minimumSize: minTap,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: p.surface, foregroundColor: p.primary, minimumSize: minTap, shape: const StadiumBorder()),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.primary,
        minimumSize: minTap,
        side: BorderSide(color: p.primary, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: p.primary, minimumSize: const Size(48, 48))),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.sage,
      checkmarkColor: p.ink,
      side: BorderSide(color: p.sage),
      labelStyle: TextStyle(color: p.ink, fontWeight: FontWeight.w500),
      shape: StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      border: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: p.outline)),
      enabledBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: p.outline)),
      focusedBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: p.primary, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: p.error)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius12, borderSide: BorderSide(color: p.error, width: 2)),
      labelStyle: TextStyle(color: p.inkMuted),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: EecoColors.yellow, textColor: EecoColors.ink),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: EecoColors.green, linearTrackColor: p.sageSoft, circularTrackColor: p.sageSoft),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: TextStyle(color: p.onInverse),
      actionTextColor: p.inversePrimary,
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: DividerThemeData(color: p.outlineSoft, space: 1),
    listTileTheme: ListTileThemeData(iconColor: p.primary),
    dialogTheme: DialogThemeData(backgroundColor: p.surface, surfaceTintColor: Colors.transparent),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.surface, surfaceTintColor: Colors.transparent),
    // Вкладки стоять у синій шапці, тож підписи білі.
    tabBarTheme: const TabBarThemeData(labelColor: Colors.white, unselectedLabelColor: Colors.white70, indicatorColor: EecoColors.yellow),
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
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final (bg, fg) = switch (kind) {
      NoticeKind.warning => (EecoColors.yellow, EecoColors.ink),
      NoticeKind.success => dark ? (const Color(0xFF173A2B), scheme.secondary) : (EecoColors.successBg, EecoColors.greenText),
      NoticeKind.error => (scheme.errorContainer, scheme.error),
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
