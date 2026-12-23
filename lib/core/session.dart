import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'device_integrity.dart';
import 'locale.dart';
import 'offline_materials.dart';
import 'secure_cache.dart';

class Session {
  const Session({this.loading = true, this.user});
  final bool loading;
  final Map<String, dynamic>? user;
  bool get signedIn => user != null;
}

final tokenStoreProvider = Provider<TokenStore>((_) => SecureTokenStore());

/// true — последний ответ взят из кеша (нет сети): интерфейс показывает плашку «офлайн».
class OfflineFlag extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) {
    if (state != v) state = v;
  }
}

final offlineFlagProvider = NotifierProvider<OfflineFlag, bool>(OfflineFlag.new);

/// Дата збережених даних, які зараз показано без мережі.
class OfflineDate extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? at) => state = at;
}

final offlineDateProvider = NotifierProvider<OfflineDate, DateTime?>(OfflineDate.new);

/// Черга відкладених дій для інтерфейсу: скільки чекає і підсумок останнього надсилання.
class QueueState extends Notifier<({int pending, int sent, int rejected})> {
  @override
  ({int pending, int sent, int rejected}) build() => (pending: 0, sent: 0, rejected: 0);
  void set(int pending, int sent, int rejected) => state = (pending: pending, sent: sent, rejected: rejected);
}

final queueStateProvider = NotifierProvider<QueueState, ({int pending, int sent, int rejected})>(QueueState.new);

final deviceIntegrityProvider = Provider<DeviceIntegrity>((ref) => const FileDeviceIntegrity());
final offlineMaterialsProvider = Provider<OfflineMaterials>((ref) => OfflineMaterials(ref.watch(cacheStoreProvider)));

final apiProvider = Provider<ApiClient>((ref) => ApiClient(
      tokens: ref.watch(tokenStoreProvider),
      locale: currentLocaleCode,
      cache: ref.watch(cacheStoreProvider),
      onStale: (at) => Future.microtask(() {
        ref.read(offlineDateProvider.notifier).set(at);
        ref.read(offlineFlagProvider.notifier).set(true);
      }),
      onFresh: () => Future.microtask(() => ref.read(offlineFlagProvider.notifier).set(false)),
      onQueue: (pending, sent, rejected) => Future.microtask(() => ref.read(queueStateProvider.notifier).set(pending, sent, rejected)),
      onUnauthorized: () => ref.read(sessionProvider.notifier).signedOut(),
    ));

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() {
    Future.microtask(restore);
    return const Session();
  }

  Future<void> restore() async {
    final api = ref.read(apiProvider);
    if (await api.tokens.read() == null) {
      state = const Session(loading: false);
      return;
    }
    try {
      state = Session(loading: false, user: await api.getMap('/me'));
    } on ApiException catch (e) {
      // Сеть недоступна — токен не трогаем; 401 обработает onUnauthorized.
      if (e.isNetwork) state = const Session(loading: false);
    }
  }

  Future<void> requestCode(String phone) => ref.read(apiProvider).post('/auth/otp/request', {'phone': phone});

  Future<void> verify(String phone, String code, {String deviceId = 'app', String? platform}) =>
      _signIn('/auth/otp/verify', {'phone': phone}, code, deviceId, platform);

  /// Додатковий канал входу: код на e-mail (лише коли `auth.email_login` у bootstrap).
  Future<void> requestEmailCode(String email) => ref.read(apiProvider).post('/auth/email/request', {'email': email});

  Future<void> verifyEmail(String email, String code, {String deviceId = 'app', String? platform}) =>
      _signIn('/auth/email/verify', {'email': email}, code, deviceId, platform);

  Future<void> _signIn(String path, Map<String, Object?> who, String code, String deviceId, String? platform) async {
    platform ??= kIsWeb ? 'web' : 'android';
    final api = ref.read(apiProvider);
    final r = await api.post(path, {...who, 'code': code, 'device': {'id': deviceId, 'platform': platform}});
    await api.tokens.write(r['access_token'] as String);
    state = Session(loading: false, user: Map<String, dynamic>.from(r['user'] as Map));
  }

  Future<void> logout() async {
    final api = ref.read(apiProvider);
    try {
      await api.post('/auth/logout');
    } on ApiException {
      // токен всё равно удаляем локально
    }
    await signedOut();
  }

  Future<void> signedOut() async {
    await ref.read(apiProvider).tokens.clear();
    // Кеш и офлайн-материалы принадлежат вошедшему пользователю — при выходе стираются полностью.
    await ref.read(cacheStoreProvider).clear();
    ref.read(queueStateProvider.notifier).set(0, 0, 0);
    state = const Session(loading: false);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(SessionNotifier.new);
