import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session.dart';

/// Биометрия устройства (Face ID, отпечаток; запасной вариант — код устройства). Отдельный интерфейс — чтобы подменять в тестах.
abstract class BiometricAuth {
  Future<bool> isAvailable();
  Future<bool> authenticate(String reason);
}

class LocalBiometricAuth implements BiometricAuth {
  final _a = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    try {
      return await _a.isDeviceSupported() && (await _a.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _a.authenticate(localizedReason: reason);
    } catch (_) {
      return false; // отмена, блокировка датчика, нет настроек — остаёмся на экране блокировки
    }
  }
}

final biometricAuthProvider = Provider<BiometricAuth>((_) => LocalBiometricAuth());

final biometricAvailableProvider = FutureProvider<bool>((ref) => ref.watch(biometricAuthProvider).isAvailable());

/// Через сколько в фоне приложение просит разблокировку при возврате.
final lockAfterProvider = Provider<Duration>((_) => const Duration(minutes: 1));

/// Источник времени (подменяется в тестах).
final lockClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

const _kEnabledKey = 'biometric_lock';

/// Включена ли блокировка биометрией (хранится на устройстве, по умолчанию выключена).
class BiometricLockSetting extends Notifier<bool> {
  @override
  bool build() {
    Future.microtask(() async {
      final v = (await SharedPreferences.getInstance()).getBool(_kEnabledKey) ?? false;
      if (v != state) state = v;
    });
    return false;
  }

  Future<void> set(bool v) async {
    state = v;
    await (await SharedPreferences.getInstance()).setBool(_kEnabledKey, v);
  }
}

final biometricLockSettingProvider = NotifierProvider<BiometricLockSetting, bool>(BiometricLockSetting.new);

/// true — показан экран блокировки.
class AppLockState extends Notifier<bool> {
  @override
  bool build() => false;
  void lock() => state = true;
  void unlock() => state = false;
}

final appLockProvider = NotifierProvider<AppLockState, bool>(AppLockState.new);

/// Следит за жизненным циклом: холодный старт и возврат из фона дольше [lockAfterProvider] включают блокировку.
/// Только для вошедшего пользователя; новый вход по SMS-коду блокировку снимает (пользователь только что подтвердил себя).
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child, required this.lockScreen});
  final Widget child;
  final Widget Function(BuildContext) lockScreen;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future(() async {
      // холодный старт: если блокировка включена, закрываем приложение до разблокировки
      final on = (await SharedPreferences.getInstance()).getBool(_kEnabledKey) ?? false;
      if (on && mounted) ref.read(appLockProvider.notifier).lock();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = ref.read(lockClockProvider)();
    if (state == AppLifecycleState.paused) {
      _pausedAt = now;
    } else if (state == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null && ref.read(biometricLockSettingProvider) && now.difference(at) >= ref.read(lockAfterProvider)) {
        ref.read(appLockProvider.notifier).lock();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionProvider, (prev, next) {
      // явный вход (был выходом, не восстановлением сессии) снимает блокировку
      if (prev != null && !prev.loading && !prev.signedIn && next.signedIn) ref.read(appLockProvider.notifier).unlock();
    });
    final s = ref.watch(sessionProvider);
    final locked = ref.watch(appLockProvider) && s.signedIn;
    return Stack(children: [
      widget.child,
      if (locked) Positioned.fill(child: widget.lockScreen(context)),
    ]);
  }
}
