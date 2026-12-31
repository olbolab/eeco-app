import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notifications/notifications_screen.dart';
import '../features/seminars/seminars.dart' show urlOpenerProvider;
import 'api.dart';
import 'router.dart';
import 'session.dart';

/// Сообщение push, приведённое к простому виду (не зависит от Firebase — удобно подменять в тестах).
class PushMessage {
  const PushMessage({this.title, this.body, this.deeplink, this.category, this.notificationId});
  final String? title, body, deeplink, category;

  /// id сповіщення на сервері (`data.notification_id`): за ним застосунок повідомляє про доставку й відкриття.
  final int? notificationId;
}

abstract class PushGateway {
  /// Токен пристрою, якщо дозвіл уже є; нічого не запитує. null — push недоступний (немає Firebase або дозволу).
  Future<String?> start();

  /// Push налаштований, але дозволу ще немає: варто пояснити навіщо й запитати (ТЗ 10 §6).
  Future<bool> needsPermission();

  /// Системний запит дозволу. true — дозволено.
  Future<bool> requestPermission();
  Stream<String> get tokenRefreshed;
  Stream<PushMessage> get foreground;
  Stream<PushMessage> get opened; // нажатие на уведомление (в фоне или из закрытого состояния)
}

PushMessage _map(RemoteMessage m) => PushMessage(
      title: m.notification?.title,
      body: m.notification?.body,
      deeplink: m.data['deeplink'] as String?,
      category: m.data['category'] as String?,
      notificationId: int.tryParse('${m.data['notification_id'] ?? ''}'),
    );

class FirebasePushGateway implements PushGateway {
  FirebaseMessaging? _fm;
  bool _listening = false;
  final _opened = StreamController<PushMessage>.broadcast();

  @override
  Future<String?> start() async {
    if (kIsWeb) return null; // push у веб-версії (тест) не підтримується
    try {
      // Нужны google-services.json / GoogleService-Info.plist проекта Firebase; без них запуск пропускается.
      await Firebase.initializeApp();
    } catch (_) {
      return null;
    }
    final fm = _fm = FirebaseMessaging.instance;
    if (!_listening) {
      _listening = true;
      final initial = await fm.getInitialMessage();
      if (initial != null) Future.microtask(() => _opened.add(_map(initial)));
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _opened.add(_map(m)));
    }
    final status = (await fm.getNotificationSettings()).authorizationStatus;
    if (status != AuthorizationStatus.authorized && status != AuthorizationStatus.provisional) return null;

    // getToken/onTokenRefresh помечены устаревшими в пользу FID (onRegistered), но бэкенд шлёт через FCM v1 по registration token.
    // Переход на FID — только после проверки на реальном Firebase-проекте.
    // ignore: deprecated_member_use
    return fm.getToken();
  }

  @override
  Future<bool> needsPermission() async {
    final fm = _fm;
    if (fm == null) return false;
    final status = (await fm.getNotificationSettings()).authorizationStatus;
    return status != AuthorizationStatus.authorized && status != AuthorizationStatus.provisional;
  }

  @override
  Future<bool> requestPermission() async {
    final status = (await _fm?.requestPermission())?.authorizationStatus;
    return status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional;
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshed => _fm?.onTokenRefresh ?? const Stream.empty();
  @override
  Stream<PushMessage> get foreground => FirebaseMessaging.onMessage.map(_map);
  @override
  Stream<PushMessage> get opened => _opened.stream;
}

final pushGatewayProvider = Provider<PushGateway>((_) => FirebasePushGateway());

/// Чи показувати на головній пояснення перед запитом дозволу на сповіщення. «Пізніше» запам'ятовується на пристрої.
class PushPrompt extends Notifier<bool> {
  static const _key = 'push_prompt_dismissed';

  /// Задає [pushControllerProvider]: системний запит і, якщо дозволено, реєстрація токена.
  Future<void> Function()? onAllow;

  @override
  bool build() => false;

  Future<void> offer() async {
    if ((await SharedPreferences.getInstance()).getBool(_key) ?? false) return;
    state = true;
  }

  Future<void> allow() async {
    state = false;
    await onAllow?.call();
  }

  Future<void> later() async {
    state = false;
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  }
}

final pushPromptProvider = NotifierProvider<PushPrompt, bool>(PushPrompt.new);

