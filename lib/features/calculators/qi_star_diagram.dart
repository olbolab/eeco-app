import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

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

/// «Kid» замість «KID»: підписи органів на схемі, як на малюнку Олени.
String qiOrganLabel(String code) =>
    code.isEmpty ? code : code[0] + code.substring(1).toLowerCase();

/// Схема-зірка: п'ять променів стихій (Вогонь угорі, далі за годинниковою стрілкою Земля, Метал, Вода, Дерево), на кожному
/// чотири кружечки від центра: рік, місяць, день, година.
class QiStarDiagram extends StatelessWidget {
  const QiStarDiagram({super.key, required this.marks});
  final List<QiStarMark> marks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SizedBox(
        width: 320,
        height: 320,
        child: CustomPaint(
          key: const Key('qi-star'),
          painter: QiStarPainter(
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
      ),
    );
  }
}

class QiStarPainter extends CustomPainter {
  QiStarPainter({
    required this.base,
    required this.marks,
    required this.ink,
    required this.disc,
    required this.ring,
  });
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
    final fill = Paint()..color = ring;
    final edge = Paint()
      ..color = ink.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke;
    for (final e in elements) {
      final a = qiCircleAngle(e);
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
        final lines = [
          for (final m in here)
            TextPainter(
              text: TextSpan(
                text: qiOrganLabel(m.organ),
                style: base.copyWith(
                  color: ink,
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
      old.ink != ink ||
      old.disc != disc ||
      old.ring != ring;
}
