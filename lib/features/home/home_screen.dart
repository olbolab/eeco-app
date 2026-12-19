import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap.dart';
import '../../core/directions.dart';
import '../../core/session.dart';
import '../../core/texts.dart';
import '../../l10n/app_localizations.dart';
import '../news/news_screen.dart';
import '../notifications/notifications_screen.dart';
import '../seminars/seminars.dart';

/// Плитки главной (концепт 2×3). Состав задаётся локально; позже — из home_layout.json (контент без релиза).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider).asData?.value ?? 0;
    final l = AppLocalizations.of(context);
    final dir = directionByCode(ref.watch(directionProvider));
    final boot = ref.watch(bootstrapProvider).asData?.value ?? Bootstrap.empty;
    // Розмежування за напрямами: атлас точок належить акупунктурі, остеопатія має власний розділ (/osteopathy).
    final osteo = boot.directionsEnabled && dir?.code == 'osteopathy';
    bool has(String f) => dir == null || (dir.features.contains(f) && !(osteo && f == 'atlas'));
    // Обраний напрям, до якого в користувача немає доступу (змінили права або акаунт): повертаємо на вибір напряму.
    if (dir != null && !ref.watch(allowedDirectionsProvider).contains(dir.code)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.mounted ? context.go('/directions') : null);
    }
    final isTeacher = ((ref.watch(sessionProvider).user?['roles'] as List?) ?? const []).contains('teacher');
    // Плитки, доступні цьому напряму й ролі; склад, порядок і стан модулів накладає bootstrap (адмінка).
    final all = <String, _Tile>{
      if (has('schedule')) 'schedule': _Tile('schedule', l.tileSchedule, Icons.event, '/seminars'),
      if (has('library')) 'library': _Tile('library', l.tileLibrary, Icons.menu_book, '/library'),
      if (osteo) 'osteo': _Tile('osteo', l.tileOsteopathy, Icons.accessibility_new, '/osteopathy', push: true),
      if (has('study')) 'study': _Tile('study', l.tileMyStudy, Icons.school, '/study', push: true),
      if (has('atlas')) 'atlas': _Tile('atlas', l.tileAtlas, Icons.hub, '/atlas', push: true),
      if (has('calculators')) 'calculators': _Tile('calculators', l.tileCalculators, Icons.calculate, '/calculators', push: true),
      if (has('calculators')) 'bioclock': _Tile('bioclock', l.tileBioclock, Icons.schedule, '/calculators/bioclock', push: true),
      if (has('atlas')) 'five_elements': _Tile('five_elements', l.tileFiveElements, Icons.pentagon_outlined, '/five-elements', push: true),
      'courses': _Tile('courses', l.tileCourses, Icons.play_lesson_outlined, '/courses', push: true),
      'news': _Tile('news', l.tileNews, Icons.newspaper, '/news', push: true),
      'alumni': _Tile('alumni', l.tileAlumni, Icons.groups, '/alumni', push: true),
      if (isTeacher) 'teacher': _Tile('teacher', l.tileTeacher, Icons.how_to_reg, '/teacher', push: true),
    };
    final order = [for (final t in boot.tiles) t.id, ...all.keys.where((k) => !boot.tiles.any((t) => t.id == k))];
    final tiles = <_Tile>[
      for (final id in order)
        if (all[id] case final t? when (boot.tiles.where((x) => x.id == id).firstOrNull?.visible ?? true) && boot.stateOf(id) != 'off')
          boot.stateOf(id) == 'preview' ? t.asPreview() : t,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(ref.tr('appTitle', l.appTitle)), actions: [
        if (dir != null)
          IconButton(
            key: const Key('switch-direction'),
            tooltip: l.switchDirection,
            icon: Image.asset(dir.logo, width: 30, height: 30),
            onPressed: () => context.go('/directions'),
          ),
        IconButton(
          key: const Key('global-search-button'),
          tooltip: l.searchTitle,
          icon: const Icon(Icons.search),
          onPressed: () => context.push('/search'),
        ),
        IconButton(
          key: const Key('bell'),
          icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none)),
          onPressed: () => context.push('/notifications').then((_) => ref.invalidate(unreadCountProvider)),
        ),
      ]),
      // Фіксована висота плитки (росте разом зі шрифтом), кількість колонок залежить від ширини екрана:
      // у горизонтальній орієнтації плитки не розтягуються на пів екрана.
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Column(children: [
            if (boot.blockEnabled('next_seminar')) const _NextSeminarBlock(),
            if (boot.blockEnabled('news_carousel') && boot.stateOf('news') != 'off') _NewsBlock(limit: boot.blockLimit('news_carousel')),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 128 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        delegate: SliverChildListDelegate([
          for (final t in tiles)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('tile:${t.route ?? t.id}'),
                onTap: t.route == null ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.soon))) : () => t.push ? context.push(t.route!) : context.go(t.route!),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    // Плашка іконки: розбілений салатовий + фірмовий синій (6,1:1).
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: const BorderRadius.all(Radius.circular(14))),
                      child: Icon(t.icon, size: 26, color: Theme.of(context).colorScheme.primary),
                    ),
                    Text(t.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ]),
          ),
        ),
      ]),
    );
  }
}

class _Tile {
  _Tile(this.id, this.title, this.icon, this.route, {this.push = false});
  final String id;
  final bool push;
  final String title;
  final IconData icon;
  final String? route;

  /// Модуль у режимі «превʼю»: плитка видима, але веде не в розділ, а на «скоро».
  _Tile asPreview() => _Tile(id, title, icon, null);
}

/// Найближчий семінар, на який користувач записаний.
class _NextSeminarBlock extends ConsumerWidget {
  const _NextSeminarBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final next = ref.watch(seminarsProvider).asData?.value.where((s) => s.registered && !s.onWaitlist).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final date = next.startsAt == null ? '' : DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(next.startsAt!);
    return Card(
      key: const Key('block:next_seminar'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ListTile(
        leading: Icon(Icons.event_available, color: Theme.of(context).colorScheme.primary),
        title: Text(l.nextSeminar),
        subtitle: Text([next.title, date, next.city].whereType<String>().where((e) => e.isNotEmpty).join(' · ')),
        onTap: () => context.go('/seminars'),
      ),
    );
  }
}

/// Остання новина (до [limit] штук) горизонтальною стрічкою.
class _NewsBlock extends ConsumerWidget {
  const _NewsBlock({required this.limit});
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(newsPreviewProvider(limit)).asData?.value ?? const <NewsItem>[];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(key: const Key('block:news'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Row(children: [
          Expanded(child: Text(l.tileNews, style: Theme.of(context).textTheme.titleMedium)),
          TextButton(onPressed: () => context.push('/news'), child: Text(l.newsAll)),
        ]),
      ),
      SizedBox(
        height: 120,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          for (final n in items)
            SizedBox(
              width: 240,
              child: Card(
                child: InkWell(
                  key: Key('news-block:${n.id}'),
                  onTap: () => context.push('/news/${n.id}'),
                  child: Padding(padding: const EdgeInsets.all(12), child: Text(n.title, maxLines: 4, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall)),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }
}
