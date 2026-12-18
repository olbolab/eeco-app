import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_lock.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Закрывает приложение до биометрии. Запрос открывается сам; кнопка «Розблокувати» повторяет его,
/// «Вийти» — запасной выход (датчик сломан или не настроен), чтобы пользователь не оказался заблокирован навсегда.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});
  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    final reason = AppLocalizations.of(context).lockReason;
    setState(() => _busy = true);
    final ok = await ref.read(biometricAuthProvider).authenticate(reason);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) ref.read(appLockProvider.notifier).unlock();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('lock-screen'),
      backgroundColor: EecoColors.splash,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline, size: 72, color: Colors.white),
              const SizedBox(height: 24),
              Text(l.lockTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 32),
              FilledButton.icon(key: const Key('unlock'), onPressed: _busy ? null : _unlock, icon: const Icon(Icons.fingerprint), label: Text(l.lockUnlock)),
              const SizedBox(height: 12),
              TextButton(
                key: const Key('lock-sign-out'),
                onPressed: () {
                  ref.read(appLockProvider.notifier).unlock();
                  ref.read(sessionProvider.notifier).logout();
                },
                child: Text(l.logout, style: const TextStyle(color: Colors.white)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
