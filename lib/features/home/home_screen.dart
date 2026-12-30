import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap.dart';
import '../../core/config.dart';
import '../../core/push.dart' show pushPromptProvider;
import '../../core/directions.dart';
import '../../core/session.dart';
import '../../core/texts.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../news/news_screen.dart';
import '../notifications/notifications_screen.dart';
import '../seminars/seminars.dart';
import '../study/study_screen.dart' show studyProvider;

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
    final allowedDirs = ref.watch(allowedDirectionsProvider);
    if (dir != null && !allowedDirs.contains(dir.code)) {
      // Лишився один дозволений напрям: переходимо на нього без екрана вибору.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        allowedDirs.length == 1 ? ref.read(directionProvider.notifier).choose(allowedDirs.first) : context.go('/directions');
      });
    }
    final roles = ((ref.watch(sessionProvider).user?['roles'] as List?) ?? const []).cast<Object?>();
    final isTeacher = roles.contains('teacher') || roles.contains('assistant'); // асистент бачить лише учасників своїх семінарів
    // Плитки, доступні цьому напряму й ролі; склад, порядок і стан модулів накладає bootstrap (адмінка).
    final all = <String, _Tile>{
      if (has('schedule')) 'schedule': _Tile('schedule', l.tileSchedule, Icons.event, '/seminars'),
      if (has('library')) 'library': _Tile('library', l.tileLibrary, Icons.menu_book, '/library'),
      if (osteo) 'osteo': _Tile('osteo', l.tileOsteopathy, Icons.accessibility_new, '/osteopathy', push: true),
      if (has('study')) 'study': _Tile('study', l.tileMyStudy, Icons.school, '/study', push: true),
      if (has('atlas')) 'atlas': _Tile('atlas', l.tileAtlas, Icons.hub, '/atlas', push: true),
      if (has('calculators')) 'calculators': _Tile('calculators', l.tileCalculators, Icons.calculate, '/calculators', push: true),
      if (has('calculators')) 'bioclock': _Tile('bioclock', l.tileBioclock, Icons.schedule, '/calculators/bioclock', push: true),
      if (has('five_elements')) 'five_elements': _Tile('five_elements', l.tileFiveElements, Icons.pentagon_outlined, '/five-elements', push: true),
      'courses': _Tile('courses', l.tileCourses, Icons.play_lesson_outlined, '/courses', push: true),
      'news': _Tile('news', l.tileNews, Icons.newspaper, '/news', push: true),
      'alumni': _Tile('alumni', l.tileAlumni, Icons.groups, '/alumni', push: true),
      if (isTeacher) 'teacher': _Tile('teacher', l.tileTeacher, Icons.how_to_reg, '/teacher', push: true),
      // Керування філією — у веб-панелі (ТЗ 03 §2): плитка лише відкриває її в браузері.
      if (roles.any(_isCoordinator)) 'branch': _Tile('branch', l.tileBranch, Icons.apartment, adminUrl),
    };
    final order = [for (final t in boot.tiles) t.id, ...all.keys.where((k) => !boot.tiles.any((t) => t.id == k))];
    final tiles = <_Tile>[
      for (final id in order)
        if (all[id] case final t? when (boot.tiles.where((x) => x.id == id).firstOrNull?.visible ?? true) && boot.stateOf(id) != 'off')
          if (_allowed(boot, id, roles)) (boot.stateOf(id) == 'preview' ? t.asPreview() : t).withIcon(_icons[boot.tiles.where((x) => x.id == id).firstOrNull?.icon]),
    ];
    return Scaffold(
      appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(ref.tr('appTitle', l.appTitle)),
        Text('College of Osteopathy EECO', key: const Key('college-subtitle'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400)),
      ]), actions: [
        if (dir != null && kDirections.where((d) => !hiddenDirections.contains(d.code)).length > 1)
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
          tooltip: l.notifications,
          icon: Badge(isLabelVisible: unread > 0, label: Text(unread > 99 ? '99+' : '$unread'), child: const Icon(Icons.notifications_none)),
          onPressed: () => context.push('/notifications').then((_) => ref.invalidate(unreadCountProvider)),
        ),
      ]),
      // Фіксована висота плитки (росте разом зі шрифтом), кількість колонок залежить від ширини екрана:
      // у горизонтальній орієнтації плитки не розтягуються на пів екрана.
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          // stretch: картки на всю ширину, їхні краї збігаються з сіткою плиток (без нього Column центрує вузькі картки).
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (ref.watch(pushPromptProvider)) const _PushPromptCard(),
            for (final b in boot.banners)
              if (b.roles.isEmpty || b.roles.any(roles.contains))
                _BannerCard(banner: b, route: b.route == null ? null : tiles.where((t) => t.id == b.route).firstOrNull),
            if (tiles.any((t) => t.id == 'study')) const _CabinetCard(),
            if (boot.blockEnabled('next_seminar')) const _NextSeminarBlock(),
            if (boot.blockEnabled('news_carousel') && boot.stateOf('news') != 'off') _NewsBlock(limit: boot.blockLimit('news_carousel')),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          // Великий шрифт на вузькому екрані: одна колонка, інакше назви плиток рвуться посеред слова.
          maxCrossAxisExtent: 200 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          mainAxisExtent: 128 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        delegate: SliverChildListDelegate([
          for (final t in tiles)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('tile:${t.route == adminUrl ? t.id : t.route ?? t.id}'),
                onTap: t.route == null ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.soon))) : () => t.route == adminUrl ? ref.read(urlOpenerProvider)(Uri.parse(adminUrl)) : (t.push ? context.push(t.route!) : context.go(t.route!)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    // Плашка іконки: розбілений салатовий + фірмовий синій (6,1:1).
                    // Розклад, бібліотека й «Моє навчання» мають кольори брендбуку; інструменти лишаються світлими.
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: sectionTileColors(t.id)?.$1 ?? _toolTileColor(Theme.of(context)), borderRadius: const BorderRadius.all(Radius.circular(14))),
                      child: Icon(t.icon, size: 26, color: sectionTileColors(t.id)?.$2 ?? Theme.of(context).colorScheme.primary),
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

