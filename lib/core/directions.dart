import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bootstrap.dart';
import 'session.dart';

/// Напрям навчання: власний логотип і набір розділів. Один користувач і один кабінет, напрямів може бути більше.
class Direction {
  const Direction(this.code, this.logo, this.features);
  final String code;
  final String logo;

  /// Розділи головної (калькулятори в остеопатії сховані з 30.12.2026 за словом коледжу; код лишається): schedule, library, study, atlas, calculators, five_elements (лише акупунктура; власний прапорець модуля в адмінці).
  final Set<String> features;
}

const kDirections = [
  Direction('osteopathy', 'assets/brand/logo_osteopathy.png', {'schedule', 'library', 'study', 'atlas'}),
  Direction('acupuncture', 'assets/brand/logo_acupuncture.png', {'schedule', 'library', 'study', 'atlas', 'calculators', 'five_elements'}),
];

/// Напрями, сховані з вибору. З 25.12.2026 (рішення Олега) показуються обидва; щоб знову сховати акупунктуру, додати 'acupuncture'.
Set<String> hiddenDirections = {};

Direction? directionByCode(String? code) => kDirections.where((d) => d.code == code).firstOrNull;

/// Обраний напрям (зберігається на пристрої). null — ще не обирали: тоді показуються всі розділи.
class DirectionNotifier extends Notifier<String?> {
  @override
  String? build() {
    Future.microtask(() async {
      final c = (await SharedPreferences.getInstance()).getString('direction');
      if (c != null && directionByCode(c) != null) state = c;
    });
    return null;
  }

  Future<void> choose(String code) async {
    state = code;
    await (await SharedPreferences.getInstance()).setString('direction', code);
  }
}

final directionProvider = NotifierProvider<DirectionNotifier, String?>(DirectionNotifier.new);

/// Напрями, до яких у користувача є доступ (їх визначає сервер, `GET /me` → `directions`).
/// Поки розмежування вимкнене або відповідь старого формату — доступні всі напрями.
final allowedDirectionsProvider = Provider<List<String>>((ref) {
  final all = [for (final d in kDirections) if (!hiddenDirections.contains(d.code)) d.code];
  if (!(ref.watch(bootstrapProvider).asData?.value.directionsEnabled ?? false)) return all;
  final raw = ref.watch(sessionProvider).user?['directions'];
  return raw is List ? [for (final c in raw) if (all.contains(c)) '$c'] : all;
});
