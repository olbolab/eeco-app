import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'qi_day_card.dart' show qiDayElementColors;
import 'qi_map_view.dart' show qiCircleAngle;

/// Мітка на схемі-зірці: орган [organ] стоїть на промені стихії [element], у кружечку номер [ring] від центра
/// (0 рік, 1 місяць, 2 день, 3 година); [branch] = Гілка (підкреслено), інакше Стовбур.
class QiStarMark {
  const QiStarMark({
    required this.ring,
    required this.element,
    required this.organ,
    required this.branch,
  });
  final int ring;
  final String element;
  final String organ;
  final bool branch;
}

/// Мітки схеми (діаграма 232, Олена 27.12.2026) з результату `four_pillars`: Стовбур за верхньою стихією таблиці стор. 7,
/// Гілка за рідною стихією свого органа. Без часу народження стовпа години немає, малюється три кола.
List<QiStarMark> qiStarMarks(Map r) {
  const pillars = ['year', 'month', 'day', 'hour'];
  final marks = <QiStarMark>[];
  for (var i = 0; i < pillars.length; i++) {
    final p = pillars[i];
    if (r['${p}_stem'] == null) continue;
    marks.add(
      QiStarMark(
        ring: i,
        element: r['${p}_stem_element'] as String,
        organ: r['${p}_stem_organ'] as String,
        branch: false,
      ),
    );
    marks.add(
      QiStarMark(
        ring: i,
        element: r['${p}_branch_element'] as String,
        organ: r['${p}_branch_organ'] as String,
        branch: true,
      ),
    );
  }
  return marks;
}

/// Мітки-крапки (діаграма 233): Стовбур за стихією після стрілки на аркуші Олени, Гілка за таблицею сезонних стихій (28.12.2026).
List<QiStarMark> qiStarDotMarks(Map r) {
  const pillars = ['year', 'month', 'day', 'hour'];
  final marks = <QiStarMark>[];
  for (var i = 0; i < pillars.length; i++) {
    final p = pillars[i];
    if (r['${p}_stem'] == null) continue;
    marks.add(
      QiStarMark(
        ring: i,
        element: r['${p}_stem_dot'] as String,
        organ: '',
        branch: false,
      ),
    );
    marks.add(
      QiStarMark(
        ring: i,
        element: r['${p}_branch_dot'] as String,
        organ: '',
        branch: true,
      ),
    );
  }
  return marks;
}

/// Колір тексту (чорний або білий) з більшим контрастом на заливці [fill].
Color qiInkOn(Color fill) {
  double ratio(Color a, Color b) {
    final la = a.computeLuminance() + 0.05, lb = b.computeLuminance() + 0.05;
    return la > lb ? la / lb : lb / la;
  }

  const dark = Color(0xFF111111);
  return ratio(fill, dark) >= ratio(fill, Colors.white) ? dark : Colors.white;
}

/// «Kid» замість «KID»: підписи органів на схемі, як на малюнку Олени.
String qiOrganLabel(String code) =>
    code.isEmpty ? code : code[0] + code.substring(1).toLowerCase();

/// Схема-зірка: п'ять променів стихій (Вогонь угорі, далі за годинниковою стрілкою Земля, Метал, Вода, Дерево), на кожному
/// чотири кружечки від центра: рік, місяць, день, година.
class QiStarDiagram extends StatelessWidget {
  const QiStarDiagram({super.key, required this.marks, this.dots = false});
  final bool dots;
  final List<QiStarMark> marks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 320,
      height: 320,
      child: CustomPaint(
        key: Key(dots ? 'qi-star-dots' : 'qi-star'),
        painter: QiStarPainter(
          dots: dots,
          base: theme.textTheme.bodyMedium ?? const TextStyle(),
          marks: marks,
          ink: theme.brightness == Brightness.dark
              ? theme.colorScheme.onSurface
              : Colors.black87,
          disc: theme.brightness == Brightness.dark
              ? const Color(0xFF3A4652)
              : const Color(0xFFD9D9D9),
          ring: theme.brightness == Brightness.dark
              ? const Color(0xFFE8EDF2)
              : Colors.white,
        ),
      ),
    );
  }
}

class QiStarPainter extends CustomPainter {
  QiStarPainter({
    required this.base,
    required this.marks,
    this.dots = false,
    required this.ink,
    required this.disc,
    required this.ring,
  });
  final bool dots;
  final TextStyle base;
  final List<QiStarMark> marks;
  final Color ink;
  final Color disc;
  final Color ring;

  static const elements = ['fire', 'earth', 'metal', 'water', 'wood'];

  /// Відстань від центра до кружечка номер [i] на промені.
  static double ringDistance(int i) => 38.0 + i * 31;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, size.width / 2, Paint()..color = disc);
    // Кружечки кожного променя мають колір його стихії (палітра ван Кервеля, Олена 28.12.2026); видима обвідка потрібна для Металу й Землі.
    final edge = Paint()
      ..color = const Color(0xFF333333)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    for (final e in elements) {
      final a = qiCircleAngle(e);
      final fill = Paint()..color = qiDayElementColors[e] ?? ring;
      for (var i = 0; i < 4; i++) {
        final p = c + Offset(math.cos(a), math.sin(a)) * ringDistance(i);
        canvas.drawCircle(p, 14, fill);
        canvas.drawCircle(p, 14, edge);
      }
    }
    for (final e in elements) {
      for (var i = 0; i < 4; i++) {
        final here = marks.where((m) => m.element == e && m.ring == i).toList();
        if (here.isEmpty) continue;
        final a = qiCircleAngle(e);
        final p = c + Offset(math.cos(a), math.sin(a)) * ringDistance(i);
        if (dots) {
          final n = here.length;
          for (var k = 0; k < n; k++) {
            canvas.drawCircle(
              p + Offset(0, n == 1 ? 0 : (k - (n - 1) / 2) * 8),
              3.2,
              Paint()..color = qiInkOn(qiDayElementColors[e] ?? ring),
            );
          }
          continue;
        }
        final lines = [
          for (final m in here)
            TextPainter(
              text: TextSpan(
                text: qiOrganLabel(m.organ),
                style: base.copyWith(
                  color: qiInkOn(qiDayElementColors[e] ?? ring),
                  fontSize: here.length > 1 ? 8.5 : 10.5,
                  fontWeight: FontWeight.w700,
                  decoration: m.branch
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout(),
        ];
        final total = lines.fold<double>(0, (s, t) => s + t.height);
        var y = p.dy - total / 2;
        for (final t in lines) {
          t.paint(canvas, Offset(p.dx - t.width / 2, y));
          y += t.height;
        }
      }
    }
  }

  @override
  bool shouldRepaint(QiStarPainter old) =>
      old.marks != marks ||
      old.base != base ||
      old.dots != dots ||
      old.ink != ink ||
      old.disc != disc ||
      old.ring != ring;
}
