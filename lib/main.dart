import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'core/api.dart';
import 'core/app_lock.dart';
import 'core/bootstrap.dart';
import 'core/crash_report.dart';
import 'core/directions.dart';
import 'core/locale.dart';
import 'core/push.dart';
import 'core/reduce_motion.dart';
import 'core/remote_l10n.dart';
import 'core/router.dart';
import 'core/texts.dart';
import 'core/theme.dart';
import 'core/theme_mode.dart';
import 'core/web_test.dart';
import 'features/auth/lock_screen.dart';
import 'l10n/app_localizations.dart';

void main() {
  installCrashReporting(CrashReporter(enabled: crashReportingEnabled));
  runApp(const ProviderScope(retry: apiRetry, child: EecoApp()));
  // Версія йде на сервер заголовком X-App-Version (статистика за версіями); недоступна — просто не передається.
  PackageInfo.fromPlatform().then((p) => apiAppVersion = p.version, onError: (_) {});
}

class EecoApp extends ConsumerWidget {
  const EecoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushControllerProvider);
    return MaterialApp.router(
      title: 'EECO Academy',
      theme: eecoTheme(direction: ref.watch(directionProvider)),
      darkTheme: eecoDarkTheme(direction: ref.watch(directionProvider)),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: [
        ...AppLocalizations.supportedLocales,
        for (final l in ref.watch(bootstrapProvider).asData?.value.languages ?? const []) Locale(l.code),
      ],
      localizationsDelegates: [
        RemoteL10nDelegate(ref.watch(textOverridesProvider).asData?.value ?? TextOverrides.empty),
        ...AppLocalizations.localizationsDelegates.skip(1), // перший — вбудований делегат, його замінює наш
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => ReduceMotion(
        child: WebTestBanner(
          child: UpdateGate(child: AppLockGate(lockScreen: (_) => const LockScreen(), child: NarrowColumn(child: child ?? const SizedBox.shrink()))),
        ),
      ),
    );
  }
}

/// На широкому екрані (браузер, планшет) вміст стоїть по центру колонкою до [maxWidth], як на телефоні; на вузькому нічого не змінюється.
class NarrowColumn extends StatelessWidget {
  const NarrowColumn({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width <= maxWidth) return child;
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child)),
    );
  }
}
