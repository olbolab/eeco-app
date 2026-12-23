import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/retry_view.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Вибрані фільтри розкладу (спільні для списку й виду «Місяць»).
class SeminarFilters {
  const SeminarFilters({this.country, this.city, this.type, this.teacher, this.mine = false, this.direction, this.available = false, this.withSeats = false});
  final int? country;
  final int? city;
  final String? type;
  final int? teacher;
  final bool mine;

  /// Напрям (osteopathy | acupuncture); null — усі.
  final String? direction;

  /// Лише семінари, на які цьому користувачеві дозволено записатися (вистачає рівня).
  final bool available;

  /// Лише семінари з вільними місцями.
  final bool withSeats;

  int get activeCount => [country, city, type, teacher, direction].where((e) => e != null).length + (mine ? 1 : 0) + (available ? 1 : 0) + (withSeats ? 1 : 0);

  SeminarFilters copyWith({Object? country = _keep, Object? city = _keep, Object? type = _keep, Object? teacher = _keep, bool? mine, Object? direction = _keep, bool? available, bool? withSeats}) => SeminarFilters(
        country: identical(country, _keep) ? this.country : country as int?,
        city: identical(city, _keep) ? this.city : city as int?,
        type: identical(type, _keep) ? this.type : type as String?,
        teacher: identical(teacher, _keep) ? this.teacher : teacher as int?,
        mine: mine ?? this.mine,
        direction: identical(direction, _keep) ? this.direction : direction as String?,
        available: available ?? this.available,
        withSeats: withSeats ?? this.withSeats,
      );

  /// Параметри запиту; порожні не передаються. «Доступні мені» і «з місцями» сервер не фільтрує: це робить застосунок ([applyLocal]).
  Map<String, String> toQuery() => {
        'country': ?country?.toString(),
        'region': ?city?.toString(),
        'type': ?type,
        'teacher': ?teacher?.toString(),
        'direction': ?direction,
        if (mine) 'mine': '1',
      };

  /// Фільтри, яких немає на сервері: за рівнем допуску й вільними місцями.
  List<T> applyLocal<T>(List<T> items, bool Function(T) eligible, int? Function(T) seatsLeft) =>
      items.where((s) => (!available || eligible(s)) && (!withSeats || (seatsLeft(s) ?? 1) > 0)).toList();

  Map<String, Object?> toJson() => {'country': country, 'city': city, 'type': type, 'teacher': teacher, 'mine': mine, 'direction': direction, 'available': available, 'withSeats': withSeats};

  factory SeminarFilters.fromJson(Map<String, dynamic> j) => SeminarFilters(
        country: j['country'] as int?,
        city: j['city'] as int?,
        type: j['type'] as String?,
        teacher: j['teacher'] as int?,
        mine: j['mine'] == true,
        direction: j['direction'] as String?,
        available: j['available'] == true,
        withSeats: j['withSeats'] == true,
      );
}

const Object _keep = Object();

/// `/seminars` з фільтрами; без параметрів шлях лишається `/seminars`.
String seminarsPath(Map<String, String> query) => query.isEmpty ? '/seminars' : Uri(path: '/seminars', queryParameters: query).toString();

const _kFiltersKey = 'seminar_filters';

/// Вибір фільтрів запам'ятовується між запусками застосунку.
class SeminarFiltersNotifier extends Notifier<SeminarFilters> {
  @override
  SeminarFilters build() {
    _restore();
    return const SeminarFilters();
  }

  Future<void> _restore() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_kFiltersKey);
      if (raw != null && state.activeCount == 0) state = SeminarFilters.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {}
  }

  void set(SeminarFilters f) {
    state = f;
    SharedPreferences.getInstance().then((p) => f.activeCount == 0 ? p.remove(_kFiltersKey) : p.setString(_kFiltersKey, jsonEncode(f.toJson()))).catchError((_) => false);
  }
}

final seminarFiltersProvider = NotifierProvider<SeminarFiltersNotifier, SeminarFilters>(SeminarFiltersNotifier.new);

class FilterOption {
  const FilterOption(this.id, this.name, [this.parentId]);
  final int id;
  final String name;
  final int? parentId;
}

class SeminarFilterOptions {
  const SeminarFilterOptions({this.countries = const [], this.cities = const [], this.types = const [], this.teachers = const []});
  final List<FilterOption> countries;
  final List<FilterOption> cities;
  final List<String> types;
  final List<FilterOption> teachers;

