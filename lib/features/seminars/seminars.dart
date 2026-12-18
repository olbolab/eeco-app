import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'seminar_filters.dart';
import 'seminar_month.dart';

class Seminar {
  Seminar({
    required this.id,
    required this.title,
    this.startsAt,
    this.endsAt,
    this.city,
    this.seatsLeft,
    this.myRegistration,
    this.registrationStatus,
    this.canCancel = true,
  });
  final int id;
  final String title;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? city;
  final int? seatsLeft;
  final String? myRegistration;
  final String? registrationStatus; // pending | confirmed | waitlist
  final bool canCancel;
  bool get onWaitlist => registrationStatus == 'waitlist';
  bool get registered => myRegistration != null;

  factory Seminar.fromJson(Map<String, dynamic> j) => Seminar(
    id: j['id'] as int,
    title: j['title'] as String,
    startsAt: j['starts_at'] == null
        ? null
        : DateTime.parse(j['starts_at'] as String).toLocal(),
    endsAt: j['ends_at'] == null ? null : DateTime.parse(j['ends_at'] as String).toLocal(),
    city: j['city'] as String?,
    seatsLeft: j['seats_left'] as int?,
    myRegistration: j['my_registration'] as String?,
    canCancel:
        (j['cancel'] as Map<String, dynamic>?)?['allowed'] as bool? ?? true,
    registrationStatus:
        (j['registration'] as Map<String, dynamic>?)?['status'] as String?,
  );
}

final seminarsProvider = FutureProvider.autoDispose<List<Seminar>>((ref) async {
  final f = ref.watch(seminarFiltersProvider);
  final rows = await ref.watch(apiProvider).getList(seminarsPath(f.toQuery()));
  return rows.map(Seminar.fromJson).toList();
});

/// Семінари календарного місяця (вид «Місяць») з тими самими фільтрами.
final monthSeminarsProvider = FutureProvider.autoDispose.family<List<Seminar>, DateTime>((ref, month) async {
  final f = ref.watch(seminarFiltersProvider);
  String d(DateTime x) => DateFormat('yyyy-MM-dd').format(x);
  final q = {...f.toQuery(), 'from': d(DateTime(month.year, month.month)), 'to': d(DateTime(month.year, month.month + 1))};
  final rows = await ref.watch(apiProvider).getList(seminarsPath(q));
  return rows.map(Seminar.fromJson).toList();
});

/// Відкриває посилання назовні (календар телефона); у тестах підміняється.
final urlOpenerProvider = Provider<Future<bool> Function(Uri)>((ref) => (u) => launchUrl(u, mode: LaunchMode.externalApplication));

enum SeminarsView { list, month }

class SeminarsScreen extends ConsumerStatefulWidget {
  const SeminarsScreen({super.key});
  @override
  ConsumerState<SeminarsScreen> createState() => _SeminarsScreenState();
}

class _SeminarsScreenState extends ConsumerState<SeminarsScreen> {
  SeminarsView view = SeminarsView.list;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filters = ref.watch(seminarFiltersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabSeminars),
        actions: [
          IconButton(
            key: const Key('open-filters'),
            tooltip: l.filters,
            onPressed: () => showSeminarFilters(context),
            icon: Badge(isLabelVisible: filters.activeCount > 0, label: Text('${filters.activeCount}'), child: const Icon(Icons.filter_list)),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SegmentedButton<SeminarsView>(
            key: const Key('seminars-view'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: SeminarsView.list, label: Text(l.viewList, key: const Key('view:list')), icon: const Icon(Icons.view_list)),
              ButtonSegment(value: SeminarsView.month, label: Text(l.viewMonth, key: const Key('view:month')), icon: const Icon(Icons.calendar_month)),
            ],
            selected: {view},
            onSelectionChanged: (v) => setState(() => view = v.first),
          ),
        ),
        Expanded(child: view == SeminarsView.list ? const _SeminarList() : const SeminarMonthView()),
      ]),
    );
  }
}

class _SeminarList extends ConsumerWidget {
  const _SeminarList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(seminarsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: FilledButton(
          onPressed: () => ref.invalidate(seminarsProvider),
          child: Text(l.retry),
        ),
      ),
      data: (items) => items.isEmpty
          ? Center(child: Text(l.empty))
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(seminarsProvider),
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => SeminarCard(items[i]),
              ),
            ),
    );
  }
}

class SeminarCard extends ConsumerWidget {
  const SeminarCard(this.s, {super.key});
  final Seminar s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final date = s.startsAt == null
        ? ''
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .add_Hm()
              .format(s.startsAt!);
    final seats = s.seatsLeft == null
        ? null
        : (s.seatsLeft == 0 ? l.noSeats : l.seatsLeft(s.seatsLeft!));
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
        title: Text(s.title),
        subtitle: Text(
          [
            date,
            s.city,
            s.onWaitlist ? l.onWaitlist : seats,
          ].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
        ),
        trailing: s.registered
            ? (!s.canCancel
                  ? Text(
                      l.cancelClosed,
                      key: Key('cancel-closed:${s.id}'),
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  : TextButton(
                      key: Key('cancel:${s.id}'),
                      onPressed: () => _act(
                        ref,
                        () => ref
                            .read(apiProvider)
                            .delete('/seminars/${s.id}/registration'),
                      ),
                      child: Text(l.cancelRegistration),
                    ))
            : FilledButton(
                key: Key('register:${s.id}'),
                onPressed: () => _act(
                  ref,
                  () => ref
                      .read(apiProvider)
                      .post('/seminars/${s.id}/registration'),
                ),
                child: Text(s.seatsLeft == 0 ? l.joinWaitlist : l.register),
              ),
        ),
        if (s.startsAt != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: Key('calendar:${s.id}'),
              onPressed: () => _addToCalendar(context, ref),
              icon: const Icon(Icons.event, size: 18),
              label: Text(l.addToCalendar),
            ),
          ),
      ]),
    );
  }

  /// Сервер видає короткочинне підписане посилання на .ics; телефон відкриває його у календарі.
  Future<void> _addToCalendar(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      final r = await ref.read(apiProvider).getMapFresh('/seminars/${s.id}/calendar-link');
      ok = await ref.read(urlOpenerProvider)(Uri.parse(r['url'] as String));
    } on ApiException {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(l.calendarFailed)));
  }

  Future<void> _act(WidgetRef ref, Future<void> Function() f) async {
    try {
      await f();
    } on ApiException {
      // 409 (уже записан / нет мест): список перечитывается и покажет актуальное состояние
    }
    ref.invalidate(seminarsProvider);
    ref.invalidate(monthSeminarsProvider);
  }
}
