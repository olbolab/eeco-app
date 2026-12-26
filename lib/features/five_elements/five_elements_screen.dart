import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart' show ApiException;
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import '../../core/skeleton.dart';

/// «П'ять елементів» (напрям «акупунктура», модуль `five_elements`, за замовчуванням вимкнено).
/// Довідка, інтерактивна схема й оболонка розрахунку. Медичних правил розрахунку тут немає: їх завантажує сервер, коли коледж їх надасть.

bool fiveElementsEnabled(String state) => state != 'off';

final fiveElementsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).getMap('/five-elements?lang=$lang');
});

/// Порядок вузлів на схемі за годинниковою стрілкою від верхівки: так надруковано на плакаті А3 (стор. 5), він збігається з циклом породження.
const kDiagramOrder = ['fire', 'earth', 'metal', 'water', 'wood'];

/// Роль [other] відносно вибраного [sel]: generates | generatedBy | controls | controlledBy | null.
String? relationOf(Map<String, dynamic> sel, String other) {
  if (sel['generates'] == other) return 'generates';
  if (sel['generated_by'] == other) return 'generatedBy';
  if (sel['controls'] == other) return 'controls';
  if (sel['controlled_by'] == other) return 'controlledBy';
  return null;
}

String _relLabel(AppLocalizations l, String r) => switch (r) {
      'generates' => l.fiveGenerates,
      'generatedBy' => l.fiveGeneratedBy,
      'controls' => l.fiveControls,
      _ => l.fiveControlledBy,
    };

/// Відкриває профіль точки в атласі; якщо точки там ще немає — повідомлення замість порожнього екрана.
void openShuPoint(BuildContext context, Map shu) {
  if (shu['in_atlas'] == true) {
    context.push('/atlas/point/${shu['point']}');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).fiveNotInAtlas)));
  }
}

class FiveElementsScreen extends ConsumerWidget {
  const FiveElementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.fiveTitle),
          bottom: TabBar(tabs: [Tab(key: const Key('five-tab:scheme'), text: l.fiveTabScheme), Tab(key: const Key('five-tab:info'), text: l.fiveTabInfo), Tab(key: const Key('five-tab:calc'), text: l.fiveTabCalc)]),
        ),
        body: ref.watch(fiveElementsProvider).when(
              loading: () => const SkeletonList(),
              error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(fiveElementsProvider)),
              data: (d) => TabBarView(children: [_SchemeTab(data: d), _InfoTab(data: d), _CalcTab(data: d)]),
            ),
      ),
    );
  }
}

List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v as List? ?? const [])) Map<String, dynamic>.from(e as Map)];

Map<String, dynamic>? _byCode(List<Map<String, dynamic>> xs, String? c) => xs.where((e) => e['code'] == c).firstOrNull;

// ---------------------------------------------------------------- схема

class _SchemeTab extends StatefulWidget {
  const _SchemeTab({required this.data});
  final Map<String, dynamic> data;
  @override
  State<_SchemeTab> createState() => _SchemeTabState();
}

class _SchemeTabState extends State<_SchemeTab> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final elements = _list(widget.data['elements']);
    final merid = _list(widget.data['meridians']);
    final sel = _byCode(elements, selected);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ElementDiagram(elements: elements, selected: selected, onSelect: (c) => setState(() => selected = selected == c ? null : c)),
        ),
      ),
      const SizedBox(height: 8),
      if (sel == null)
        Text(l.fiveTapHint, key: const Key('five-hint'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium)
      else
        ElementDetails(key: const Key('five-details'), element: sel, elements: elements, meridians: merid, shuKinds: _list(widget.data['shu_kinds'])),
    ]);
  }
}

/// П'ятикутна схема: зовнішнє коло — цикл породження (суцільні стрілки), зірка всередині — цикл контролю (пунктир).
/// Вибраний елемент виділяє свої зв'язки, решта ліній стає блідою.
class ElementDiagram extends StatelessWidget {
  const ElementDiagram({super.key, required this.elements, required this.selected, required this.onSelect});
  final List<Map<String, dynamic>> elements;
  final String? selected;
  final ValueChanged<String> onSelect;