/// Підкладка іконки плиток-інструментів: світло-салатова на світлій темі; на темній — помітний тон акценту, а не майже чорний зелений.
Color _toolTileColor(ThemeData theme) {
  final scheme = theme.colorScheme;
  return theme.brightness == Brightness.dark ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.28), scheme.surface) : scheme.primaryContainer;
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
  _Tile withIcon(IconData? other) => other == null ? this : _Tile(id, title, other, route, push: push);
}

/// Банер-оголошення над плитками. Натискання веде в розділ, якщо він доступний і не в режимі «скоро».
class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, this.route});
  final HomeBanner banner;
  final _Tile? route;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (banner.style) {
      'warning' => (scheme.errorContainer, scheme.onErrorContainer, Icons.warning_amber_rounded),
      'success' => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.campaign_outlined),
      _ => (scheme.secondaryContainer, scheme.onSecondaryContainer, Icons.info_outline),
    };
    final target = route?.route;
    return Card(
      key: Key('banner:${banner.id}'),
      color: bg,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: target == null ? null : () => route!.push ? context.push(target) : context.go(target),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: fg),
            const SizedBox(width: 12),
            Expanded(child: Text(banner.textFor(Localizations.localeOf(context).languageCode), style: TextStyle(color: fg))),
            if (target != null) Icon(Icons.chevron_right, color: fg),
          ]),
        ),
      ),
    );
  }
}

/// Значки, які можна вибрати для плитки в адмінці.
const _icons = <String?, IconData>{
  'calendar': Icons.event, 'book': Icons.menu_book, 'school': Icons.school, 'body': Icons.accessibility_new, 'calculate': Icons.calculate,
  'clock': Icons.schedule, 'news': Icons.newspaper, 'people': Icons.groups, 'star': Icons.star_outline, 'video': Icons.play_circle_outline,
  'spa': Icons.spa_outlined, 'info': Icons.info_outline,
};

/// Плитка «лише для ролей»: порожній перелік ролей означає «усім».
bool _allowed(Bootstrap boot, String id, List<Object?> mine) {
  final only = boot.tiles.where((x) => x.id == id).firstOrNull?.roles ?? const <String>[];
  return only.isEmpty || only.any(mine.contains);
}

bool _isCoordinator(Object? role) => role == 'branch_coordinator' || role == 'country_coordinator' || (role is String && role.startsWith('moderator_'));

/// Адреса веб-панелі: той самий сервер, що й API.
final adminUrl = AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '/admin');

/// Пояснення перед системним запитом дозволу на сповіщення.
class _PushPromptCard extends ConsumerWidget {
  const _PushPromptCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Card(
      key: const Key('push-prompt'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.pushPromptTitle, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(l.pushPromptText),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(spacing: 8, children: [
              TextButton(key: const Key('push-later'), onPressed: () => ref.read(pushPromptProvider.notifier).later(), child: Text(l.pushPromptLater)),
              FilledButton(key: const Key('push-allow'), onPressed: () => ref.read(pushPromptProvider.notifier).allow(), child: Text(l.pushPromptAllow)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Велика картка «Особистий кабінет» з прогресом програми (M2-2).
class _CabinetCard extends ConsumerWidget {
  const _CabinetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final percent = (((ref.watch(studyProvider).asData?.value['card'] as Map?)?['hours'] as Map?)?['percent'] as num?)?.toDouble();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('cabinet-card'),
        onTap: () => context.push('/study'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.homeCabinetOver, style: theme.textTheme.labelSmall),
            const SizedBox(height: 2),
            Text(l.homeCabinet, style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
            Text(l.homeCabinetSub, style: theme.textTheme.bodySmall),
            if (percent != null) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(key: const Key('cabinet-progress'), value: percent / 100),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Найближчий семінар, на який користувач записаний.
class _NextSeminarBlock extends ConsumerWidget {
  const _NextSeminarBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final next = ref.watch(seminarsProvider).asData?.value.where((s) => s.registered && !s.onWaitlist).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final date = next.shownStart == null ? '' : DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(next.shownStart!);
    return Card(
      key: const Key('block:next_seminar'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ListTile(
        leading: Icon(Icons.event_available, color: Theme.of(context).colorScheme.primary),
        title: Text(l.nextSeminar),
        subtitle: Text(joinDetails([next.title, date, next.city])),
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
