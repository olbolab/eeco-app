import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/calc_engine.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../atlas/atlas_screen.dart' show elementName;
import 'calculators_screen.dart' show locText;

/// Порядок кружечків У-Сін за малюнком Олени: Вогонь угорі, далі за годинниковою стрілкою.
const qiMapCircleOrder = ['fire', 'earth', 'metal', 'water', 'wood'];

/// Кут (радіани) центра кружечка стихії на колі: Вогонь угорі (−90°), далі кроком 72°.
double qiCircleAngle(String element) =>
    (-90 + 72 * qiMapCircleOrder.indexOf(element)) * math.pi / 180;

/// Вивід відкрито, коли порожніх домів не більше одного (визначення: `hide_if_filled: map.zfx.pending`): для дат із ZFX замість карти й проміжних значень
/// стоїть коротке повідомлення (`qi_zfx_pending`): діагностика з ZFX складніша, її коледж додасть окремим етапом.
bool qiOutputHidden(Map output, CalcRun run) {
  final path = output['hide_if_filled'];
  if (path is! String) return false;
  final v = run.at(path);
  return v is String ? v.isNotEmpty : v == true;
}

/// Карта Qi у списку виводів калькулятора: карта, повідомлення «ще готується» або «дата поза таблицею».
class QiMapOutput extends StatelessWidget {
  const QiMapOutput({
    super.key,
    required this.output,
    required this.run,
    required this.def,
    required this.lang,
  });
  final Map output;
  final CalcRun run;
  final Map<String, dynamic> def;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final texts = (def['texts'] as Map?) ?? {};
    final map = run.at(output['id'] as String);
    if (map is! Map) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          locText(texts['qi_out_of_range'], lang) ?? '',
          key: const Key('qi-out-of-range'),
        ),
      );
    }
    if (qiOutputHidden(output, run)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          locText(texts['qi_zfx_pending'], lang) ?? '',
          key: const Key('qi-zfx-pending'),
        ),
      );
    }
    return QiMapView(
      key: const Key('qi-map-view'),
      map: Map<String, dynamic>.from(map),
      def: def,
      lang: lang,
    );
  }
}

/// «Карта Qi»: п'ять кружечків У-Сін, у них точки й букви органів (Стовбур, Гілка, органи Шару).
/// Дані: результат операції `qi_map` рушія (`map`), тексти з визначення калькулятора.
class QiMapView extends StatelessWidget {
  const QiMapView({
    super.key,
    required this.map,
    required this.def,
    required this.lang,
  });
  final Map<String, dynamic> map;
  final Map<String, dynamic> def;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final texts = (def['texts'] as Map?) ?? {};
    String say(String key) => locText(texts[key], lang) ?? key;
    final zfx = (map['zfx'] as Map).cast<String, dynamic>();
    final zfxElements = (zfx['elements'] as List).cast<String>();
    final meridians = (zfx['meridians'] as List).cast<String>();
    final skq = (map['skq'] as List).cast<String>();
    final layer = (map['layer'] as List).cast<String>();
    final dots = (map['dots'] as Map).cast<String, dynamic>();
    final colors = ElementColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Semantics(
            label: '${say('qi_stem')}, ${say('qi_branch')}, ${say('qi_layer')}',
            child: SizedBox(
              width: 330,
              height: 330,
              child: CustomPaint(
                key: const Key('qi-map'),
                painter: QiMapPainter(
                  map: map,
                  colors: colors,
                  ink: Theme.of(context).colorScheme.onSurface,
                  brightness: Theme.of(context).brightness,
                  base:
                      Theme.of(context).textTheme.bodyMedium ??
                      const TextStyle(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final e in qiMapCircleOrder)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElementDot(color: qiElementColor(e), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${elementName(l, e)}: ${dots[e] ?? 0}',
                    style: t.bodySmall,
                  ),
                ],
              ),
          ],
        ),
        Padding(
          key: const Key('qi-layer'),
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '${say('qi_layer')}: ${layer.join(' – ')}',
            style: t.titleSmall,
          ),
        ),
        Padding(
          key: const Key('qi-skq'),
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${say('qi_skq')}: ${skq.join(', ')}',
            style: t.titleSmall,
          ),
        ),
        Padding(
          key: const Key('qi-zfx'),
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            meridians.isEmpty
                ? '${say('qi_zfx')}: –'
                : '${say('qi_zfx')}: ${meridians.join(', ')} (${zfxElements.map((e) => elementName(l, e)).join(', ')})',
            style: t.titleSmall,
          ),
        ),
      ],
    );
  }
}