  static Offset position(String code, Size size) {
    final i = kDiagramOrder.indexOf(code);
    final r = math.min(size.width, size.height) / 2 - 38;
    final a = -math.pi / 2 + 2 * math.pi * i / 5;
    return Offset(size.width / 2 + r * math.cos(a), size.height / 2 + r * math.sin(a));
  }

  @override
  Widget build(BuildContext context) {
    final ec = ElementColors.of(context);
    final brightness = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final sel = _byCode(elements, selected);
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        return Stack(children: [
          Positioned.fill(
            child: CustomPaint(painter: _DiagramPainter(selected: selected, lineColor: Theme.of(context).colorScheme.onSurface, shengColor: Theme.of(context).colorScheme.primary, keColor: Theme.of(context).colorScheme.error)),
          ),
          for (final e in elements.where((e) => kDiagramOrder.contains(e['code'])))
            Builder(builder: (context) {
              final code = e['code'] as String;
              final p = position(code, size);
              final col = parseHexColor(e['color']) ?? ec.byCode(code);
              final edge = ElementColors.edgeFor(col, brightness);
              final role = sel == null || code == selected ? null : relationOf(sel, code);
              return Positioned(
                left: p.dx - 36,
                top: p.dy - 36,
                width: 72,
                height: 72,
                child: Semantics(
                  button: true,
                  selected: code == selected,
                  label: '${e['name']}',
                  child: GestureDetector(
                    key: Key('el:$code'),
                    onTap: () => onSelect(code),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: col,
                        border: Border.all(color: code == selected ? Theme.of(context).colorScheme.primary : (edge ?? Colors.transparent), width: code == selected ? 4 : 1.5),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('${e['name']}', textAlign: TextAlign.center, style: TextStyle(color: ElementColors.onColor(col), fontWeight: FontWeight.w700, fontSize: 13)),
                        if (role != null) Text(_relLabel(l, role), key: Key('role:$code'), textAlign: TextAlign.center, style: TextStyle(color: ElementColors.onColor(col), fontSize: 9)),
                      ]),
                    ),
                  ),
                ),
              );
            }),
        ]);
      }),
    );
  }
}

class _DiagramPainter extends CustomPainter {
  _DiagramPainter({required this.selected, required this.lineColor, required this.shengColor, required this.keColor});
  final String? selected;
  final Color lineColor, shengColor, keColor;

  // Цикл породження — порядок плаката; контроль — пентаграма: кожен елемент контролює той, що через один за породженням.
  static const _sheng = ['wood', 'fire', 'earth', 'metal', 'water'];

  @override
  void paint(Canvas canvas, Size size) {
    void edge(String from, String to, {required bool ke}) {
      final a = ElementDiagram.position(from, size), b = ElementDiagram.position(to, size);
      final on = selected == null || selected == from || selected == to;
      final color = (ke ? keColor : shengColor).withValues(alpha: on ? (selected == null ? 0.6 : 1) : 0.12);
      final paint = Paint()
        ..color = color
        ..strokeWidth = on && selected != null ? 3.2 : 1.8
        ..style = PaintingStyle.stroke;
      final d = (b - a), len = d.distance, u = d / len;
      final s = a + u * 38, e = b - u * 38; // від краю кола до краю кола
      if (ke) {
        const dash = 7.0, gap = 5.0;
        var t = 0.0;
        final total = (e - s).distance;
        while (t < total) {
          canvas.drawLine(s + u * t, s + u * math.min(t + dash, total), paint);
          t += dash + gap;
        }
      } else {
        canvas.drawLine(s, e, paint);
      }
      // стрілка на кінці
      final n = Offset(-u.dy, u.dx);
      final head = Path()
        ..moveTo(e.dx, e.dy)
        ..lineTo((e - u * 11 + n * 5).dx, (e - u * 11 + n * 5).dy)
        ..lineTo((e - u * 11 - n * 5).dx, (e - u * 11 - n * 5).dy)
        ..close();
      canvas.drawPath(head, Paint()..color = color);
    }

    for (var i = 0; i < 5; i++) {
      edge(_sheng[i], _sheng[(i + 1) % 5], ke: false);
      edge(_sheng[i], _sheng[(i + 2) % 5], ke: true);
    }
  }

  @override
  bool shouldRepaint(_DiagramPainter o) => o.selected != selected || o.lineColor != lineColor || o.shengColor != shengColor || o.keColor != keColor;
}

