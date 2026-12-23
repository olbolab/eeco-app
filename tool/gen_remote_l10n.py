#!/usr/bin/env python3
"""Після зміни .arb: `flutter gen-l10n && python3 tool/gen_remote_l10n.py [шлях до бекенда]`.

Пише lib/l10n/remote_localizations.dart (кожен рядок можна перекрити текстом із сервера: правки та нові мови)
і, якщо вказано бекенд, resources/content/app_strings.json (таблиця рядків для перекладача в адмінці).
Забутий запуск помітить компілятор: у RemoteLocalizations бракуватиме нового рядка.
"""
import json, re, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
src = (root / 'lib/l10n/app_localizations.dart').read_text()
body = src[src.index('abstract class AppLocalizations'):]

out = ["""// Згенеровано tool/gen_remote_l10n.py — не редагувати вручну.
import 'app_localizations.dart';

/// Вбудований переклад [base], поверх якого діють рядки з сервера [strings] (ключ — назва рядка в .arb).
class RemoteLocalizations extends AppLocalizations {
  RemoteLocalizations(super.locale, this.base, this.strings);
  final AppLocalizations base;
  final Map<String, String> strings;

  String _fill(String text, Map<String, Object> args) =>
      text.replaceAllMapped(RegExp(r'\\{(\\w+)\\}'), (m) => '${args[m[1]] ?? m[0]}');
"""]
for name in re.findall(r'^  String get (\w+);', body, re.M):
    out.append(f"\n  @override\n  String get {name} => strings['{name}'] ?? base.{name};\n")
for name, params in re.findall(r'^  String (\w+)\(([^)]*)\);', body, re.M):
    pairs = [p.split() for p in params.split(',') if p.strip()]
    sig = ', '.join(f'{t} {n}' for t, n in pairs)
    names = ', '.join(n for _, n in pairs)
    args = ', '.join(f"'{n}': {n}" for _, n in pairs)
    out.append(f"""
  @override
  String {name}({sig}) {{
    final fromServer = strings['{name}'];
    return fromServer == null ? base.{name}({names}) : _fill(fromServer, {{{args}}});
  }}
""")
out.append('}\n')
(root / 'lib/l10n/remote_localizations.dart').write_text(''.join(out))

if len(sys.argv) > 1:
    arb = {l: json.loads((root / f'lib/l10n/app_{l}.arb').read_text()) for l in ('en', 'uk')}
    strings = {k: {'en': v, 'uk': arb['uk'].get(k, v)} for k, v in arb['en'].items() if not k.startswith('@')}
    (Path(sys.argv[1]) / 'resources/content/app_strings.json').write_text(json.dumps(strings, ensure_ascii=False, indent=1) + '\n')
