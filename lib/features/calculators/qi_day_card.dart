import 'package:material_ui/material_ui.dart';

import '../../core/calc_engine.dart';
import '../../core/theme.dart';
import '../atlas/atlas_screen.dart' show elementName;
import '../../l10n/app_localizations.dart';

/// Кольори стихій «Ван Кервель» (відповідь коледжу 25.12.2026), ті самі, що в «Карті Qi» і JetLag.
const Map<String, Color> qiDayElementColors = {
  'fire': Color(0xFFC96264),
  'earth': Color(0xFFF4E076),
  'wood': Color(0xFF67AD75),
  'water': Color(0xFF549FCA),
  'metal': Color(0xFFFEFEFE),
};

/// Світлий відтінок кольору стихії для тла картки (текст лишається темним і читається).
Color qiDayTint(String? element, [Brightness brightness = Brightness.light, Color? surface]) {
  final base = qiDayElementColors[element];
  if (base == null) return brightness == Brightness.dark ? (surface ?? EecoColors.sageSoft) : EecoColors.sageSoft;
  if (brightness == Brightness.dark) return Color.alphaBlend(base.withValues(alpha: 0.28), surface ?? const Color(0xFF16202A));
  return Color.alphaBlend(base.withValues(alpha: 0.35), Colors.white);
}

/// «S10B10»: номер Стовбура й Гілки дня.
String qiDayCode(Object? stem, Object? branch) => 'S${stem ?? '?'}B${branch ?? '?'}';

/// Картка «Ці дня»: код дня, Стовбур/Гілка латиницею й ієрогліфи; колір картки — стихія Стовбура дня.
/// Місце для місячної стоянки лишено порожнім: її додасть окремий рядок, коли коледж надасть розрахунок.
class QiDayCard extends StatelessWidget {
  const QiDayCard({super.key, required this.run, required this.output});
  final CalcRun run;
  final Map output;

  @override
  Widget build(BuildContext context) {
    final r = run.at(output['id'] as String);
    if (r is! Map) return const SizedBox.shrink();
    final element = r['stem_element'] as String?;
    final pair = '${r['pillar'] ?? ''}'.replaceAll(' / ', ' ');
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final base = qiDayElementColors[element] ?? EecoColors.blue;
    final edge = ElementColors.edgeFor(base, theme.brightness) ?? base;
    final ink = theme.brightness == Brightness.dark ? theme.colorScheme.onSurface : EecoColors.ink;
    return Container(
      key: const Key('qi-day-card'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: qiDayTint(element, theme.brightness, theme.colorScheme.surface), border: Border.all(color: edge), borderRadius: BorderRadius.circular(12)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(qiDayCode(r['stem_number'], r['branch_number']), key: const Key('qi-day-code'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(width: 12),
            Expanded(child: Text(pair, key: const Key('qi-day-pair'), style: theme.textTheme.titleMedium?.copyWith(color: ink))),
            Text('${r['pillar_zh'] ?? ''}', key: const Key('qi-day-zh'), style: theme.textTheme.headlineSmall?.copyWith(color: ink)),
          ]),
          if (element != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(elementName(l, element), key: const Key('qi-day-element'))),
        ]),
      ),
    );
  }
}
