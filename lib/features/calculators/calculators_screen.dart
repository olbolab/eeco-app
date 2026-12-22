import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/calc_engine.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import '../atlas/atlas_screen.dart' show elementName;

final calculatorsProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/calculators'));
final calculatorProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, code) => ref.watch(apiProvider).getMap('/calculators/$code'));

class CalculatorsScreen extends ConsumerWidget {
  const CalculatorsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.calcTitle)),
      body: ref.watch(calculatorsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(calculatorsProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.calcEmpty, key: const Key('calc-empty'), textAlign: TextAlign.center)))
                : ListView(children: [
                    for (final c in items)
                      ListTile(
                        key: Key('calc:${c['code']}'),
                        leading: const Icon(Icons.calculate),
                        title: Text((c['title'] as String?) ?? c['code'] as String),
                        subtitle: Text('v${c['version']}'),
                        onTap: () => context.push('/calculators/${c['code']}'),
                      ),
                  ]),
          ),
    );
  }
}

/// Текст із визначення калькулятора: рядок або {uk,en,...} (мова користувача, потім en, потім будь-яка).
String? locText(dynamic v, String lang) {
  if (v is String) return v;
  if (v is Map) {
    final t = v[lang] ?? v['en'] ?? v.values.whereType<String>().firstOrNull;
    return t is String ? t : null;
  }
  return null;
}

/// ISO `YYYY-MM-DD` → `DD.MM.YYYY` для показа; пусто → «—».
String _fmtDate(String? iso) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso ?? '');
  return m == null ? '—' : '${m[3]}.${m[2]}.${m[1]}';
}

