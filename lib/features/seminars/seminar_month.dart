import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import 'seminars.dart';

/// Дні місяця, у які триває хоча б один семінар (від початку до кінця включно).
Set<DateTime> seminarDays(List<Seminar> items, DateTime month) {
  final days = <DateTime>{};
  for (final s in items) {
    final start = s.shownStart;
    if (start == null) continue;
    var d = DateTime(start.year, start.month, start.day);
    final end = s.shownEnd == null ? d : DateTime(s.shownEnd!.year, s.shownEnd!.month, s.shownEnd!.day);
    for (var i = 0; !d.isAfter(end) && i < 62; i++) {
      if (d.year == month.year && d.month == month.month) days.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
  }
  return days;
}

bool seminarOnDay(Seminar s, DateTime day) {
  final start = s.shownStart;
  if (start == null) return false;
  final a = DateTime(start.year, start.month, start.day);
  final b = s.shownEnd == null ? a : DateTime(s.shownEnd!.year, s.shownEnd!.month, s.shownEnd!.day);
  return !day.isBefore(a) && !day.isAfter(b);
}

class SeminarMonthView extends ConsumerStatefulWidget {
  const SeminarMonthView({super.key});
  @override
  ConsumerState<SeminarMonthView> createState() => _SeminarMonthViewState();
}

class _SeminarMonthViewState extends ConsumerState<SeminarMonthView> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selected;
  // Перше відкриття: якщо цього місяця семінарів немає, переходимо на місяць найближчого семінару (один раз).
  bool _jumpChecked = false;

  void _shift(int by) => setState(() {
        _jumpChecked = true;
        month = DateTime(month.year, month.month + by);
        selected = null;
      });

  Future<void> _jumpToNearest() async {
    try {
      final now = DateTime.now();
      final upcoming = (await ref.read(seminarsProvider.future))
          .map((s) => s.shownStart)
          .whereType<DateTime>()
          .where((d) => !d.isBefore(DateTime(now.year, now.month, now.day)))
          .toList()
        ..sort();
      if (!mounted || upcoming.isEmpty) return;
      final target = DateTime(upcoming.first.year, upcoming.first.month);
      if (target != month) setState(() => month = target);
    } catch (_) {
      // Не вдалося завантажити список: лишаємо поточний місяць.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final async = ref.watch(monthSeminarsProvider(month));
    final first = DateTime(month.year, month.month);
    final lead = (first.weekday - 1) % 7; // тиждень починається з понеділка
    final total = DateUtils.getDaysInMonth(month.year, month.month);
    final rows = ((lead + total) / 7).ceil();
    final items = async.asData?.value ?? const <Seminar>[];
    if (!_jumpChecked && async.hasValue) {
      _jumpChecked = true;
      if (items.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNearest());
    }
    final busy = seminarDays(items, month);
    final monday = DateTime(2024, 1, 1);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(monthSeminarsProvider(month)),
      child: ListView(children: [
        Row(children: [
          IconButton(key: const Key('month-prev'), tooltip: l.previousMonth, onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
          Expanded(
            child: Text(
              toBeginningOfSentenceCase(DateFormat.yMMMM(locale).format(month)) ?? '',
              key: const Key('month-title'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(key: const Key('month-next'), tooltip: l.nextMonth, onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            for (var i = 0; i < 7; i++)
              Expanded(child: Center(child: Text(DateFormat.E(locale).format(monday.add(Duration(days: i))), style: Theme.of(context).textTheme.labelSmall))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            for (var r = 0; r < rows; r++)
              Row(children: [
                for (var c = 0; c < 7; c++) _cell(context, r * 7 + c - lead + 1, total, busy),
              ]),
          ]),
        ),
        if (async.isLoading) const LinearProgressIndicator(),
        if (async.hasError) RetryView(error: async.error!, onRetry: () => ref.invalidate(monthSeminarsProvider(month))),
        if (selected != null) ..._dayList(context, items),
      ]),
    );
  }

  Widget _cell(BuildContext context, int day, int total, Set<DateTime> busy) {
    if (day < 1 || day > total) return const Expanded(child: SizedBox(height: 44));
    final date = DateTime(month.year, month.month, day);
    final has = busy.contains(date);
    final isSel = selected == date;
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        key: Key('day:$day'),
        onTap: () => setState(() => selected = date),
        child: Container(
          height: 44,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: isSel ? scheme.primaryContainer : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$day'),
            if (has) Container(key: Key('dot:$day'), width: 6, height: 6, decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle)),
          ]),
        ),
      ),
    );
  }

  List<Widget> _dayList(BuildContext context, List<Seminar> items) {
    final l = AppLocalizations.of(context);
    final day = items.where((s) => seminarOnDay(s, selected!)).toList();
    if (day.isEmpty) return [Padding(padding: const EdgeInsets.all(16), child: Center(child: Text(l.noSeminarsDay, key: const Key('no-seminars-day'))))];
    return [for (final s in day) SeminarCard(s)];
  }
}
