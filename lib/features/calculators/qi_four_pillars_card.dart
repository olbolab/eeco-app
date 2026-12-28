import 'package:material_ui/material_ui.dart';

import '../../core/calc_engine.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../atlas/atlas_screen.dart' show elementName;
import 'calculators_screen.dart' show locText;
import 'qi_day_card.dart' show qiDayElementColors;
import 'qi_star_diagram.dart';

/// Рядки таблиці місць за пошуковим запитом: збіг у назві будь-якою мовою, без урахування регістру.
List<Map> filterPlaces(List<Map> rows, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return rows;
  return [
    for (final r in rows)
      if (((r['label'] as Map?) ?? const {}).values.whereType<String>().any((t) => t.toLowerCase().contains(q))) r,
  ];
}

/// Вибір місця народження: список із пошуком (довгота й часова зона беруться з таблиці `qi_places` визначення).
Future<String?> pickPlace(BuildContext context, List<Map> rows, String lang, {String? current}) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      var query = '';
      return StatefulBuilder(builder: (ctx, setState) {
        final shown = filterPlaces(rows, query);
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.75,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  key: const Key('place-search'),
                  autofocus: false,
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.calcPlaceSearch),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final r = shown[i];
                    return ListTile(
                      key: Key('place:${r['id']}'),
                      title: Text(locText(r['label'], lang) ?? '${r['id']}'),
                      selected: r['id'] == current,
                      onTap: () => Navigator.of(ctx).pop('${r['id']}'),
                    );
                  },
                ),
              ),
            ]),
          ),
        );
      });
    },
  );
}

/// «Повна карта Qi»: чотири стовпи (рік, місяць, день, година). Стовбур у кольорі стихії верхнього рядка таблиці стор. 7, під ним Гілка; органи в дужках.
/// Нижче пояснення: виправлений час і зсув, перехід доби з 23:00, відсутність часу чи місця.
class FourPillarsCard extends StatelessWidget {
  const FourPillarsCard({super.key, required this.run, required this.output, required this.def, required this.lang});
  final CalcRun run;
  final Map output;
  final Map def;
  final String lang;

  String? _say(String key, [Map<String, Object?> args = const {}]) {
    final t = locText((def['texts'] as Map?)?[key], lang);
    return t == null ? null : args.entries.fold<String>(t, (s, e) => s.replaceAll('{${e.key}}', '${e.value ?? '—'}'));
  }

  @override
  Widget build(BuildContext context) {
    final r = run.at(output['id'] as String);
    final lt = run.at('lt');
    if (r is! Map || lt is! Map) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final ink = theme.brightness == Brightness.dark ? theme.colorScheme.onSurface : EecoColors.ink;
    final inRange = r['year_stem'] != null;
    final notes = <String>[
      if (!inRange) _say('qi4_out_of_range') ?? '',
      if (inRange && lt['time'] == null) _say('qi4_hour_unknown') ?? '',
      if (inRange && lt['time'] != null && lt['place_found'] != true) _say('qi4_place_none') ?? '',
      if (inRange && lt['place_found'] == true) _say('qi4_corrected', {'time': lt['time'], 'clock': lt['clock_time'], 'offset': lt['offset'], 'dst': lt['dst'], 'correction': lt['correction']}) ?? '',
      if (inRange && lt['day_date'] != lt['date']) _say('qi4_next_day', {'date': lt['day_date']}) ?? '',
    ].where((t) => t.isNotEmpty).toList();

    Widget half(Color fill, List<Widget> Function(Color) children, {required BorderRadius radius}) {
      final text = qiInkOn(fill);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(color: fill, borderRadius: radius),
        child: DefaultTextStyle.merge(style: TextStyle(color: text), textAlign: TextAlign.center, child: Column(children: children(text))),
      );
    }

    Widget pillar(String p) {
      final stemElement = r['${p}_stem_element'] as String?;
      final branchElement = r['${p}_branch_element'] as String?;
      final hasData = r['${p}_stem'] != null;
      final edge = hasData ? (ElementColors.edgeFor(qiDayElementColors[stemElement] ?? EecoColors.blue, theme.brightness) ?? EecoColors.blue) : theme.dividerColor;
      const bottom = BorderRadius.vertical(bottom: Radius.circular(9));
      return Expanded(
        child: Container(
          key: Key('pillar:$p'),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(border: Border.all(color: edge), borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(_say('qi4_$p') ?? p, style: theme.textTheme.labelMedium?.copyWith(color: ink), textAlign: TextAlign.center),
            ),
            if (hasData) ...[
              half(qiDayElementColors[stemElement] ?? theme.colorScheme.surface, (c) => [
                Text('${r['${p}_stem_label']}', key: Key('pillar:$p:stem'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: c)),
                Text('${r['${p}_stem_organ']}${stemElement == null ? '' : ' · ${elementName(l, stemElement)}'}', style: theme.textTheme.bodySmall?.copyWith(color: c)),
              ], radius: BorderRadius.zero),
              half(qiDayElementColors[branchElement] ?? theme.colorScheme.surface, (c) => [
                Text('${r['${p}_branch_label']}', key: Key('pillar:$p:branch'), style: theme.textTheme.titleMedium?.copyWith(color: c)),
                Text('${r['${p}_branch_organ']}${branchElement == null ? '' : ' · ${elementName(l, branchElement)}'}', style: theme.textTheme.bodySmall?.copyWith(color: c)),
              ], radius: bottom),
            ] else
              Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('—', key: Key('pillar:$p:empty'), style: theme.textTheme.titleLarge?.copyWith(color: ink))),
          ]),
        ),
      );
    }

    return Padding(
      key: const Key('four-pillars'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final p in const ['hour', 'day', 'month', 'year']) pillar(p)]),
        if (inRange) Padding(padding: const EdgeInsets.only(top: 12), child: Wrap(alignment: WrapAlignment.center, spacing: 16, runSpacing: 16, children: [QiStarDiagram(marks: qiStarMarks(r)), QiStarDiagram(marks: qiStarDotMarks(r), dots: true)])),
        for (final n in notes) Padding(padding: const EdgeInsets.only(top: 8), child: Text(n, key: const Key('four-pillars-note'), style: theme.textTheme.bodySmall)),
      ]),
    );
  }
}
