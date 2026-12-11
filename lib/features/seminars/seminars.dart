import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

class Seminar {
  Seminar({
    required this.id,
    required this.title,
    this.startsAt,
    this.city,
    this.seatsLeft,
    this.myRegistration,
    this.registrationStatus,
    this.canCancel = true,
  });
  final int id;
  final String title;
  final DateTime? startsAt;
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
  final rows = await ref.watch(apiProvider).getList('/seminars');
  return rows.map(Seminar.fromJson).toList();
});

class SeminarsScreen extends ConsumerWidget {
  const SeminarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(seminarsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabSeminars)),
      body: async.when(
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
                  itemBuilder: (_, i) => _SeminarCard(items[i]),
                ),
              ),
      ),
    );
  }
}

class _SeminarCard extends ConsumerWidget {
  const _SeminarCard(this.s);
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
      child: ListTile(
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
    );
  }

  Future<void> _act(WidgetRef ref, Future<void> Function() f) async {
    try {
      await f();
    } on ApiException {
      // 409 (уже записан / нет мест): список перечитывается и покажет актуальное состояние
    }
    ref.invalidate(seminarsProvider);
  }
}
