import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale.dart';
import 'session.dart';

/// Правки рядків з адмінки («Тексти й переклади», група `ui.*`): `GET /texts?lang=xx` → {ключ: текст}.
/// Ключ — назва рядка в .arb (наприклад `appTitle`). Немає правки або сервер недоступний — діє вбудований переклад.
class TextOverrides {
  const TextOverrides(this.strings, {this.lang});
  final Map<String, String> strings;

  /// Мова, для якої сервер дав ці рядки.
  final String? lang;
  static const empty = TextOverrides({});

  factory TextOverrides.fromJson(Map<String, dynamic> j) => TextOverrides(lang: j['lang'] as String?, {
        for (final e in ((j['strings'] as Map?) ?? const {}).entries)
          if (e.value is String && (e.value as String).trim().isNotEmpty) '${e.key}': e.value as String,
      });

  String of(String key, String builtIn) => strings[key] ?? builtIn;
}

final textOverridesProvider = FutureProvider<TextOverrides>((ref) async {
  final lang = ref.watch(localeProvider).languageCode;
  try {
    return TextOverrides.fromJson(await ref.watch(apiProvider).getMap('/texts?lang=$lang'));
  } catch (_) {
    return TextOverrides.empty;
  }
});

extension TextOverridesRef on WidgetRef {
  /// Рядок з правкою адмінки або вбудований [builtIn]. Використовувати як `ref.tr('appTitle', l.appTitle)`.
  String tr(String key, String builtIn) => watch(textOverridesProvider).asData?.value.of(key, builtIn) ?? builtIn;
}