/// Малює карту: кружечки за стихіями, точки всередині кружечків, букви органів: Стовбур у кружечку жирно,
/// Інь-органи між кружечком і центром, Ян-органи зовні, Гілки з подвійною рискою, пунктирний Стовбур у рідній стихії.
/// Кольори стихій: колонка «Ван Кервель» від Олени Король (25.12): Вогонь #C96264, Земля #F4E076, Дерево #67AD75, Вода #549FCA, Метал #FEFEFE з контуром.
const qiPosterColors = <String, Color>{
  'fire': Color(0xFFC96264),
  'earth': Color(0xFFF4E076),
  'metal': Color(0xFFFEFEFE),
  'wood': Color(0xFF67AD75),
  'water': Color(0xFF549FCA),
};

/// Колір літер і точок усередині кружечка: темний або білий, що дає кращий контраст.
Color qiOnElement(String e) {
  final c = qiElementColor(e);
  const dark = Color(0xFF14202B);
  double contrast(Color a, Color b) {
    final l1 = a.computeLuminance() + 0.05, l2 = b.computeLuminance() + 0.05;
    return l1 > l2 ? l1 / l2 : l2 / l1;
  }

  return contrast(c, dark) >= contrast(c, Colors.white) ? dark : Colors.white;
}

Color qiElementColor(String e) => qiPosterColors[e] ?? const Color(0xFF9E9E9E);

class QiMapPainter extends CustomPainter {
  QiMapPainter({
    required this.map,
    required this.colors,
    required this.ink,
    required this.brightness,
    this.base = const TextStyle(),
  });
  final TextStyle base;
  final Map<String, dynamic> map;
  final ElementColors colors;
  final Color ink;
  final Brightness brightness;

  static const circleRadius = 36.0;
  static const ringRadius = 100.0;

  /// Центр кружечка стихії на полотні заданого розміру.
  static Offset circleCenter(Size size, String element) {
    final c = size.center(Offset.zero);
    final a = qiCircleAngle(element);
    return c + Offset(math.cos(a), math.sin(a)) * ringRadius;
  }

