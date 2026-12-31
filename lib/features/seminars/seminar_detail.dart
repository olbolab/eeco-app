import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/retry_view.dart';
import '../../core/mini_markdown.dart';
import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'branch_contacts.dart';
import 'seminar_filters.dart';
import 'seminars.dart';
import '../../core/skeleton.dart';

/// Картка семінару: дати, місце з кнопкою «Відкрити на карті», викладач, опис і блок «Зміни» (ТЗ M4-3, M4-9).
final seminarDetailProvider = FutureProvider.autoDispose.family<Seminar, int>((ref, id) async {
  final r = await ref.watch(apiProvider).getMap('/seminars/$id');
  return Seminar.fromJson(Map<String, dynamic>.from(r['data'] as Map));
});

class SeminarDetailScreen extends ConsumerWidget {
  const SeminarDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(seminarDetailProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(l.tabSeminars)),
      body: async.when(
        loading: () => const SkeletonList(),
        error: (e, _) => e is ApiException && e.status == 404
            ? Center(child: Text(l.seminarGone, key: const Key('seminar-gone')))
            : RetryView(error: e, onRetry: () => ref.invalidate(seminarDetailProvider(id))),
        data: (s) => _Body(s),
      ),
    );
  }
}

/// «Час за місцем проведення: 10:00–18:00 (Europe/Kyiv, UTC+2)»; для кількох днів — з датами.
String _venueLine(BuildContext context, SeminarVenueTime vt) {
  final loc = Localizations.localeOf(context).toString();
  final sameDay = vt.end == null || (vt.end!.year == vt.start.year && vt.end!.month == vt.start.month && vt.end!.day == vt.start.day);
  final f = sameDay ? DateFormat.Hm(loc) : DateFormat.MMMd(loc).add_Hm();
  final range = vt.end == null || vt.end == vt.start ? f.format(vt.start) : '${f.format(vt.start)}–${f.format(vt.end!)}';
  return AppLocalizations.of(context).seminarVenueTime(range, '${vt.timezone}, ${vt.utcLabel}');
}

String _fmt(BuildContext context, DateTime d) => DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(d);

class _Body extends ConsumerWidget {
  const _Body(this.s);
  final Seminar s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final when = s.shownStart == null ? null : (s.shownEnd == null || s.shownEnd == s.shownStart ? _fmt(context, s.shownStart!) : '${_fmt(context, s.shownStart!)} – ${_fmt(context, s.shownEnd!)}');
    final seats = s.seatsLeft == null ? null : (s.seatsLeft == 0 ? l.noSeats : l.seatsLeft(s.seatsLeft!));
    final facts = <String?>[
      if (s.type != null) seminarTypeLabel(l, s.type!),
      if (s.hours != null && s.hours != '0') l.seminarHoursLine(s.hours!),
      s.cancelled ? l.seminarCancelled : (s.closed ? l.seminarClosed : (s.onWaitlist ? l.onWaitlist : (s.pending ? l.registrationPending : (s.confirmed ? l.registrationConfirmed : seats)))),
    ].whereType<String>().toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.title, key: const Key('seminar-title'), style: t.headlineSmall),
      if (facts.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(facts.join('\u00A0· '), key: const Key('seminar-facts'), style: t.bodyMedium)),
      const SizedBox(height: 12),
      if (when != null) _Row(icon: Icons.event, text: when, k: 'seminar-when'),
      if (s.priceText(Localizations.localeOf(context).toString()) case final price?)
        _Row(icon: Icons.payments_outlined, text: l.seminarPrice(price), k: 'seminar-price'),
      if (s.venueTime case final vt?) ...[
        _Row(icon: Icons.schedule, text: _venueLine(context, vt), k: 'seminar-venue-time'),
      ],
      if (s.city != null || s.venue?.address != null)
        _Row(icon: Icons.place_outlined, text: [s.city, s.venue?.address].whereType<String>().join(', '), k: 'seminar-place'),
      if (s.venue != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('open-map'),
            onPressed: () => _openMap(context, ref),
            icon: const Icon(Icons.map_outlined, size: 18),
            label: Text(l.openMap),
          ),
        ),
      if (s.contact case final c?) ...[
        _Row(icon: Icons.support_agent_outlined, text: [l.branchContact, c.name].whereType<String>().join(': '), k: 'seminar-contact'),
        Align(alignment: AlignmentDirectional.centerStart, child: KeyedSubtree(key: const Key('seminar-contact-call'), child: CallButton(c))),
      ],
      if (s.teacher != null && (s.teacherBio != null || s.teacherPhotoUrl != null))
        Padding(
          key: const Key('seminar-teacher'),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              key: const Key('teacher-photo'),
              radius: 28,
              foregroundImage: s.teacherPhotoUrl == null ? null : NetworkImage(s.teacherPhotoUrl!),
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${l.filterTeacher}: ${s.teacher}', style: t.titleSmall),
                if (s.teacherBio != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(s.teacherBio!, key: const Key('teacher-bio'))),
              ]),
            ),
          ]),
        )
      else if (s.teacher != null)
        _Row(icon: Icons.person_outline, text: '${l.filterTeacher}: ${s.teacher}', k: 'seminar-teacher'),
      if (s.prerequisites != null) _Row(icon: Icons.checklist, text: l.seminarPrerequisites(s.prerequisites!), k: 'seminar-prerequisites'),
      if (s.description != null) ...[
        const SizedBox(height: 12),
        Container(key: const Key('seminar-description'), alignment: AlignmentDirectional.centerStart, child: MiniMarkdown(s.description!)),
      ],
      const SizedBox(height: 16),
      _Action(s),
      if (s.changes.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(l.seminarChanges, key: const Key('changes-title'), style: t.titleMedium),
        const SizedBox(height: 8),
        for (final c in s.changes) _ChangeCard(c),
      ],
    ]);
  }

  /// Карта відкривається назовні (Карти/браузер): платних ключів і SDK карт у застосунку немає.
  Future<void> _openMap(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await ref.read(urlOpenerProvider)(s.venue!.mapUri(s.city));
    } catch (_) {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(l.mapFailed)));
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, required this.k});
  final IconData icon;
  final String text;
  final String k;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, key: Key(k))),
        ]),
      );
}

