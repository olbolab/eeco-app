import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/retry_view.dart';
import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import 'seminar_filters.dart';
import 'seminar_month.dart';
import '../../core/skeleton.dart';

class Seminar {
  Seminar({
    required this.id,
    required this.title,
    this.startsAt,
    this.endsAt,
    this.city,
    this.seatsLeft,
    this.myRegistration,
    this.status = 'active',
    this.registrationStatus,
    this.registrationMode,
    this.minLevel,
    this.eligible = true,
    this.canCancel = true,
    this.type,
    this.hours,
    this.price,
    this.currency,
    this.teacher,
    this.teacherBio,
    this.teacherPhotoUrl,
    this.direction,
    this.venue,
    this.description,
    this.prerequisites,
    this.venueTime,
    this.contact,
    this.changes = const [],
  });
  final int id;
  final String title;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? city;
  final int? seatsLeft;
  final String? myRegistration;
  final String? registrationStatus; // pending | confirmed | waitlist
  /// Режим запису семінару: instant | approval | waitlist.
  final String? registrationMode;
  /// Мінімальний рівень студента для запису (null — без обмежень) і чи вистачає його цьому користувачеві.
  final int? minLevel;
  final bool eligible;
  final bool canCancel;
  final String? type;
  /// Стан семінару: active | closed | reject (скасований). Скасований чи закритий семінар лишається у списку записаного студента.
  final String status;
  final String? hours;
  /// Ціна участі; null — не вказана (порожня або нульова в адмінці).
  final num? price;
  final String? currency;
  final String? teacher;
  /// Коротка біографія й фото викладача (лише в картці семінару; порожні, якщо їх не заповнено).
  final String? teacherBio;
  final String? teacherPhotoUrl;
  /// Напрям семінару (osteopathy | acupuncture); null — спільний.
  final String? direction;
  final SeminarVenue? venue;
  final String? description;
  final String? prerequisites;
  /// Час у місці проведення (за часовим поясом філії); null — сервер його не передав.
  final SeminarVenueTime? venueTime;
  final BranchContact? contact;
  /// Історія змін (лише в картці семінару), новіші першими.
  final List<SeminarChange> changes;
  /// Початок і кінець для показу: настінний час місця проведення (за часовим поясом філії), а не годинник пристрою.
  /// Без `venue_time` від сервера лишається момент у часовому поясі пристрою. Для порівнянь із «зараз» служать [startsAt]/[endsAt].
  DateTime? get shownStart => venueTime?.start ?? startsAt;
  DateTime? get shownEnd => venueTime?.end ?? endsAt;
  bool get onWaitlist => registrationStatus == 'waitlist';
  bool get registered => myRegistration != null;
  bool get cancelled => status == 'reject';
  bool get closed => status == 'closed';
  bool get active => status == 'active';
  bool get pending => registrationStatus == 'pending';
  bool get confirmed => registrationStatus == 'confirmed';
  /// Запис потрапляє в резерв: місць немає або семінар працює в режимі резерву.
  bool get joinsWaitlist => seatsLeft == 0 || registrationMode == 'waitlist';

  static String? _nonEmpty(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;

  static num? _price(Object? j) {
    final v = j is Map ? num.tryParse('${j['amount']}') : null;
    return v == null || v <= 0 ? null : v;
  }

  /// «4 500 UAH», «120,50 EUR» за правилами мови [locale]; null — ціни немає.
  String? priceText(String locale) {
    final v = price;
    if (v == null) return null;
    final f = NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: v == v.roundToDouble() ? 0 : 2);
    return [f.format(v), currency].whereType<String>().where((e) => e.isNotEmpty).join('\u00a0');
  }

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
    registrationMode: j['registration_mode'] as String?,
    minLevel: j['min_level'] as int?,
    eligible: j['eligible'] as bool? ?? true,
    type: j['type'] as String?,
    status: (j['status'] as String?) ?? 'active',
    hours: j['hours']?.toString(),
    price: _price(j['price']),
    currency: (j['price'] as Map?)?['currency'] as String?,
    teacher: (j['teacher'] as Map<String, dynamic>?)?['name'] as String?,
    teacherBio: _nonEmpty((j['teacher'] as Map?)?['bio']),
    teacherPhotoUrl: _nonEmpty((j['teacher'] as Map?)?['photo_url']),
    direction: j['direction'] as String?,
    venue: SeminarVenue.fromJson(j['venue']),
    description: (j['description'] as String?)?.trim().isEmpty ?? true ? null : (j['description'] as String).trim(),
    prerequisites: j['prerequisites'] as String?,
    venueTime: SeminarVenueTime.fromJson(j['venue_time']),
    contact: BranchContact.fromJson(j['contact']),
    changes: ((j['changes'] as List?) ?? const []).map((e) => SeminarChange.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
  );
}

