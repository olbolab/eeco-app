/// Клиентский интерпретатор определения калькулятора (зеркало серверного CalcEngine).
/// Без eval: только декларативные операции. Неизвестная операция — [UnsupportedCalcOp] (нужна новая версия приложения).
class UnsupportedCalcOp implements Exception {
  UnsupportedCalcOp(this.op);
  final String op;
  @override
  String toString() => 'UnsupportedCalcOp($op)';
}

class CalcRun {
  CalcRun(this.ctx, this.explain);
  final Map<String, dynamic> ctx;
  final List<({String key, Map<String, dynamic> args})> explain;

  /// `active.meridian` → значение из контекста.
  dynamic at(String path) => CalcEngine.resolve('\$$path', ctx);
}

class CalcEngine {
  static const maxSteps = 200;

  static dynamic resolve(dynamic v, Map<String, dynamic> ctx) {
    if (v is! String || !v.startsWith('\$')) return v;
    dynamic cur = ctx;
    for (final part in v.substring(1).split('.')) {
      if (cur is! Map || !cur.containsKey(part)) return null;
      cur = cur[part];
    }
    return cur;
  }

  static int _minutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  static CalcRun run(Map<String, dynamic> def, Map<String, dynamic> input) {
    final ctx = <String, dynamic>{};
    for (final i in (def['inputs'] as List? ?? [])) {
      ctx[(i as Map)['id'] as String] = input[i['id']];
    }
    final steps = def['steps'] as List? ?? [];
    if (steps.length > maxSteps) throw StateError('too many steps');
    final tables = (def['tables'] as Map?)?.cast<String, dynamic>() ?? {};
    final explain = <({String key, Map<String, dynamic> args})>[];

    for (final raw in steps) {
      final s = (raw as Map).cast<String, dynamic>();
      switch (s['op']) {
        case 'time_to_slot':
          final t = resolve(s['in'], ctx);
          ctx[s['out'] as String] = null;
          if (t is String && RegExp(r'^\d{1,2}:\d{2}$').hasMatch(t)) {
            final x = _minutes(t);
            for (final r in ((tables[s['table']] as Map?)?['rows'] as List? ?? [])) {
              final from = _minutes(r['from'] as String), to = _minutes(r['to'] as String);
              final hit = from < to ? (x >= from && x < to) : (x >= from || x < to); // интервал через полночь
              if (hit) {
                ctx[s['out'] as String] = Map<String, dynamic>.from(r as Map);
                break;
              }
            }
          }
        case 'lookup':
          final key = ((s['key'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, resolve(v, ctx)));
          ctx[s['out'] as String] = null;
          for (final r in ((tables[s['table']] as Map?)?['rows'] as List? ?? [])) {
            if (key.entries.every((e) => (r as Map)[e.key] == e.value)) {
              ctx[s['out'] as String] = Map<String, dynamic>.from(r as Map);
              break;
            }
          }
        case 'collect':
          ctx[s['out'] as String] = ((s['fields'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, resolve(v, ctx)));
        case 'explain':
          explain.add((key: s['key'] as String, args: ((s['args'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, resolve(v, ctx)))));
        default:
          throw UnsupportedCalcOp('${s['op']}');
      }
    }
    return CalcRun(ctx, explain);
  }
}
