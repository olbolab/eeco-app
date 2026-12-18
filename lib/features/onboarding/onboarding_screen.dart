import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

const _kSeenKey = 'onboarding_done';

/// Чи вже бачив користувач вступні екрани (зберігається на пристрої).
Future<bool> onboardingSeen() async => (await SharedPreferences.getInstance()).getBool(_kSeenKey) ?? false;

Future<void> markOnboardingSeen() async => (await SharedPreferences.getInstance()).setBool(_kSeenKey, true);

/// 3 вступні екрани при першому запуску, до входу. «Пропустити» й «Розпочати» запам'ятовують, що екрани показано.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await markOnboardingSeen();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      (Icons.event_available, l.onbTitle1, l.onbBody1),
      (Icons.menu_book, l.onbTitle2, l.onbBody2),
      (Icons.hub_outlined, l.onbTitle3, l.onbBody3),
    ];
    final last = _index == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(key: const Key('onb-skip'), onPressed: _finish, child: Text(l.onbSkip)),
          ),
          Expanded(
            child: PageView(
              key: const Key('onb-pages'),
              controller: _page,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final p in pages)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(p.$1, size: 96, color: Theme.of(context).colorScheme.secondary),
                      const SizedBox(height: 32),
                      Text(p.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      Text(p.$3, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
                    ]),
                  ),
              ],
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < pages.length; i++)
              Container(
                margin: const EdgeInsets.all(4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: i == _index ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.outlineVariant),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('onb-next'),
                onPressed: last ? _finish : () => _page.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                child: Text(last ? l.onbStart : l.onbNext),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
