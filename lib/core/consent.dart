import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session.dart';

/// Чи дав користувач згоду на актуальні умови й політику (ТЗ 09 §2). null — ще не знаємо.
/// false показує екран згод при першому вході й після зміни версії текстів. Помилка мережі згоду не вимагає:
/// людину не блокуємо, екран з'явиться при наступній перевірці.
class ConsentNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    final id = ref.watch(sessionProvider.select((s) => s.user?['id']));
    if (id == null) return null;
    Future.microtask(_load);
    return null;
  }

  Future<void> _load() async {
    try {
      final c = await ref.read(apiProvider).getMapFresh('/me/consents');
      final terms = c['terms'];
      state = !(terms is Map && terms['accepted'] == false);
    } catch (_) {
      state = true;
    }
  }

  /// Зберігає вибір користувача; умови й політика обов'язкові, аналітика й маркетинг окремо й типово вимкнені.
  Future<void> accept({required bool analytics, required bool marketing}) async {
    await ref.read(apiProvider).putMap('/me/consents', {'terms': true, 'analytics': analytics, 'marketing': marketing});
    state = true;
  }
}

final consentProvider = NotifierProvider<ConsentNotifier, bool?>(ConsentNotifier.new);