String _nowHm() {
  final n = DateTime.now();
  return '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
}

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key, required this.code});
  final String code;
  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final Map<String, dynamic> _input = {};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(calculatorProvider(widget.code));
    return Scaffold(
      appBar: AppBar(title: Text(async.asData?.value['title'] as String? ?? widget.code)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        // 404: калькулятора з таким кодом ще немає (контент надає коледж): це не проблема мережі.
        error: (e, _) => Center(child: Text(e is ApiException && !e.isNetwork ? l.soon : l.networkError)),
        data: (c) => _body(context, l, c),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, Map<String, dynamic> c) {
    final def = Map<String, dynamic>.from(c['definition'] as Map);
    final inputs = (def['inputs'] as List? ?? []).cast<Map>();
    for (final i in inputs) {
      _input.putIfAbsent(i['id'] as String, () => i['default'] == 'now' ? _nowHm() : (i['type'] == 'enum' ? i['default'] : null));
    }
    CalcRun? run;
    var unsupported = false;
    try {
      run = CalcEngine.run(def, _input);
    } on UnsupportedCalcOp {
      unsupported = true;
    }
    final lang = ref.watch(localeProvider).languageCode;
    final texts = (def['texts'] as Map?) ?? {};
    String? say(String key, Map<String, dynamic> args) {
      final t = (texts[key] as Map?)?[lang] ?? (texts[key] as Map?)?['en'];
      if (t is! String) return null;
      return args.entries.fold<String>(t, (s, e) => s.replaceAll('{${e.key}}', e.value is String ? elementName(l, e.value as String) : '${e.value ?? '—'}'));
    }

    final outputs = (def['outputs'] as List? ?? []).cast<Map>();
    final clock = outputs.where((o) => o['display'] == 'clock_highlight').firstOrNull;
    final slotTable = (def['tables'] as Map?)?.values.cast<dynamic>().where((t) => t is Map && (t['rows'] as List?)?.isNotEmpty == true && (t['rows'] as List).first is Map && ((t['rows'] as List).first as Map).containsKey('from')).firstOrNull;

    return ListView(padding: const EdgeInsets.all(16), children: [
      if (c['status'] != 'published')
        EecoNotice(key: const Key('calc-banner'), text: l.calcPlaceholderBanner, margin: const EdgeInsets.only(bottom: 12)),
      for (final i in inputs)
        if (i['type'] == 'enum')
          Padding(
            key: Key('input:${i['id']}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (locText(i['label'], lang) != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(locText(i['label'], lang)!, style: Theme.of(context).textTheme.titleSmall)),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final o in (i['options'] as List? ?? []).cast<Map>())
                  ChoiceChip(
                    key: Key('opt:${i['id']}:${o['value']}'),
                    label: Text(locText(o['label'], lang) ?? '${o['value']}'),
                    selected: _input[i['id']] == o['value'],
                    onSelected: (_) => setState(() => _input[i['id'] as String] = o['value']),
                  ),
              ]),
            ]),
          )
        else if (i['type'] == 'date')
          ListTile(
            key: Key('input:${i['id']}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(locText(i['label'], lang) ?? l.calcDate),
            trailing: Text(_fmtDate(_input[i['id']] as String?), style: Theme.of(context).textTheme.titleLarge),
            onTap: () async {
              final cur = DateTime.tryParse('${_input[i['id']] ?? ''}') ?? DateTime(1990, 1, 1);
              final d = await showDatePicker(context: context, initialDate: cur, firstDate: DateTime(1900), lastDate: DateTime(2050, 12, 31));
              if (d != null) setState(() => _input[i['id'] as String] = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
            },
          )
        else if (i['type'] == 'time')
          ListTile(
            key: Key('input:${i['id']}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(l.calcTime),
            trailing: Text(_input[i['id']] as String? ?? '--:--', style: Theme.of(context).textTheme.titleLarge),
            onTap: () async {
              final cur = (_input[i['id']] as String? ?? _nowHm()).split(':');
              final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: int.parse(cur[0]), minute: int.parse(cur[1])));
              if (t != null) setState(() => _input[i['id'] as String] = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
            },
          ),
      if (unsupported) Padding(padding: const EdgeInsets.all(12), child: Text(l.calcUpdateApp, key: const Key('calc-update'))),
      if (run != null) ...[
        if (clock != null && slotTable != null)
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(
                key: const Key('dial'),
                painter: DialPainter(rows: ((slotTable as Map)['rows'] as List).cast<Map>(), activeFrom: (run.ctx[(clock['id'] as String).split('.').first] as Map?)?['from'] as String?, time: _input.values.whereType<String>().firstOrNull),
              ),
            ),
          ),
        const SizedBox(height: 12),
        for (final o in outputs.where((o) => o['display'] != 'clock_highlight' && (o['only_if_empty'] == null || run!.at(o['only_if_empty'] as String) == null))) _OutputTile(output: o, run: run, lang: lang, elementLabels: _elementLabels(inputs, lang)),
        if (clock != null)
          Builder(builder: (_) {
            final v = run!.at(clock['id'] as String);
            return Text(v is Map ? '${l.calcActive}: ${v['meridian'] ?? '—'}' : l.calcNoSlot, key: const Key('calc-active'), style: Theme.of(context).textTheme.titleMedium);
          }),
        for (final e in run.explain)
          if (say(e.key, e.args) != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(say(e.key, e.args)!)),
      ],
    ]);
  }
}

/// Підписи значень перерахування (value → назва мовою користувача) з усіх enum-входів.
Map<String, String> _elementLabels(List<Map> inputs, String lang) => {
      for (final i in inputs.where((i) => i['type'] == 'enum'))
        for (final o in (i['options'] as List? ?? []).cast<Map>())
          '${o['value']}': locText(o['label'], lang) ?? '${o['value']}',
    };