  TextPainter _text(
    String s, {
    bool bold = false,
    Color? color,
    double size = 13,
  }) => TextPainter(
    text: TextSpan(
      text: s,
      style: base.copyWith(
        color: color ?? ink,
        fontSize: size,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final dots = (map['dots'] as Map).cast<String, dynamic>();
    final items = (map['items'] as List).cast<Map>();
    final circlePath = Path();
    final textPaths = <Rect>[];

    for (final e in qiMapCircleOrder) {
      final c = circleCenter(size, e);
      final base = qiElementColor(e);
      circlePath.addOval(
        Rect.fromCircle(center: c, radius: circleRadius + 1.5),
      );
      canvas.drawCircle(c, circleRadius, Paint()..color = base);
      canvas.drawCircle(
        c,
        circleRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color =
              ElementColors.edgeFor(base, brightness) ??
              Color.lerp(base, Colors.black, 0.35)!,
      );
      // Точки: нижня половина кружечка, рядом.
      final n = (dots[e] as num?)?.toInt() ?? 0;
      for (var i = 0; i < n; i++) {
        final x = c.dx + (i - (n - 1) / 2) * 11;
        canvas.drawCircle(
          Offset(x, c.dy + 15),
          4,
          Paint()..color = qiOnElement(e),
        );
      }
    }

    // Букви: групуємо за кружечком і місцем (усередині / між кружечком і центром / зовні).
    final slots = <String, List<Map>>{};
    for (final it in items) {
      // Пунктирний Ствол стоїть усередині кружечка своєї стихії.
      final side = it['role'] == 'stem_native' ? 'in' : it['side'];
      slots.putIfAbsent('${it['element']}:$side', () => []).add({
        ...it,
        'side': side,
      });
    }
    final labelCenters = <String, Offset>{};
    slots.forEach((key, list) {
      final element = (list.first['element'] as String);
      final side = list.first['side'] as String;
      final inCircle = side == 'in';
      final c = circleCenter(size, element);
      final u = (c - center) / (c - center).distance;
      final tangent = Offset(-u.dy, u.dx);
      final anchor = switch (side) {
        'in' => c + const Offset(0, -10),
        'inner' => c - u * (circleRadius + 14),
        _ => c + u * (circleRadius + 14),
      };
      for (var i = 0; i < list.length; i++) {
        final it = list[i];
        final tp = _text(
          '${it['organ']}',
          bold: it['bold'] == true,
          size: it['bold'] == true ? 15 : 13,
          color: inCircle ? qiOnElement(element) : null,
        );
        final shift = side == 'in' ? 0.0 : (i - (list.length - 1) / 2) * 34;
        final pos = anchor + tangent * shift;
        final box = Rect.fromCenter(
          center: pos,
          width: tp.width,
          height: tp.height,
        );
        tp.paint(canvas, box.topLeft);
        textPaths.add(box.inflate(3));
        final line = Paint()
          ..color = inCircle ? qiOnElement(element) : ink
          ..strokeWidth = 1.4;
        if (it['underline'] == 2) {
          canvas.drawLine(
            box.bottomLeft + const Offset(0, 1),
            box.bottomRight + const Offset(0, 1),
            line,
          );
          canvas.drawLine(
            box.bottomLeft + const Offset(0, 4),
            box.bottomRight + const Offset(0, 4),
            line,
          );
        }
        if (it['dashed'] == true) {
          final r = box.inflate(2);
          _dashedRect(
            canvas,
            r,
            Paint()
              ..color = (inCircle ? qiOnElement(element) : ink).withValues(
                alpha: 0.85,
              )
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        }
        if (it['role'] == 'layer') labelCenters['${it['organ']}'] = pos;
      }
    });
    // Орган Шару: лінія між двома органами.
    final layer = (map['layer'] as List).cast<String>();
    if (layer.length == 2 &&
        labelCenters.containsKey(layer[0]) &&
        labelCenters.containsKey(layer[1])) {
      // Лінія йде під кружечками й підписами, не перетинаючи їх.
      var clip = Path()..addRect(Offset.zero & size);
      clip = Path.combine(PathOperation.difference, clip, circlePath);
      for (final r in textPaths) {
        clip = Path.combine(PathOperation.difference, clip, Path()..addRect(r));
      }
      canvas.save();
      canvas.clipPath(clip);
      // Пряма лінія (дуги Олена не просила); тонша й світліша, щоб не читалась як частина кружечків.
      canvas.drawLine(
        labelCenters[layer[0]]!,
        labelCenters[layer[1]]!,
        Paint()
          ..color = ink.withValues(alpha: 0.55)
          ..strokeWidth = 1.1,
      );
      canvas.restore();
    }
  }

  void _dashedRect(Canvas canvas, Rect r, Paint p) {
    void dash(Offset a, Offset b) {
      final d = (b - a);
      final len = d.distance;
      final u = d / len;
      for (var s = 0.0; s < len; s += 6) {
        canvas.drawLine(a + u * s, a + u * math.min(s + 3, len), p);
      }
    }

    dash(r.topLeft, r.topRight);
    dash(r.topRight, r.bottomRight);
    dash(r.bottomRight, r.bottomLeft);
    dash(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(covariant QiMapPainter old) =>
      old.map != map || old.brightness != brightness;
}
