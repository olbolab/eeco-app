import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    final tiles = <_Tile>[
      _Tile(l.tileSchedule, Icons.event, '/seminars'),
      _Tile(l.tileLibrary, Icons.menu_book, '/library'),
      _Tile(l.tileMyStudy, Icons.school, '/study', push: true),
      _Tile(l.tileAtlas, Icons.hub, '/atlas', push: true),
      _Tile(l.tileCalculators, Icons.calculate, '/calculators', push: true),
      _Tile(l.tileBioclock, Icons.schedule, '/calculators/bioclock', push: true),
      if (((ref.watch(sessionProvider).user?['roles'] as List?) ?? const []).contains('teacher')) _Tile(l.tileTeacher, Icons.how_to_reg, '/teacher', push: true),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle), actions: [
        IconButton(
          key: const Key('bell'),
          icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none)),
          onPressed: () => context.push('/notifications').then((_) => ref.invalidate(unreadCountProvider)),
        ),
      ]),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (final t in tiles)
            Card(
              child: InkWell(
                key: Key('tile:${t.route ?? t.title}'),
                onTap: t.route == null ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.soon))) : () => t.push ? context.push(t.route!) : context.go(t.route!),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(t.icon, size: 40, color: EecoColors.gold),
                  const SizedBox(height: 8),
                  Text(t.title, textAlign: TextAlign.center),
                ]),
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