/// Зв'язки елемента, його меридіани та п'ять транспортних точок кожного (тап по точці → профіль в атласі).
class ElementDetails extends StatelessWidget {
  const ElementDetails({super.key, required this.element, required this.elements, required this.meridians, required this.shuKinds});
  final Map<String, dynamic> element;
  final List<Map<String, dynamic>> elements, meridians, shuKinds;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String name(Object? c) => '${_byCode(elements, c as String?)?['name'] ?? c}';
    final rels = [
      ('generates', element['generates']),
      ('generatedBy', element['generated_by']),
      ('controls', element['controls']),
      ('controlledBy', element['controlled_by']),
    ];
    final mine = [for (final m in meridians) if (m['element'] == element['code']) m];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${element['name']} · ${element['pinyin']} ${element['hanzi']}', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final r in rels)
        if (r.$2 != null) ListTile(key: Key('rel:${r.$1}'), dense: true, contentPadding: EdgeInsets.zero, title: Text(_relLabel(l, r.$1)), trailing: Text(name(r.$2), style: Theme.of(context).textTheme.titleSmall)),
      const SizedBox(height: 8),
      Text(l.fiveMeridians, style: Theme.of(context).textTheme.titleSmall),
      for (final m in mine) MeridianShu(meridian: m, shuKinds: shuKinds, elements: elements),
    ]);
  }
}

/// Блок меридіана: назва та п'ять транспортних точок (колір точки = її елемент).
class MeridianShu extends StatelessWidget {
  const MeridianShu({super.key, required this.meridian, required this.shuKinds, required this.elements});
  final Map<String, dynamic> meridian;
  final List<Map<String, dynamic>> shuKinds, elements;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ec = ElementColors.of(context);
    final shu = _list(meridian['shu']);
    return Card(
      key: Key('mer:${meridian['code']}'),
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(width: double.infinity, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${meridian['code']} · ${meridian['name']}', style: Theme.of(context).textTheme.titleSmall),
          Text('${meridian['channel']}', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(l.fiveShuPoints, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          if (shu.isEmpty) const Text('—'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in shu)
              Builder(builder: (context) {
                final col = ec.byCode(s['element'] as String?);
                final kind = _byCode(shuKinds, s['kind'] as String?);
                final edge = ElementColors.edgeFor(col, Theme.of(context).brightness);
                return InkWell(
                  key: Key('shu:${s['point']}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => openShuPoint(context, s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(10), border: edge == null ? null : Border.all(color: edge, width: 1.5)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${s['point']}', style: TextStyle(color: ElementColors.onColor(col), fontWeight: FontWeight.w700)),
                      Text('${kind?['name'] ?? s['kind']}', style: TextStyle(color: ElementColors.onColor(col), fontSize: 11)),
                    ]),
                  ),
                );
              }),
          ]),
        ])),
      ),
    );
  }
}

// ---------------------------------------------------------------- довідка

