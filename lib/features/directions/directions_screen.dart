import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/directions.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Вибір напряму після входу: одна платформа, один кабінет, у кожного напряму свій логотип і розділи.
class DirectionsScreen extends ConsumerWidget {
  const DirectionsScreen({super.key});

  String _name(AppLocalizations l, String code) => code == 'osteopathy' ? l.dirOsteopathy : l.dirAcupuncture;
  String _desc(AppLocalizations l, String code) => code == 'osteopathy' ? l.dirOsteopathyDesc : l.dirAcupunctureDesc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final allowed = ref.watch(allowedDirectionsProvider);
    // Єдиний доступний напрям (директор 24.12.2026: на першому етапі лише остеопатія): екран вибору пропускаємо.
    if (allowed.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(directionProvider.notifier).choose(allowed.first);
        if (context.mounted) context.go('/home');
      });
      return const Scaffold(body: SizedBox.shrink(key: Key('direction-auto')));
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
            decoration: BoxDecoration(color: EecoColors.splash, borderRadius: BorderRadius.circular(22)),
            child: Column(children: [
              const Text('EECO', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Digital Education Platform', style: TextStyle(color: EecoColors.gold, fontSize: 17)),
            ]),
          ),
          const SizedBox(height: 18),
          Text(l.platformSingle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(l.chooseDirection, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (allowed.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(l.directionsNone, key: const Key('directions-none'), textAlign: TextAlign.center)),
          for (final d in kDirections.where((d) => allowed.contains(d.code)))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                clipBehavior: Clip.antiAlias,
                // Кольорова смуга факультету: остеопатія синя, акупунктура зелена.
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: InkWell(
                  key: Key('direction:${d.code}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    await ref.read(directionProvider.notifier).choose(d.code);
                    if (context.mounted) context.go('/home');
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                    child: Row(children: [
                      Container(width: 6, height: 72, margin: const EdgeInsets.only(right: 12), decoration: BoxDecoration(color: directionBarColor(d.code), borderRadius: BorderRadius.circular(3))),
                      Image.asset(d.logo, width: 72, height: 72, fit: BoxFit.contain),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_name(l, d.code), style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(_desc(l, d.code), style: Theme.of(context).textTheme.bodySmall),
                      ])),
                      const Icon(Icons.chevron_right),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
