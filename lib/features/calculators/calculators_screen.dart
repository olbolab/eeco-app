import 'dart:async';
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
import '../../core/disclaimer.dart';
import '../../core/skeleton.dart';
import 'qi_day_card.dart';
import 'qi_four_pillars_card.dart';
import 'qi_map_view.dart';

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
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(calculatorsProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.calcEmpty, key: const Key('calc-empty'), textAlign: TextAlign.center)))
                : ListView(children: [
                    for (final c in items)
                      ListTile(
                        key: Key('calc:${c['code']}'),
                        leading: const Icon(Icons.calculate),
                        title: Text((c['title'] as String?) ?? c['code'] as String),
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

/// Назва вибраного місця за id із таблиці входу `place`.
String? _placeLabel(Map def, Map input, String? id, String lang) {
  if (id == null) return null;
  for (final r in (((def['tables'] as Map?)?[input['table']] as Map?)?['rows'] as List? ?? [])) {
    if ((r as Map)['id'] == id) return locText(r['label'], lang);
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

/// Початок двогодинного проміжку, що містить зараз: серед значень [options] (початки «HH:MM») бере найбільший, що не пізніше за [now].
String nowSlot(List options, [String? now]) {
  final starts = [for (final o in options) if (o is Map && o['value'] is String) o['value'] as String]..sort();
  if (starts.isEmpty) return '';
  final n = now ?? _nowHm();
  return starts.lastWhere((v) => v.compareTo(n) <= 0, orElse: () => starts.last);
}

String _todayIso() {
  final n = DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key, required this.code});
  final String code;
  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final Map<String, dynamic> _input = {};

  /// Поки час не вибрано вручну, поле «зараз» тікає само (раз на 20 с), і активний меридіан змінюється разом із часом.
  final Set<String> _manual = {};
  final Set<String> _nowInputs = {};
  /// Дата зі значенням за замовчуванням «сьогодні»: теж переходить опівночі, поки її не вибрано вручну.
  final Set<String> _todayInputs = {};
  /// Вибір проміжку зі значенням за замовчуванням `now_slot`: id → варіанти; теж іде за часом, поки його не вибрано вручну.
  final Map<String, List> _slotInputs = {};
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? disclaimerOnce(context) : null);
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      final now = _nowHm();
      var changed = false;
      for (final id in _nowInputs) {
        if (!_manual.contains(id) && _input[id] != now) {
          _input[id] = now;
          changed = true;
        }
      }
      for (final e in _slotInputs.entries) {
        final cur = nowSlot(e.value);
        if (!_manual.contains(e.key) && _input[e.key] != cur) {
          _input[e.key] = cur;
          changed = true;
        }
      }
      final today = _todayIso();
      for (final id in _todayInputs) {
        if (!_manual.contains(id) && _input[id] != today) {
          _input[id] = today;
          changed = true;
        }
      }
      if (changed) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(calculatorProvider(widget.code));
    return Scaffold(
      appBar: AppBar(title: Text(async.asData?.value['title'] as String? ?? l.calcTitle)),
      body: async.when(
        loading: () => const SkeletonList(),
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
      _input.putIfAbsent(i['id'] as String, () => i['default'] == 'now_slot' ? nowSlot(i['options'] as List? ?? const []) : i['default'] == 'now' ? _nowHm() : i['default'] == 'today' ? _todayIso() : (i['type'] == 'enum' || (i['type'] == 'date' && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch('${i['default']}')) ? i['default'] : null));
      if (i['default'] == 'now') _nowInputs.add(i['id'] as String);
      if (i['default'] == 'today') _todayInputs.add(i['id'] as String);
      if (i['default'] == 'now_slot') _slotInputs[i['id'] as String] = i['options'] as List? ?? const [];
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
    // Який час стоїть угорі циферблата: за замовчуванням 00:00; у «Біогодиннику» 12:00, як на плакаті А3.
    final dialTop = _hmToMinutes(clock?['dial_top'] as String?);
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
                    onSelected: (_) => setState(() {
                      _manual.add(i['id'] as String);
                      _input[i['id'] as String] = o['value'];
                    }),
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
              if (d != null) _manual.add(i['id'] as String);
              if (d != null) setState(() => _input[i['id'] as String] = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
            },
          )
        else if (i['type'] == 'place')
          ListTile(
            key: Key('input:${i['id']}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place),
            title: Text(locText(i['label'], lang) ?? ''),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_placeLabel(def, i, _input[i['id']] as String?, lang) ?? l.calcNotChosen, style: Theme.of(context).textTheme.titleMedium),
              if (_input[i['id']] != null) IconButton(key: Key('clear:${i['id']}'), tooltip: l.calcClear, icon: const Icon(Icons.clear), onPressed: () => setState(() => _input[i['id'] as String] = null)),
            ]),
            onTap: () async {
              final rows = (((def['tables'] as Map?)?[i['table']] as Map?)?['rows'] as List? ?? []).cast<Map>();
              final id = await pickPlace(context, rows, lang, current: _input[i['id']] as String?);
              if (id != null) setState(() => _input[i['id'] as String] = id);
            },
          )
        else if (i['type'] == 'time')
          ListTile(
            key: Key('input:${i['id']}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(locText(i['label'], lang) ?? l.calcTime),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_input[i['id']] as String? ?? '--:--', style: Theme.of(context).textTheme.titleLarge),
              if (i['optional'] == true && _input[i['id']] != null) IconButton(key: Key('clear:${i['id']}'), tooltip: l.calcClear, icon: const Icon(Icons.clear), onPressed: () => setState(() => _input[i['id'] as String] = null)),
            ]),
            onTap: () async {
              final cur = (_input[i['id']] as String? ?? _nowHm()).split(':');
              final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: int.parse(cur[0]), minute: int.parse(cur[1])));
              if (t != null) {
                _manual.add(i['id'] as String);
                setState(() => _input[i['id'] as String] = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
              }
            },
          ),
      if (unsupported) Padding(padding: const EdgeInsets.all(12), child: Text(l.calcUpdateApp, key: const Key('calc-update'))),
      if (run != null) ...[
        for (final o in outputs.where((o) => o['display'] == 'qi_day_card')) QiDayCard(run: run, output: o),
        if (clock != null && slotTable != null)
          Center(
            child: SizedBox(
              width: _dialSize,
              height: _dialSize,
              child: GestureDetector(
                key: const Key('dial-tap'),
                // Дотик до циферблата вибирає час (з кроком 5 хв): так само, як вибір годинником.
                onTapUp: (d) {
                  final timeId = inputs.where((i) => i['type'] == 'time').map((i) => i['id'] as String).firstOrNull;
                  if (timeId == null) return;
                  _manual.add(timeId);
                  setState(() => _input[timeId] = dialTimeAt(d.localPosition, const Size(_dialSize, _dialSize), topMinutes: dialTop));
                },
                child: CustomPaint(
                key: const Key('dial'),
                painter: DialPainter(topMinutes: dialTop, rows: ((slotTable as Map)['rows'] as List).cast<Map>(), activeFrom: (run.ctx[(clock['id'] as String).split('.').first] as Map?)?['from'] as String?, time: _input.values.whereType<String>().firstOrNull),
              ),
              ),
            ),
          ),
        if (_manual.any((id) => _nowInputs.contains(id) || _todayInputs.contains(id) || _slotInputs.containsKey(id)))
          Center(child: TextButton.icon(key: const Key('time-now'), onPressed: () => setState(() {
                _manual.clear();
                for (final id in _nowInputs) {
                  _input[id] = _nowHm();
                }
                for (final id in _todayInputs) {
                  _input[id] = _todayIso();
                }
                for (final e in _slotInputs.entries) {
                  _input[e.key] = nowSlot(e.value);
                }
              }), icon: const Icon(Icons.my_location, size: 18), label: Text(l.calcNow))),
        const SizedBox(height: 12),
        for (final o in outputs.where((o) => o['display'] == 'four_pillars')) FourPillarsCard(run: run, output: o, def: def, lang: lang),
        for (final o in outputs.where((o) => o['display'] == 'qi_map')) QiMapOutput(output: o, run: run, def: def, lang: lang),
        for (final o in outputs.where((o) => o['display'] != 'clock_highlight' && o['display'] != 'qi_map' && o['display'] != 'qi_day_card' && o['display'] != 'four_pillars' && !qiOutputHidden(o, run!) && (o['only_if_empty'] == null || run.at(o['only_if_empty'] as String) == null))) _OutputTile(output: o, run: run, lang: lang, elementLabels: _elementLabels(inputs, lang)),
        if (clock != null)
          Builder(builder: (_) {
            final v = run!.at(clock['id'] as String);
            return Text(v is Map ? '${l.calcActive}: ${v['label'] ?? v['meridian'] ?? '—'}' : l.calcNoSlot, key: const Key('calc-active'), style: Theme.of(context).textTheme.titleMedium);
          }),
        if (clock != null) ..._meridianInfo(context, def, run.at(clock['id'] as String), lang),
        for (final e in run.explain)
          if (say(e.key, e.args) != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(say(e.key, e.args)!)),
      ],
    ]);
  }
}

