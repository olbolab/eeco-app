import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/directions.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/bootstrap.dart';
import '../onboarding/onboarding_screen.dart';

/// Заставка з двома логотипами. Дотик (або кілька секунд) прибирає її: незалогінений бачить вхід,
/// залогінений без обраного напряму — вибір напряму, з обраним — головну.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.autoAfter = const Duration(seconds: 2)});
  final Duration? autoAfter;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoAfter != null) _timer = Timer(widget.autoAfter!, () => _leave());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_left || !mounted) return;
    final s = ref.read(sessionProvider);
    if (s.loading) {
      // сесія ще відновлюється: чекаємо ще мить, а не показуємо форму входу залогіненому
      _timer = Timer(const Duration(milliseconds: 300), () => _leave());
      return;
    }
    _left = true;
    // Вступні екрани бачить лише новий користувач до входу, один раз.
    final intro = !s.signedIn && !await onboardingSeen() && (await ref.read(bootstrapProvider.future).timeout(const Duration(seconds: 3), onTimeout: () => Bootstrap.empty)).onboarding;
    if (!mounted) return;
    context.go(intro ? '/onboarding' : !s.signedIn ? '/login' : (ref.read(directionProvider) == null ? '/directions' : '/home'));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: EecoColors.splash,
      body: GestureDetector(
        key: const Key('splash'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _leave(),
        child: SizedBox.expand(
          child: SafeArea(
          child: Column(children: [
            const Spacer(flex: 2),
            Image.asset('assets/brand/logo_osteopathy.png', height: 190),
            const Spacer(),
            Image.asset('assets/brand/logo_acupuncture.png', height: 250),
            const Spacer(flex: 2),
            const Text('East European College of Osteopathy\n& Classical Chinese Medicine', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, height: 1.4)),
            const SizedBox(height: 14),
            Text(l.splashTap, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 13)),
            const SizedBox(height: 28),
          ]),
        )),
      ),
    );
  }
}
