import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/app_lock.dart';
import 'core/bootstrap.dart';
import 'core/locale.dart';
import 'core/push.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/theme_mode.dart';
import 'core/web_test.dart';
import 'features/auth/lock_screen.dart';
import 'l10n/app_localizations.dart';

void main() => runApp(const ProviderScope(retry: apiRetry, child: EecoApp()));

class EecoApp extends ConsumerWidget {
  const EecoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushControllerProvider);
    return MaterialApp.router(
      title: 'EECO Academy',
      theme: eecoTheme(),
      darkTheme: eecoDarkTheme(),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => WebTestBanner(
        child: UpdateGate(child: AppLockGate(lockScreen: (_) => const LockScreen(), child: child ?? const SizedBox.shrink())),
      ),
    );
  }
}