class _OutputTile extends StatelessWidget {
  const _OutputTile({required this.output, required this.run, required this.lang, this.elementLabels = const {}});
  final Map output;
  final CalcRun run;
  final String lang;
  final Map<String, String> elementLabels;
  @override
  Widget build(BuildContext context) {
    final id = output['id'] as String;
    final v = run.at(id);
    final isPoint = output['type'] == 'point' && output['link'] == 'atlas' && v is String && v.isNotEmpty;
    final isElement = output['type'] == 'element' && v is String && v.isNotEmpty;
    // tone: plus/minus — зелена/червона картка (тонізація/седація); знак ± дублює колір.
    final tone = output['tone'];
    final dark = Theme.of(context).brightness == Brightness.dark; // у темній темі світліші тони для контрасту
    final toneColor = tone == 'plus' ? Color(dark ? 0xFF66BB6A : 0xFF2E7D32) : tone == 'minus' ? Color(dark ? 0xFFEF5350 : 0xFFC62828) : null;
    final baseTitle = locText(output['label'], lang) ?? id.split('.').last;
    final tile = ListTile(
      key: Key('out:$id'),
      contentPadding: toneColor == null ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12),
      leading: isElement ? ElementDot(color: ElementColors.standard.byCode(v), size: 20) : null,
      title: Text(toneColor == null ? baseTitle : '$baseTitle ${tone == 'plus' ? '(+)' : '(−)'}'),
      subtitle: Text(isElement ? (elementLabels[v] ?? elementName(AppLocalizations.of(context), v)) : '${v ?? '—'}', style: toneColor == null ? null : TextStyle(color: toneColor, fontWeight: FontWeight.w700, fontSize: 20)),
      trailing: isPoint ? const Icon(Icons.chevron_right) : null,
      onTap: isPoint ? () => context.push('/atlas/point/${Uri.encodeComponent(v)}') : null,
    );
    if (toneColor == null) return tile;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: toneColor.withValues(alpha: 0.10), border: Border.all(color: toneColor), borderRadius: BorderRadius.circular(12)),
      child: tile,
    );
  }
}

/// Колір сектора: якщо рядок таблиці має елемент (element / element_color) — колір первоелемента,
/// неактивні сектори приглушені; без елемента — нейтральні фірмові поверхні.
Color dialSectorColor(Map row, bool active) {
  final e = row['element'];
  final server = parseHexColor(row['element_color']);
  if (e is String || server != null) {
    final c = server ?? ElementColors.standard.byCode(e as String?);
    return active ? c : Color.alphaBlend(c.withValues(alpha: 0.35), Colors.white);
  }
  return active ? EecoColors.blue : EecoColors.sageSoft;
}

/// Циферблат 24 часа: сектора из таблицы определения, активный подсвечен, стрелка — выбранное время.
class DialPainter extends CustomPainter {
  DialPainter({required this.rows, this.activeFrom, this.time});
  final List<Map> rows;
  final String? activeFrom;
  final String? time;

  double _angle(String hm) {
    final p = hm.split(':');
    final m = int.parse(p[0]) * 60 + int.parse(p[1]);
    return -math.pi / 2 + m / 1440 * 2 * math.pi; // 00:00 сверху, по часовой
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final rect = Rect.fromCircle(center: c, radius: r);
    for (final row in rows) {
      final a0 = _angle(row['from'] as String);
      var a1 = _angle(row['to'] as String);
      if (a1 <= a0) a1 += 2 * math.pi;
      final active = row['from'] == activeFrom;
      final fill = dialSectorColor(row, active);
      canvas.drawArc(rect, a0, a1 - a0, true, Paint()..color = fill);
      canvas.drawArc(rect, a0, a1 - a0, true, Paint()..style = PaintingStyle.stroke..color = Colors.white..strokeWidth = 2);
      final mid = (a0 + a1) / 2;
      final tp = TextPainter(text: TextSpan(text: '${row['meridian'] ?? ''}', style: TextStyle(color: active ? ElementColors.onColor(fill) : EecoColors.ink, fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, c + Offset(math.cos(mid), math.sin(mid)) * r * 0.72 - Offset(tp.width / 2, tp.height / 2));
    }
    final act = rows.where((r) => r['from'] == activeFrom).firstOrNull;
    if (act != null) {
      final a0 = _angle(act['from'] as String);
      var a1 = _angle(act['to'] as String);
      if (a1 <= a0) a1 += 2 * math.pi;
      canvas.drawArc(rect.deflate(2), a0, a1 - a0, true, Paint()..style = PaintingStyle.stroke..color = EecoColors.blue..strokeWidth = 4);
    }
    if (time != null && RegExp(r'^\d{1,2}:\d{2}$').hasMatch(time!)) {
      final a = _angle(time!);
      canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r, Paint()..color = EecoColors.blueDeep..strokeWidth = 3);
    }
    canvas.drawCircle(c, 5, Paint()..color = EecoColors.blueDeep);
  }

  @override
  bool shouldRepaint(covariant DialPainter old) => old.activeFrom != activeFrom || old.time != time || old.rows != rows;
}
