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
          if (t is String && RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$').hasMatch(t)) {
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
        case 'date_parts':
          // Дата `YYYY-MM-DD` или `DD.MM.YYYY`, 1900–2050 → {day, month, year, leap_shift}; иначе null.
          final v = resolve(s['in'], ctx);
          ctx[s['out'] as String] = null;
          if (v is String) {
            final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(v);
            final dmy = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$').firstMatch(v);
            int? y, mo, d;
            if (iso != null) {
              y = int.parse(iso[1]!);
              mo = int.parse(iso[2]!);
              d = int.parse(iso[3]!);
            } else if (dmy != null) {
              d = int.parse(dmy[1]!);
              mo = int.parse(dmy[2]!);
              y = int.parse(dmy[3]!);
            }
            if (y != null && mo != null && d != null && y >= 1900 && y <= 2050) {
              final dt = DateTime.utc(y, mo, d);
              if (dt.year == y && dt.month == mo && dt.day == d) {
                final leap = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
                ctx[s['out'] as String] = {'day': d, 'month': mo, 'year': y, 'leap_shift': (leap && mo >= 3) ? 1 : 0};
              }
            }
          }
        case 'add_mod':
          // Сумма целых по модулю в диапазоне 1..mod (60 → 60). Любой не-целый член → null.
          final mod = (s['mod'] as num?)?.toInt() ?? 0;
          ctx[s['out'] as String] = null;
          var sum = 0;
          var ok = true;
          for (final t in (s['terms'] as List? ?? [])) {
            final v = resolve(t, ctx);
            if (v is int) {
              sum += v;
            } else {
              ok = false;
              break;
            }
          }
          if (ok && mod > 0) ctx[s['out'] as String] = ((sum - 1) % mod + mod) % mod + 1;
        case 'grid_chain':
          // Точка в сетке столбцы×строки с цепочкой ходов: {col,row} — сдвиг по кругу, {pair:'row'|'col'} — соседний в паре 1-2, 3-4…
          final cols = (s['cols'] as List? ?? []).cast<dynamic>();
          final rowsL = (s['rows'] as List? ?? []).cast<dynamic>();
          final start = (s['start'] as Map?) ?? {};
          final c0 = cols.indexOf(resolve(start['col'], ctx));
          final r0 = rowsL.indexOf(resolve(start['row'], ctx));
          ctx[s['out'] as String] = null;
          if (c0 >= 0 && r0 >= 0) {
            final cells = (tables[s['table']] as Map?)?['rows'] as List? ?? [];
            final moves = (s['moves'] as List? ?? []);
            for (var i = 0; i < moves.length; i++) {
              final mv = moves[i] as Map;
              var c = c0, r = r0;
              if (mv['pair'] == 'row') {
                r = r0 ^ 1;
              } else if (mv['pair'] == 'col') {
                c = c0 ^ 1;
              } else {
                c = (c0 + ((mv['col'] as num?)?.toInt() ?? 0)) % cols.length;
                r = (r0 + ((mv['row'] as num?)?.toInt() ?? 0)) % rowsL.length;
              }
              final hit = cells.cast<Map>().where((x) => x[s['col_key']] == cols[c] && x[s['row_key']] == rowsL[r] && x['point'] is String && (x['point'] as String).isNotEmpty).firstOrNull;
              if (hit != null) {
                ctx[s['out'] as String] = {'point': hit['point'], 'step': i + 1, 'col': cols[c], 'row': rowsL[r]};
                break;
              }
            }
          }
        default:
          throw UnsupportedCalcOp('${s['op']}');
      }
    }
    return CalcRun(ctx, explain);
  }
}
