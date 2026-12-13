import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Напрям навчання: власний логотип і набір розділів. Один користувач і один кабінет, напрямів може бути більше.
class Direction {
  const Direction(this.code, this.logo, this.features);
  final String code;
  final String logo;

  /// Розділи головної: schedule, library, study, atlas, calculators.
  final Set<String> features;
}

const kDirections = [
  Direction('osteopathy', 'assets/brand/logo_osteopathy.png', {'schedule', 'library', 'study', 'atlas', 'calculators'}),
  Direction('acupuncture', 'assets/brand/logo_acupuncture.png', {'schedule', 'library', 'study', 'atlas', 'calculators'}),
];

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
