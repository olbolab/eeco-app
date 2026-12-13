import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/directions.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/notifications_screen.dart';

/// Плитки главной (концепт 2×3). Состав задаётся локально; позже — из home_layout.json (контент без релиза).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).asData?.value ?? 0;
    final l = AppLocalizations.of(context);
    final dir = directionByCode(ref.watch(directionProvider));
    bool has(String f) => dir == null || dir.features.contains(f);
    final tiles = <_Tile>[
      if (has('schedule')) _Tile(l.tileSchedule, Icons.event, '/seminars'),
      if (has('library')) _Tile(l.tileLibrary, Icons.menu_book, '/library'),
      if (has('study')) _Tile(l.tileMyStudy, Icons.school, '/study', push: true),
      if (has('atlas')) _Tile(l.tileAtlas, Icons.hub, '/atlas', push: true),
      if (has('calculators')) _Tile(l.tileCalculators, Icons.calculate, '/calculators', push: true),
      if (has('calculators')) _Tile(l.tileBioclock, Icons.schedule, '/calculators/bioclock', push: true),
      if (((ref.watch(sessionProvider).user?['roles'] as List?) ?? const []).contains('teacher')) _Tile(l.tileTeacher, Icons.how_to_reg, '/teacher', push: true),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle), actions: [
        if (dir != null)
          IconButton(
            key: const Key('switch-direction'),
            tooltip: l.switchDirection,
            icon: Image.asset(dir.logo, width: 30, height: 30),
            onPressed: () => context.go('/directions'),
          ),
        IconButton(
          key: const Key('bell'),
          icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none)),
          onPressed: () => context.push('/notifications').then((_) => ref.invalidate(unreadCountProvider)),
        ),
      ]),
      // Фіксована висота плитки (росте разом зі шрифтом), кількість колонок залежить від ширини екрана:
      // у горизонтальній орієнтації плитки не розтягуються на пів екрана.
      body: GridView(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 128 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        children: [
          for (final t in tiles)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('tile:${t.route ?? t.title}'),
                onTap: t.route == null ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.soon))) : () => t.push ? context.push(t.route!) : context.go(t.route!),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    // Плашка іконки: розбілений салатовий + фірмовий синій (6,1:1).
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(color: EecoColors.sageSoft, borderRadius: BorderRadius.all(Radius.circular(14))),
                      child: Icon(t.icon, size: 26, color: EecoColors.blue),
                    ),
                    Text(t.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile {
  _Tile(this.title, this.icon, this.route, {this.push = false});
  final bool push;
  final String title;
  final IconData icon;
  final String? route;
}
