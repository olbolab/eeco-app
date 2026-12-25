import 'package:eeco_app/core/theme.dart';
import 'package:eeco_app/features/calculators/calculators_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

void main() {
  test('server color wins; invalid or missing falls back to built-in element color', () {
    expect(elementColor('wood', '#112233'), const Color(0xFF112233));
    expect(elementColor('wood', 'oops'), elementColor('wood'));
    expect(elementColor(null), const Color(0xFF9E9E9E));
  });

  test('five elements have their own tokens, separate from the brand palette', () {
    const e = ElementColors.standard;
    expect(elementColor('wood'), e.wood);
    expect(elementColor('fire'), e.fire);
    expect(elementColor('earth'), e.earth);
    expect(elementColor('metal'), const Color(0xFFFFFFFF));
    expect(elementColor('water'), e.water);
    // Вода не збігається з брендовим синім, Дерево — з брендовим зеленим.
    expect(e.water, isNot(EecoColors.blue));
    expect(e.wood, isNot(EecoColors.green));
    expect(eecoTheme().extension<ElementColors>(), isNotNull);
  });

  test('text on element colors and light elements get an outline', () {
    final e = ElementColors.standard;
    for (final c in [e.wood, e.fire, e.earth, e.metal, e.water]) {
      expect(_contrast(ElementColors.onColor(c), c), greaterThanOrEqualTo(4.5), reason: '$c');
    }
    expect(ElementColors.edgeFor(e.metal), isNotNull);
    expect(ElementColors.edgeFor(e.earth), isNotNull);
    expect(ElementColors.edgeFor(e.water), isNull);
  });

  test('brand roles meet WCAG AA for text', () {
    final s = eecoTheme().colorScheme;
    expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.onSecondary, s.secondary), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.onSecondaryContainer, s.secondaryContainer), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.onTertiary, s.tertiary), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.onSurface, EecoColors.bg), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.onSurfaceVariant, s.surface), greaterThanOrEqualTo(4.5));
    expect(_contrast(s.outline, s.surface), greaterThanOrEqualTo(3));
  });

  test('dial sector uses the poster palette (A3 p. 9); active and inactive sectors share the colour', () {
    expect(dialSectorColor({'dial_element': 'fire'}, true), const Color(0xFFC96264));
    expect(dialSectorColor({'dial_element': 'fire'}, false), const Color(0xFFC96264));
    expect(dialSectorColor({'element': 'water'}, false), const Color(0xFF549FCA));
    expect(dialSectorColor({'dial_element': 'metal', 'element': 'fire'}, false), const Color(0xFFFEFEFE), reason: 'dial_element важливіший за element');
    expect(dialSectorColor({'element_color': '#123456'}, true), const Color(0xFF123456));
    expect(dialSectorColor({}, true), EecoColors.blue);
  });
}