/// Опис активного меридіана й протилежного. Тексти надає коледж у визначенні калькулятора (`meridians`: код → {description, opposite});
/// поки їх немає, нічого не показується.
List<Widget> _meridianInfo(BuildContext context, Map<String, dynamic> def, dynamic active, String lang) {
  final all = def['meridians'];
  if (all is! Map || active is! Map) return const [];
  final code = active['meridian'];
  final info = code is String ? all[code] : null;
  if (info is! Map) return const [];
  final t = Theme.of(context).textTheme;
  final desc = locText(info['description'], lang);
  final oppCode = info['opposite'] is String ? info['opposite'] as String : null;
  final opp = oppCode == null ? null : all[oppCode];
  final oppDesc = opp is Map ? locText(opp['description'], lang) : null;
  final l = AppLocalizations.of(context);
  return [
    if (desc != null) Padding(key: const Key('meridian-desc'), padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$code', style: t.titleSmall), Text(desc)])),
    if (oppCode != null) Padding(key: const Key('meridian-opposite'), padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${l.calcOpposite}: $oppCode', style: t.titleSmall), if (oppDesc != null) Text(oppDesc)])),
  ];
}

/// Час (з кроком 5 хв) за точкою дотику на циферблаті 24 години: [topMinutes] (за замовчуванням 00:00) угорі, за годинниковою стрілкою.
String dialTimeAt(Offset p, Size size, {int topMinutes = 0}) {
  final c = size.center(Offset.zero);
  final a = (math.atan2(p.dy - c.dy, p.dx - c.dx) + math.pi / 2) % (2 * math.pi);
  var m = (a / (2 * math.pi) * 1440 / 5).round() * 5 + topMinutes;
  m %= 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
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
    // tone: plus/minus — зелена/червона картка (Ян-техніка/Інь-техніка); знак ± дублює колір.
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

int _hmToMinutes(String? hm) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hm ?? '');
  return m == null ? 0 : (int.parse(m[1]!) * 60 + int.parse(m[2]!)) % 1440;
}

/// Розмір циферблата: коло меридіанів із зовнішнім кільцем годин, як на плакаті А3.
const double _dialSize = 300;

/// Палітра плаката А3 (стор. 9): сектори за первоелементом гілки насичені однаково, активний відрізняється рамкою й жирним підписом.
const Map<String, Color> _posterColors = {
  'fire': Color(0xFFC96264),
  'earth': Color(0xFFF4E076),
  'metal': Color(0xFFFEFEFE),
  'wood': Color(0xFF67AD75),
  'water': Color(0xFF549FCA),
};
const Color _posterInk = Color(0xFF3F0C18); // темно-червоний колір підписів і ліній плаката
const Color _posterRing = Color(0xFFF6E7B8); // пергаментне кільце з годинами

/// Колір сектора: якщо рядок таблиці має елемент (dial_element / element) — колір плаката А3;
/// без елемента — нейтральні фірмові поверхні.
Color dialSectorColor(Map row, bool active) {
  // dial_element — колір сектора на плакаті (за земною гілкою); він окремий від елемента меридіана в результаті.
  final e = row['dial_element'] ?? row['element'];
  if (e is String && _posterColors.containsKey(e)) return _posterColors[e]!;
  final server = parseHexColor(row['element_color']);
  if (e is String || server != null) return server ?? ElementColors.standard.byCode(e as String?);
  return active ? EecoColors.blue : EecoColors.sageSoft;
}

/// Циферблат 24 часа: сектора из таблицы определения, активный подсвечен, стрелка — выбранное время.
class DialPainter extends CustomPainter {
  DialPainter({required this.rows, this.activeFrom, this.time, this.topMinutes = 0});
  final int topMinutes;
  final List<Map> rows;
  final String? activeFrom;
  final String? time;

  double _angle(String hm) {
    final p = hm.split(':');
    final m = int.parse(p[0]) * 60 + int.parse(p[1]);
    return -math.pi / 2 + (m - topMinutes) / 1440 * 2 * math.pi; // [topMinutes] сверху (за замовчуванням 00:00), по часовой
  }

  static String _hh(String hm) => hm.split(':').first.padLeft(2, '0');

  void _text(Canvas canvas, String t, Offset at, double angle, TextStyle st) {
    final tp = TextPainter(text: TextSpan(text: t, style: st), textDirection: TextDirection.ltr)..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  /// Кут підпису: вздовж радіуса ([tangent] false) або вздовж кільця (true); текст ніколи не стоїть догори дриґом.
  static double _along(double mid, {bool tangent = false}) {
    var a = tangent ? mid + math.pi / 2 : mid;
    final deg = (a * 180 / math.pi) % 360;
    if (deg > 90 && deg < 270) a += math.pi;
    return a;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2 - 3;
    final ringW = 24.0;
    final r = outer - ringW; // зовнішній радіус кольорових секторів
    final rect = Rect.fromCircle(center: c, radius: r);
    final line = Paint()..style = PaintingStyle.stroke..color = _posterInk..strokeWidth = 1.4;
    // Пергаментне кільце з годинами
    canvas.drawCircle(c, outer, Paint()..color = _posterRing);
    canvas.drawCircle(c, outer, line);
    for (final row in rows) {
      final a0 = _angle(row['from'] as String);
      var a1 = _angle(row['to'] as String);
      if (a1 <= a0) a1 += 2 * math.pi;
      final active = row['from'] == activeFrom;
      canvas.drawArc(rect, a0, a1 - a0, true, Paint()..color = dialSectorColor(row, active));
      canvas.drawArc(rect, a0, a1 - a0, true, line);
      canvas.drawLine(c + Offset(math.cos(a0), math.sin(a0)) * r, c + Offset(math.cos(a0), math.sin(a0)) * outer, line);
      final mid = (a0 + a1) / 2;
      _text(canvas, '${_hh(row['from'] as String)}–${_hh(row['to'] as String)}', c + Offset(math.cos(mid), math.sin(mid)) * (r + ringW / 2), _along(mid, tangent: true),
          TextStyle(color: _posterInk, fontSize: 9.5, fontWeight: FontWeight.w600));
      _text(canvas, '${row['label'] ?? row['meridian'] ?? ''}', c + Offset(math.cos(mid), math.sin(mid)) * r * 0.66, _along(mid),
          TextStyle(color: _posterInk, fontSize: active ? 17 : 15, fontWeight: FontWeight.w800, letterSpacing: 0.5));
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
      final dir = Offset(math.cos(a), math.sin(a));
      final needle = Paint()..color = _posterInk..strokeWidth = 3..strokeCap = StrokeCap.round;
      // Стрілка не заходить на підпис меридіана: коротка від центру й мітка біля краю сектора.
      canvas.drawLine(c, c + dir * r * 0.42, needle);
      canvas.drawLine(c + dir * r * 0.85, c + dir * r, needle);
    }
    canvas.drawCircle(c, 5, Paint()..color = _posterInk);
  }

  @override
  bool shouldRepaint(covariant DialPainter old) => old.activeFrom != activeFrom || old.time != time || old.rows != rows || old.topMinutes != topMinutes;
}
