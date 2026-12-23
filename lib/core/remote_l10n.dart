import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../l10n/remote_localizations.dart';
import 'texts.dart';

/// Рядки застосунку з урахуванням сервера: правки з «Текстів і перекладів» і мови, додані без випуску застосунку.
/// Для доданої мови основою є англійська: чого не перекладено, видно англійською.
class RemoteL10nDelegate extends LocalizationsDelegate<AppLocalizations> {
  const RemoteL10nDelegate(this.overrides);
  final TextOverrides overrides;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) {
    final code = locale.languageCode;
    final builtIn = AppLocalizations.supportedLocales.any((l) => l.languageCode == code);
    final base = lookupAppLocalizations(Locale(builtIn ? code : 'en'));
    // Під час зміни мови ще можуть бути рядки попередньої: вони не підходять.
    final strings = overrides.lang == null || overrides.lang == code ? overrides.strings : const <String, String>{};
    return SynchronousFuture(strings.isEmpty && builtIn ? base : RemoteLocalizations(code, base, strings));
  }

  @override
  bool shouldReload(RemoteL10nDelegate old) => old.overrides.lang != overrides.lang || !mapEquals(old.overrides.strings, overrides.strings);
}