class _InfoTab extends StatefulWidget {
  const _InfoTab({required this.data});
  final Map<String, dynamic> data;
  @override
  State<_InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<_InfoTab> {
  String? element = 'wood';
  String? meridian;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final elements = _list(widget.data['elements']);
    final merid = _list(widget.data['meridians']);
    final kinds = _list(widget.data['shu_kinds']);
    final cycles = Map<String, dynamic>.from(widget.data['cycles'] as Map);
    final m = _byCode(merid, meridian);
    final el = _byCode(elements, m != null ? m['element'] as String? : element);
    String name(Object? c) => '${_byCode(elements, c as String?)?['name'] ?? c}';
    final sheng = [for (final c in (cycles['sheng'] as List)) name(c)];
    final ke = [for (final p in (cycles['ke'] as List)) '${name((p as List)[0])} → ${name(p[1])}'];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.fiveByElement, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final e in elements)
          ChoiceChip(key: Key('pick-el:${e['code']}'), label: Text('${e['name']}'), selected: m == null && element == e['code'], onSelected: (_) => setState(() {
                element = e['code'] as String;
                meridian = null;
              })),
      ]),
      const SizedBox(height: 12),
      Text(l.fiveByMeridian, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final x in merid) ChoiceChip(key: Key('pick-mer:${x['code']}'), label: Text('${x['code']}'), selected: meridian == x['code'], onSelected: (_) => setState(() => meridian = x['code'] as String)),
      ]),
      const Divider(height: 28),
      if (m != null) ...[
        Text('${m['code']} · ${m['name']}', key: const Key('info-title'), style: Theme.of(context).textTheme.titleMedium),
        Text('${m['channel']} · ${m['channel_name']}', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
      ],
      if (el != null) ElementDetails(element: el, elements: elements, meridians: m == null ? merid : [m], shuKinds: kinds),
      const Divider(height: 28),
      Text(l.fiveCycleSheng, style: Theme.of(context).textTheme.titleSmall),
      Text(sheng.join(' → '), key: const Key('cycle-sheng')),
      const SizedBox(height: 8),
      Text(l.fiveCycleKe, style: Theme.of(context).textTheme.titleSmall),
      Text(ke.join('\n'), key: const Key('cycle-ke')),
      const SizedBox(height: 8),
      Text(l.fiveCycleHarmony, style: Theme.of(context).textTheme.titleSmall),
      Text(cycles['harmonizing'] == null ? l.fiveHarmonyPending : '${cycles['harmonizing']}', key: const Key('cycle-harmony')),
    ]);
  }
}

// ---------------------------------------------------------------- розрахунок (оболонка)

class _CalcTab extends ConsumerStatefulWidget {
  const _CalcTab({required this.data});
  final Map<String, dynamic> data;
  @override
  ConsumerState<_CalcTab> createState() => _CalcTabState();
}

class _CalcTabState extends ConsumerState<_CalcTab> {
  String? meridian;
  String state = 'deficiency';
  Map<String, dynamic>? result;
  bool busy = false;
  bool failed = false;

  Future<void> _run() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final r = await ref.read(apiProvider).post('/five-elements/calculate?lang=${ref.read(localeProvider).languageCode}', {'meridian': meridian, 'state': state});
      if (mounted) setState(() => result = r);
    } on ApiException {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final merid = _list(widget.data['meridians']);
    final states = [for (final s in (widget.data['calc']?['states'] as List? ?? const ['deficiency', 'excess', 'stagnation'])) '$s'];
    String stateLabel(String s) => switch (s) { 'deficiency' => l.fiveStateDeficiency, 'excess' => l.fiveStateExcess, _ => l.fiveStateStagnation };
    final r = result;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.fiveByMeridian, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final m in merid) ChoiceChip(key: Key('calc-mer:${m['code']}'), label: Text('${m['code']}'), selected: meridian == m['code'], onSelected: (_) => setState(() {
              meridian = m['code'] as String;
              result = null;
            })),
      ]),
      const SizedBox(height: 16),
      Text(l.fiveState, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 6),
      SegmentedButton<String>(
        key: const Key('calc-state'),
        segments: [for (final s in states) ButtonSegment(value: s, label: Text(stateLabel(s), key: Key('calc-state:$s')))],
        selected: {state},
        onSelectionChanged: (v) => setState(() {
          state = v.first;
          result = null;
        }),
      ),
      const SizedBox(height: 16),
      FilledButton(key: const Key('calc-run'), onPressed: meridian == null || busy ? null : _run, child: Text(l.fiveCalculate)),
      const SizedBox(height: 16),
      if (failed) Text(l.networkError, key: const Key('calc-error')),
      if (r != null && r['available'] != true) Card(key: const Key('calc-pending'), child: Padding(padding: const EdgeInsets.all(14), child: Text(l.fiveRulesPending))),
      if (r != null && r['available'] == true) ...[
        Text(l.fiveResultPoints, style: Theme.of(context).textTheme.titleSmall),
        for (final p in _list(r['points'])) ListTile(key: Key('res:${p['code']}'), dense: true, title: Text('${p['code']}'), subtitle: Text([p['role'], p['quality']].whereType<String>().join(' · ')), onTap: () => context.push('/atlas/point/${p['code']}')),
        Text(l.fiveResultWhy, style: Theme.of(context).textTheme.titleSmall),
        for (final s in _list(r['explanation'])) ListTile(dense: true, title: Text('${s['text']}')),
      ],
    ]);
  }
}
