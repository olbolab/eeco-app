import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Усі мови мають той самий набір ключів, що й англійський шаблон,
/// і однакові {плейсхолдери}.
void main() {
  Map<String, dynamic> load(String l) =>
      jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync())
          as Map<String, dynamic>;

  final en = load('en');
  final keys = en.keys.where((k) => !k.startsWith('@')).toList();
  final ph = RegExp(r'\{(\w+)\}');

  for (final l in ['uk', 'ru', 'bg', 'cs', 'pl']) {
    test('app_$l.arb має всі ключі та плейсхолдери', () {
      final m = load(l);
      expect(keys.where((k) => !m.containsKey(k)), isEmpty);
      for (final k in keys) {
        final a = ph.allMatches(en[k] as String).map((x) => x[1]!).toList()
          ..sort();
        final b = ph.allMatches(m[k] as String).map((x) => x[1]!).toList()
          ..sort();
        expect(b, a, reason: '$l:$k');
      }
    });
  }
}