  factory SeminarFilterOptions.fromJson(Map<String, dynamic> j) {
    List<FilterOption> opts(String k) => ((j[k] as List?) ?? const []).map((e) => FilterOption(e['id'] as int, e['name'] as String, e['country_id'] as int?)).toList();
    return SeminarFilterOptions(
      countries: opts('countries'),
      cities: opts('cities'),
      types: ((j['types'] as List?) ?? const []).cast<String>(),
      teachers: opts('teachers'),
    );
  }
}

final seminarFilterOptionsProvider = FutureProvider.autoDispose<SeminarFilterOptions>((ref) async {
  return SeminarFilterOptions.fromJson(await ref.watch(apiProvider).getMap('/seminars/filters'));
});

String seminarTypeLabel(AppLocalizations l, String type) => switch (type) {
      'basic' => l.typeBasic,
      'practitioner' => l.typePractitioner,
      'specialist' => l.typeSpecialist,
      'additional' => l.typeAdditional,
      _ => type,
    };

Future<void> showSeminarFilters(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _FiltersSheet(),
    );

class _FiltersSheet extends ConsumerStatefulWidget {
  const _FiltersSheet();
  @override
  ConsumerState<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<_FiltersSheet> {
  late SeminarFilters f = ref.read(seminarFiltersProvider);

  Widget _drop<T>(String key, String label, T? value, List<DropdownMenuItem<T>> items, ValueChanged<T?> on, AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T?>(
        key: Key('$key:${value ?? 'all'}'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: [DropdownMenuItem<T?>(value: null, child: Text(l.filterAll)), ...items],
        onChanged: on,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final opts = ref.watch(seminarFilterOptionsProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: opts.when(
        loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => SizedBox(
          height: 240,
          child: RetryView(error: e, onRetry: () => ref.invalidate(seminarFilterOptionsProvider)),
        ),
        data: (o) {
          final cities = o.cities.where((c) => f.country == null || c.parentId == f.country).toList();
          return SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.filters, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _drop<int>('filter-country', l.filterCountry, f.country, [for (final c in o.countries) DropdownMenuItem(value: c.id, child: Text(c.name))],
                  (v) => setState(() => f = f.copyWith(country: v, city: null)), l),
              _drop<int>('filter-city', l.filterCity, cities.any((c) => c.id == f.city) ? f.city : null, [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name))],
                  (v) => setState(() => f = f.copyWith(city: v)), l),
              _drop<String>('filter-type', l.filterType, f.type, [for (final t in o.types) DropdownMenuItem(value: t, child: Text(seminarTypeLabel(l, t)))],
                  (v) => setState(() => f = f.copyWith(type: v)), l),
              _drop<int>('filter-teacher', l.filterTeacher, f.teacher, [for (final t in o.teachers) DropdownMenuItem(value: t.id, child: Text(t.name))],
                  (v) => setState(() => f = f.copyWith(teacher: v)), l),
              _drop<String>('filter-direction', l.filterDirection, f.direction, [
                DropdownMenuItem(value: 'osteopathy', child: Text(l.dirOsteopathy)),
                DropdownMenuItem(value: 'acupuncture', child: Text(l.dirAcupuncture)),
              ], (v) => setState(() => f = f.copyWith(direction: v)), l),
              SwitchListTile(
                key: const Key('filter-available'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.filterAvailable),
                value: f.available,
                onChanged: (v) => setState(() => f = f.copyWith(available: v)),
              ),
              SwitchListTile(
                key: const Key('filter-seats'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.filterWithSeats),
                value: f.withSeats,
                onChanged: (v) => setState(() => f = f.copyWith(withSeats: v)),
              ),
              SwitchListTile(
                key: const Key('filter-mine'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.filterMine),
                value: f.mine,
                onChanged: (v) => setState(() => f = f.copyWith(mine: v)),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('filters-reset'),
                    onPressed: () {
                      ref.read(seminarFiltersProvider.notifier).set(const SeminarFilters());
                      Navigator.pop(context);
                    },
                    child: Text(l.filterReset),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('filters-apply'),
                    onPressed: () {
                      ref.read(seminarFiltersProvider.notifier).set(f);
                      Navigator.pop(context);
                    },
                    child: Text(l.filterApply),
                  ),
                ),
              ]),
            ]),
          );
        },
      ),
    );
  }
}
