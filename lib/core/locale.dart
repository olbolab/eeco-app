import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'config.dart';

const _key = 'locale';

/// Мова за налаштуваннями телефона: перша з бажаних, яку підтримує застосунок, інакше типова збірки.
Locale deviceLocale(List<Locale> preferred) {
  final supported = {for (final l in AppLocalizations.supportedLocales) l.languageCode}.difference(AppConfig.hiddenLocales);
  for (final p in preferred) {
    if (supported.contains(p.languageCode)) return Locale(p.languageCode);
  }
  return const Locale(AppConfig.defaultLocale);
}

/// Код мови для сервера (заголовок `X-App-Locale`): вибрана в застосунку, інакше мова телефона.
Future<String> currentLocaleCode() async {
  String? chosen;
  try {
    chosen = (await SharedPreferences.getInstance()).getString(_key);
  } catch (_) {
    // сховище недоступне — лишається мова телефона
  }
  return chosen ?? deviceLocale(WidgetsFlutterBinding.ensureInitialized().platformDispatcher.locales).languageCode;
}

class LocaleNotifier extends Notifier<Locale> with WidgetsBindingObserver {
  bool _chosen = false;

  @override
  Locale build() {
    final binding = WidgetsFlutterBinding.ensureInitialized()..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    Future.microtask(() async {
      final c = (await SharedPreferences.getInstance()).getString(_key);
      if (c != null) {
        _chosen = true;
        state = Locale(c);
      }
    });
    return deviceLocale(binding.platformDispatcher.locales);
  }

  /// Мову телефона змінили, поки застосунок відкритий, а в профілі свою не вибирали.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (!_chosen) state = deviceLocale(locales ?? const []);
  }

  Future<void> set(String code) async {
    _chosen = true;
    state = Locale(code);
    await (await SharedPreferences.getInstance()).setString(_key, code);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
