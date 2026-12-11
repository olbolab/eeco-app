import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    Future.microtask(() async {
      final c = (await SharedPreferences.getInstance()).getString('locale');
      if (c != null) state = Locale(c);
    });
    return const Locale(AppConfig.defaultLocale);
  }

  Future<void> set(String code) async {
    state = Locale(code);
    await (await SharedPreferences.getInstance()).setString('locale', code);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