/// Настінний час семінару в його часовому поясі та зміщення UTC на момент початку.
class SeminarVenueTime {
  const SeminarVenueTime({required this.timezone, required this.offsetMinutes, required this.start, this.end});
  final String timezone;
  final int offsetMinutes;
  final DateTime start; // настінний час місця (без часового поясу)
  final DateTime? end;

  static SeminarVenueTime? fromJson(Object? j) {
    if (j is! Map || j['starts_at_local'] == null) return null;
    return SeminarVenueTime(
      timezone: (j['timezone'] as String?) ?? '',
      offsetMinutes: (j['offset_minutes'] as num?)?.toInt() ?? 0,
      start: DateTime.parse(j['starts_at_local'] as String),
      end: j['ends_at_local'] == null ? null : DateTime.parse(j['ends_at_local'] as String),
    );
  }

  /// «UTC+2», «UTC−5:30».
  String get utcLabel {
    final a = offsetMinutes.abs();
    final h = a ~/ 60, m = a % 60;
    return 'UTC${offsetMinutes < 0 ? '−' : '+'}$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
  }
}

/// Контакт на місці (філії): ім'я або організація й телефон. Старий сервер поля не віддає, тоді null.
class BranchContact {
  const BranchContact({this.name, required this.phone});
  final String? name;
  final String phone;

  static BranchContact? fromJson(Object? j) {
    if (j is! Map) return null;
    final phone = _clean(j['phone']);
    return phone == null ? null : BranchContact(name: _clean(j['name']), phone: phone);
  }

  static String? _clean(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;

  /// Посилання для виклику: лише цифри й плюс, щоб пробіли чи дужки не ламали набір.
  Uri get callUri => Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));
}

/// Місце проведення: адреса й/або координати. Карта відкривається назовні, без ключів і SDK карт.
class SeminarVenue {
  const SeminarVenue({this.address, this.lat, this.lng});
  final String? address;
  final double? lat;
  final double? lng;

  static SeminarVenue? fromJson(Object? j) {
    if (j is! Map) return null;
    final v = SeminarVenue(address: j['address'] as String?, lat: (j['lat'] as num?)?.toDouble(), lng: (j['lng'] as num?)?.toDouble());
    return v.address == null && v.lat == null ? null : v;
  }

  /// Посилання «відкрити на карті»: координати точніші за адресу; [city] уточнює пошук за адресою.
  Uri mapUri(String? city) {
    final q = lat != null && lng != null ? '$lat,$lng' : [address, city].whereType<String>().join(', ');
    return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': q});
  }
}

/// Один запис історії: що саме змінилося (поле, було, стало).
class SeminarChange {
  const SeminarChange({required this.at, required this.items});
  final DateTime at;
  final List<SeminarChangeItem> items;

  factory SeminarChange.fromJson(Map<String, dynamic> j) => SeminarChange(
        at: DateTime.parse(j['at'] as String).toLocal(),
        items: ((j['changes'] as List?) ?? const []).map((e) => SeminarChangeItem.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      );
}

class SeminarChangeItem {
  const SeminarChangeItem(this.field, this.from, this.to);
  final String field; // date_start | place | teacher | venue | status
  final String? from;
  final String? to;

