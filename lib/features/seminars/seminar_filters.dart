import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Вибрані фільтри розкладу (спільні для списку й виду «Місяць»).
class SeminarFilters {
  const SeminarFilters({this.country, this.city, this.type, this.teacher, this.mine = false});
  final int? country;
  final int? city;
  final String? type;
  final int? teacher;
  final bool mine;

  int get activeCount => [country, city, type, teacher].where((e) => e != null).length + (mine ? 1 : 0);

  /// Параметри запиту; порожні не передаються.
  Map<String, String> toQuery() => {
        'country': ?country?.toString(),
        'region': ?city?.toString(),
        'type': ?type,
        'teacher': ?teacher?.toString(),
        if (mine) 'mine': '1',
      };
}

/// `/seminars` з фільтрами; без параметрів шлях лишається `/seminars`.
String seminarsPath(Map<String, String> query) => query.isEmpty ? '/seminars' : Uri(path: '/seminars', queryParameters: query).toString();

class SeminarFiltersNotifier extends Notifier<SeminarFilters> {
  @override
  SeminarFilters build() => const SeminarFilters();
  void set(SeminarFilters f) => state = f;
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
          height: 160,
          child: Center(child: FilledButton(onPressed: () => ref.invalidate(seminarFilterOptionsProvider), child: Text(l.retry))),
        ),
        data: (o) {
          final cities = o.cities.where((c) => f.country == null || c.parentId == f.country).toList();
          return SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.filters, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _drop<int>('filter-country', l.filterCountry, f.country, [for (final c in o.countries) DropdownMenuItem(value: c.id, child: Text(c.name))],
                  (v) => setState(() => f = SeminarFilters(country: v, type: f.type, teacher: f.teacher, mine: f.mine)), l),
              _drop<int>('filter-city', l.filterCity, cities.any((c) => c.id == f.city) ? f.city : null, [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name))],
                  (v) => setState(() => f = SeminarFilters(country: f.country, city: v, type: f.type, teacher: f.teacher, mine: f.mine)), l),
              _drop<String>('filter-type', l.filterType, f.type, [for (final t in o.types) DropdownMenuItem(value: t, child: Text(seminarTypeLabel(l, t)))],
                  (v) => setState(() => f = SeminarFilters(country: f.country, city: f.city, type: v, teacher: f.teacher, mine: f.mine)), l),
              _drop<int>('filter-teacher', l.filterTeacher, f.teacher, [for (final t in o.teachers) DropdownMenuItem(value: t.id, child: Text(t.name))],
                  (v) => setState(() => f = SeminarFilters(country: f.country, city: f.city, type: f.type, teacher: v, mine: f.mine)), l),
              SwitchListTile(
                key: const Key('filter-mine'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.filterMine),
                value: f.mine,
                onChanged: (v) => setState(() => f = SeminarFilters(country: f.country, city: f.city, type: f.type, teacher: f.teacher, mine: v)),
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