/// `eeco://seminar/7` → экран приложения (из push и из внешних ссылок). Неизвестные или кривые ссылки открывают центр уведомлений.
String locationForDeeplink(String? link) {
  final u = link == null ? null : Uri.tryParse(link);
  if (u == null || u.scheme != 'eeco') return '/notifications';
  final arg = u.pathSegments.where((e) => e.isNotEmpty).firstOrNull;
  switch (u.host) {
    case 'seminar':
      return arg != null && RegExp(r'^\d+$').hasMatch(arg) ? '/seminars/$arg' : '/seminars';
    case 'library':
      return '/library';
    case 'material':
      return arg != null && RegExp(r'^\d+$').hasMatch(arg) ? '/material/$arg' : '/library';
    case 'assignments':
      return '/assignments';
    case 'study':
      return '/study';
    case 'news':
      return arg != null && RegExp(r'^\d+$').hasMatch(arg) ? '/news/$arg' : '/news';
    case 'alumni':
      return arg == 'requests' ? '/alumni/requests' : (arg == 'me' ? '/alumni/me' : '/alumni');
    case 'devices':
      return '/devices';
    case 'page':
      return arg != null && RegExp(r'^[a-z0-9-]+$').hasMatch(arg) ? '/pages/$arg' : '/about';
    case 'home':
      return '/home';
    case 'profile':
      return '/profile';
    case 'calculators':
      return arg == null ? '/calculators' : (RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(arg) ? '/calculators/$arg' : '/calculators');
    case 'atlas':
      // eeco://atlas/point/LU-1 или eeco://atlas
      final seg = u.pathSegments.where((e) => e.isNotEmpty).toList();
      if (seg.length == 2 && seg[0] == 'point' && RegExp(r'^[A-Za-z]+-\d+$').hasMatch(seg[1])) return '/atlas/point/${seg[1]}';
      return '/atlas';
    case 'certificate':
      return arg != null && RegExp(r'^\d+$').hasMatch(arg) ? '/certificate/$arg' : '/study';
  }
  return '/notifications';
}

/// Шлях Android App Link `/open/seminar/7` (https://app.osteoeast.eu/open/seminar/7) → екран; для інших шляхів `null`.
String? locationForAppLinkPath(String path) {
  if (!path.startsWith('/open/')) return null;
  return locationForDeeplink('eeco://${path.substring('/open/'.length)}');
}

/// Відкриває посилання зі сповіщення: https — у браузері, eeco:// — відповідний екран. [push] зберігає «Назад».
Future<void> openDeeplink(GoRouter router, Future<bool> Function(Uri) openUrl, String? link, {bool push = false}) async {
  if (link != null && link.startsWith('https://')) {
    final u = Uri.tryParse(link);
    if (u != null) await openUrl(u);
    return;
  }
  final to = locationForDeeplink(link);
  // Вкладки нижнього меню відкриваються переходом, а не поверх поточного екрана.
  const tabs = ['/home', '/seminars', '/library', '/profile'];
  if (push && !tabs.contains(to) && to != '/notifications') {
    router.push(to);
  } else if (!push || to != '/notifications') {
    router.go(to);
  }
}

/// Подключает push, пока пользователь вошёл: токен → сервер, свежие сообщения → список, нажатие → нужный экран.
final pushControllerProvider = Provider<void>((ref) {
  final gw = ref.watch(pushGatewayProvider);
  final subs = <StreamSubscription<dynamic>>[];
  ref.onDispose(() {
    for (final s in subs) {
      s.cancel();
    }
  });

  Future<void> sendToken(String token) async {
    try {
      await ref.read(apiProvider).put('/devices/current/push-token', {'token': token});
    } on ApiException {
      // повторится при следующем запуске или обновлении токена
    }
  }

  /// Метрики push на сервері: `delivered` (push дійшов до відкритого застосунку) і `opened` (користувач торкнувся). Помилки ігноруємо.
  Future<void> report(PushMessage m, String event) async {
    final id = m.notificationId;
    if (id == null) return;
    try {
      await ref.read(apiProvider).post('/notifications/$id/event', {'event': event});
    } on ApiException {
      // метрика не критична
    }
  }

  Future<void> begin() async {
    final token = await gw.start();
    if (token == null) {
      if (await gw.needsPermission()) {
        final prompt = ref.read(pushPromptProvider.notifier);
        prompt.onAllow = () async {
          if (await gw.requestPermission()) await begin();
        };
        await prompt.offer();
      }
      return;
    }
    await sendToken(token);
    subs
      ..add(gw.tokenRefreshed.listen(sendToken))
      ..add(gw.foreground.listen((m) {
        report(m, 'delivered');
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadCountProvider);
      }))
      ..add(gw.opened.listen((m) {
        report(m, 'opened');
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadCountProvider);
        openDeeplink(ref.read(routerProvider), ref.read(urlOpenerProvider), m.deeplink);
      }));
  }

  var started = false;
  void check(Session s) {
    if (s.signedIn && !started) {
      started = true;
      begin();
    }
    if (!s.signedIn) {
      started = false;
      for (final x in subs) {
        x.cancel();
      }
      subs.clear();
    }
  }

  check(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, s) => check(s));
});