  factory SeminarChangeItem.fromJson(Map<String, dynamic> j) => SeminarChangeItem(j['field'] as String, j['old'] as String?, j['new'] as String?);
}

/// Сервер віддає розклад сторінками по 100; тут дочитуються всі (до 10 сторінок), далі застосовуються фільтри «доступні мені» і «з місцями».
Future<List<Seminar>> _loadSeminarPages(Ref ref, Map<String, String> query, SeminarFilters f) async {
  final api = ref.watch(apiProvider);
  final all = <Seminar>[];
  for (var page = 1; page <= 10; page++) {
    final rows = await api.getList(seminarsPath({...query, if (page > 1) 'page': '$page'}));
    all.addAll(rows.map(Seminar.fromJson));
    if (rows.length < 100) break;
  }
  return f.applyLocal<Seminar>(all, (s) => s.eligible, (s) => s.seatsLeft);
}

final seminarsProvider = FutureProvider.autoDispose<List<Seminar>>((ref) async {
  final f = ref.watch(seminarFiltersProvider);
  return _loadSeminarPages(ref, f.toQuery(), f);
});

/// Семінари календарного місяця (вид «Місяць») з тими самими фільтрами.
final monthSeminarsProvider = FutureProvider.autoDispose.family<List<Seminar>, DateTime>((ref, month) async {
  final f = ref.watch(seminarFiltersProvider);
  String d(DateTime x) => DateFormat('yyyy-MM-dd').format(x);
  final q = {...f.toQuery(), 'from': d(DateTime(month.year, month.month)), 'to': d(DateTime(month.year, month.month + 1))};
  return _loadSeminarPages(ref, q, f);
});

/// Схеми, які можна відкрити назовні. Посилання приходять із сервера (відео, календар, запис онлайн); `intent:`, `file:`,
/// `content:`, `market:` та інші схеми запускали б чужі програми або читали б файли телефона.
bool externalUrlAllowed(Uri u) => const {'https', 'http', 'mailto', 'tel'}.contains(u.scheme.toLowerCase());

/// Відкриває посилання назовні (календар телефона); у тестах підміняється.
final urlOpenerProvider = Provider<Future<bool> Function(Uri)>((ref) => (u) async => externalUrlAllowed(u) && await launchUrl(u, mode: LaunchMode.externalApplication));

/// Складає рядок деталей через « · ». Крапка прилипає до попереднього слова нерозривним пробілом,
/// тож при перенесенні новий рядок ніколи не починається з «·».
String joinDetails(Iterable<String?> parts) => parts.whereType<String>().where((e) => e.isNotEmpty).join('\u00A0· ');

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
      loading: () => const SkeletonList(),
      error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(seminarsProvider)),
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
    final date = s.shownStart == null
        ? ''
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .add_Hm()
              .format(s.shownStart!);
    final seats = s.seatsLeft == null
        ? null
        : (s.seatsLeft == 0 ? l.noSeats : l.seatsLeft(s.seatsLeft!));
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
        key: Key('seminar:${s.id}'),
        onTap: () => context.push('/seminars/${s.id}'),
        title: Text(s.title),
        subtitle: Text(
          joinDetails([
            date,
            s.city,
            s.priceText(Localizations.localeOf(context).toString()),
            s.cancelled ? l.seminarCancelled : (s.closed ? l.seminarClosed : (s.onWaitlist ? l.onWaitlist : (s.pending ? l.registrationPending : (s.confirmed ? l.registrationConfirmed : seats)))),
          ]),
        ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          // Дії картки завжди в одному порядку: головна дія (кнопка на всю ширину) зверху, «Додати в календар» під нею зліва.
          // Розташування не залежить від довжини напису й розміру шрифта.
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ?_mainAction(context, ref, l),
            if (s.startsAt != null && s.active)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: Key('calendar:${s.id}'),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
                  onPressed: () => _addToCalendar(context, ref),
                  icon: const Icon(Icons.event, size: 18),
                  label: Text(l.addToCalendar),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  /// Головна дія картки; null, якщо дій немає (скасований чи закритий семінар: стан видно в підписі).
  Widget? _mainAction(BuildContext context, WidgetRef ref, AppLocalizations l) {
    if (!s.active) return null;
    final small = Theme.of(context).textTheme.bodySmall;
    Widget plain(Widget w) => Align(alignment: AlignmentDirectional.centerStart, child: w);
    if (s.registered) {
      return !s.canCancel
          ? plain(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.cancelClosed, key: Key('cancel-closed:${s.id}'), style: small)))
          : plain(TextButton(
              key: Key('cancel:${s.id}'),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
              onPressed: () => _act(ref, () => ref.read(apiProvider).delete('/seminars/${s.id}/registration')),
              child: Text(l.cancelRegistration),
            ));
    }
    if (!s.eligible) {
      return plain(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.levelRequired(s.minLevel ?? 0), key: Key('level-required:${s.id}'), style: small)));
    }
    return FilledButton(
      key: Key('register:${s.id}'),
      onPressed: () => _act(ref, () => ref.read(apiProvider).post('/seminars/${s.id}/registration')),
      child: Text(s.joinsWaitlist ? l.joinWaitlist : (s.registrationMode == 'approval' ? l.requestRegistration : l.register), textAlign: TextAlign.center),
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