/// Запис / скасування / резерв — ті самі виклики, що й у списку; після дії перечитується картка й списки.
class _Action extends ConsumerWidget {
  const _Action(this.s);
  final Seminar s;

  Future<void> _run(WidgetRef ref, Future<void> Function() f) async {
    try {
      await f();
    } on ApiException {
      // 409 (вже записаний / немає місць): перечитування покаже актуальний стан
    }
    ref.invalidate(seminarDetailProvider(s.id));
    ref.invalidate(seminarsProvider);
    ref.invalidate(monthSeminarsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    if (!s.active) return const SizedBox.shrink(); // скасований чи закритий семінар: запис і скасування недоступні
    if (s.registered) {
      return !s.canCancel
          ? Text(l.cancelClosed, key: const Key('detail-cancel-closed'))
          : OutlinedButton(key: const Key('detail-cancel'), onPressed: () => _run(ref, () => ref.read(apiProvider).delete('/seminars/${s.id}/registration')), child: Text(l.cancelRegistration));
    }
    if (!s.eligible) {
      return Text(l.levelRequired(s.minLevel ?? 0), key: const Key('detail-level-required'));
    }
    return FilledButton(
      key: const Key('detail-register'),
      onPressed: () => _run(ref, () => ref.read(apiProvider).post('/seminars/${s.id}/registration')),
      child: Text(s.joinsWaitlist ? l.joinWaitlist : (s.registrationMode == 'approval' ? l.requestRegistration : l.register)),
    );
  }
}

class _ChangeCard extends StatelessWidget {
  const _ChangeCard(this.c);
  final SeminarChange c;

  String _value(BuildContext context, SeminarChangeItem i, String? v) {
    if (v == null || v.isEmpty) return '—';
    if (i.field == 'date_start') {
      final d = DateTime.tryParse(v);
      if (d != null) return _fmt(context, d.toLocal());
    }
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String line(SeminarChangeItem i) {
      final f = _value(context, i, i.from), t = _value(context, i, i.to);
      return switch (i.field) {
        'date_start' => l.changeDate(f, t),
        'place' => l.changePlace(f, t),
        'teacher' => l.changeTeacher(f, t),
        'venue' => l.changeVenue(f, t),
        'status' => i.to == 'reject' ? l.changeCancelled : l.changeReopened,
        _ => '${i.field}: $f → $t',
      };
    }

    return Card(
      key: Key('change:${c.at.millisecondsSinceEpoch}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_fmt(context, c.at), style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          for (final i in c.items) Text(line(i)),
        ]),
      ),
    );
  }
}
