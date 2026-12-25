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

  static const qiElements = ['wood', 'fire', 'earth', 'metal', 'water'];

  /// «Карта Qi»: дзеркало серверного CalcEngine::qiMap (чотири органи по колу У-Сін, точки, ZFX, SKQ).
  static Map<String, dynamic>? _qiMap(Map<String, dynamic> s, Map<String, dynamic> tables, Map<String, dynamic> ctx) {
    final stem = resolve(s['stem'], ctx), stemEl = resolve(s['stem_element'], ctx), stemPartner = resolve(s['stem_partner'], ctx);
    final branch = resolve(s['branch'], ctx), opposite = resolve(s['branch_opposite'], ctx);
    final layer = (s['layer'] as List? ?? []).map((v) => resolve(v, ctx)).toList();
    final organs = <String, Map>{
      for (final r in ((tables[s['table']] as Map?)?['rows'] as List? ?? [])) (r as Map)['code'] as String: r,
    };
    final four = [stem, branch, ...layer];
    if (layer.length != 2 || four.any((o) => o is! String || !organs.containsKey(o)) || stemEl is! String || stemPartner is! String || opposite is! String) return null;
    String side(String o) => organs[o]!['polarity'] == 'yin' ? 'inner' : 'outer';
    final items = <Map<String, dynamic>>[
      {'organ': stem, 'role': 'stem', 'element': stemEl, 'side': 'in', 'bold': true},
      // Пунктирний Стовбур у рідній стихії (organs.stem_native); якщо стихія збіглася з кругом (SP, CO), пунктиру немає
      if ((organs[stem]!['stem_native'] ?? organs[stem]!['native']) != stemEl) {'organ': stem, 'role': 'stem_native', 'element': organs[stem]!['stem_native'] ?? organs[stem]!['native'], 'side': side(stem as String), 'dashed': true},
      {'organ': branch, 'role': 'branch', 'element': organs[branch]!['native'], 'side': side(branch as String), 'underline': 2},
      for (final o in layer) {'organ': o, 'role': 'layer', 'element': organs[o]!['native'], 'side': side(o as String)},
    ];
    final dots = {for (final e in qiElements) e: 0};
    for (final o in four) {
      final e = organs[o]!['dot'] as String;
      dots[e] = dots[e]! + 1;
    }
    final letters = {for (final it in items) it['element'] as String};
    final z = qiElements.where((e) => dots[e] == 0 && !letters.contains(e)).toList();
    // ZFX (правило Олени): об'єднуємо меридіани домів усіх порожніх стихій і групи Гілок цих стихій (точка тієї ж стихії);
    // ZFX це меридіани, що є і в домі, і в групі Гілок. Підтверджено Оленою для всіх чотирьох пар діапазону.
    var meridians = [
      for (final entry in organs.entries)
        if (z.contains(entry.value['native']) && z.contains(entry.value['dot'])) entry.key,
    ];
    // Виняток, названий Оленою прямо (25.12, «только TH»): Вогонь + Вода дають TH без HT
    if (z.length == 2 && z.contains('fire') && z.contains('water')) meridians = ['TH'];
    return {
      'items': items,
      'dots': dots,
      'zfx': {'elements': z, 'meridians': meridians, 'text': z.join(',')},
      'skq': {stemPartner, opposite}.toList(),
      'skq_text': {stemPartner, opposite}.join(','),
      'layer': layer,
    };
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
        case 'date_period':
          // Період за датою: рядок таблиці з найбільшим `from` (ISO) не пізніше дати. Вхід: результат date_parts. Рядок `end: true` закриває таблицю.
          final d = resolve(s['in'], ctx);
          ctx[s['out'] as String] = null;
          if (d is Map) {
            final iso = '${(d['year'] as int).toString().padLeft(4, '0')}-${(d['month'] as int).toString().padLeft(2, '0')}-${(d['day'] as int).toString().padLeft(2, '0')}';
            Map? hit;
            for (final r in ((tables[s['table']] as Map?)?['rows'] as List? ?? [])) {
              if (((r as Map)['from'] as String? ?? '9999').compareTo(iso) > 0) break;
              hit = r;
            }
            if (hit != null && hit['end'] != true) ctx[s['out'] as String] = Map<String, dynamic>.from(hit);
          }
        case 'qi_map':
          ctx[s['out'] as String] = _qiMap(s, tables, ctx);
        default:
          throw UnsupportedCalcOp('${s['op']}');
      }
    }
    return CalcRun(ctx, explain);
  }
}
