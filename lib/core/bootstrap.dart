import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/app_localizations.dart';
import 'session.dart';
import 'theme.dart';

/// Відповідь `GET /app/bootstrap`: мінімальна версія, стани модулів, склад головного екрана.
class Bootstrap {
  const Bootstrap({this.minVersion = const {}, this.modules = const {}, this.tiles = const [], this.blocks = const [], this.banners = const [], this.emailLogin = false, this.directionsEnabled = false, this.teacherParticipantTools = false, this.directionSections = const {}, this.onboarding = true, this.languages = const []});
  final Map<String, String> minVersion;

  /// Мови інтерфейсу, додані в адмінці без випуску застосунку.
  final List<({String code, String name})> languages;

  /// Чи показувати екрани знайомства при першому запуску (перемикач в адмінці).
  final bool onboarding;

  /// Модуль: true (увімкнено), 'preview' (з позначкою «скоро») або false (вимкнено). Невідомий модуль вважається увімкненим,
  /// крім `news`, `atlas2d`, `courses`, `alumni` і `five_elements` (етап 3): вони з'являються лише коли їх явно ввімкнули в адмінці.
  final Map<String, Object?> modules;
  final List<({String id, bool visible, String? icon, List<String> roles})> tiles;
  final List<({String type, bool enabled, int limit})> blocks;

  /// Оголошення над плитками (адмінка → «Банери головного екрана»): сервер віддає лише ті, що діють сьогодні.
  final List<HomeBanner> banners;

  /// Вхід за кодом на e-mail увімкнено на сервері (`auth.email_login`); SMS лишається основним.
  final bool emailLogin;

  /// Розмежування доступу за напрямами увімкнено на сервері (модуль `directions`): вибір напряму лише з доступних,
  /// розділ «Остеопатія» на головній. Вимкнено — поведінка як раніше.
  final bool directionsEnabled;

  /// Завдання з відгуками й оголошення викладача (`teacher.participant_tools`): за рішенням директора 26.12.2026 вимкнено, доки сервер не ввімкне.
  final bool teacherParticipantTools;

  /// Розділи напряму з сервера: код напряму → [{id, kind: atlas_maps|library|quizzes, category?}].
  final Map<String, List<Map<String, dynamic>>> directionSections;

  /// Нічого не завантажено (немає мережі й кешу): поведінка як до bootstrap.
  static const empty = Bootstrap();

  factory Bootstrap.fromJson(Map<String, dynamic> j) {
    final home = (j['home'] as Map?) ?? const {};
    return Bootstrap(
      minVersion: {for (final e in ((j['min_version'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
      modules: Map<String, Object?>.from((j['modules'] as Map?) ?? const {}),
      tiles: [for (final t in (home['tiles'] as List?) ?? const []) (id: t['id'] as String, visible: t['visible'] as bool? ?? true, icon: t['icon'] as String?, roles: [for (final r in (t['roles'] as List?) ?? const []) '$r'])],
      blocks: [for (final b in (home['blocks'] as List?) ?? const []) (type: b['type'] as String, enabled: b['enabled'] as bool? ?? false, limit: (b['limit'] as num?)?.toInt() ?? 3)],
      banners: [for (final b in (home['banners'] as List?) ?? const []) if (b is Map) ?HomeBanner.parse(b)],
      emailLogin: ((j['auth'] as Map?)?['email_login']) == true,
      directionsEnabled: ((j['directions'] as Map?)?['enabled']) == true,
      teacherParticipantTools: ((j['teacher'] as Map?)?['participant_tools']) == true,
      onboarding: j['onboarding'] != false,
      languages: [for (final x in (j['languages'] as List?) ?? const []) (code: '${x['code']}', name: '${x['name']}')],
      directionSections: {
        for (final e in (((j['directions'] as Map?)?['sections']) as Map? ?? const {}).entries)
          '${e.key}': [for (final x in (e.value as List? ?? const [])) Map<String, dynamic>.from(x as Map)],
      },
    );
  }

  /// Стан модуля: 'on' | 'preview' | 'off'.
  String stateOf(String module) {
    final v = modules[module];
    if (v == 'preview') return 'preview';
    if (v == false) return 'off';
    if (v == true) return 'on';
    return const {'news', 'atlas2d', 'courses', 'alumni', 'five_elements', 'groups'}.contains(module) ? 'off' : 'on';
  }

  bool blockEnabled(String type) => blocks.any((b) => b.type == type && b.enabled);
  int blockLimit(String type) => blocks.where((b) => b.type == type).map((b) => b.limit).firstOrNull ?? 3;
}

/// Банер головного екрана: текст мовами (українська завжди є), стиль, куди веде натискання, для яких ролей.
class HomeBanner {
  const HomeBanner({required this.id, required this.style, required this.text, this.route, this.roles = const []});
  final String id;

  /// info | success | warning
  final String style;
  final Map<String, String> text;

  /// Ідентифікатор плитки, на яку веде натискання (наприклад `news`).
  final String? route;
  final List<String> roles;

  static HomeBanner? parse(Map b) {
    final text = {for (final e in ((b['text'] as Map?) ?? const {}).entries) if ('${e.value}'.trim().isNotEmpty) '${e.key}': '${e.value}'};
    if (text.isEmpty) return null;
    return HomeBanner(id: '${b['id']}', style: '${b['style'] ?? 'info'}', text: text, route: b['route'] as String?, roles: [for (final r in (b['roles'] as List?) ?? const []) '$r']);
  }

  /// Текст мовою інтерфейсу; немає такої — англійською, потім українською.
  String textFor(String lang) => text[lang] ?? text['uk'] ?? text.values.first;
}

final bootstrapProvider = FutureProvider<Bootstrap>((ref) async {
  try {
    return Bootstrap.fromJson(await ref.watch(apiProvider).getMap('/app/bootstrap'));
  } catch (_) {
    return Bootstrap.empty; // без bootstrap застосунок працює як раніше, а не зависає
  }
});

/// Ключ платформи для `min_version`.
final platformKeyProvider = Provider<String>((_) => kIsWeb ? 'web' : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'));

final appVersionProvider = FutureProvider<String>((_) async => (await PackageInfo.fromPlatform()).version);

/// true, якщо [current] старіша за [min] (формат x.y.z; зайве й нечислове ігнорується).
bool isOlder(String current, String min) {
  List<int> p(String v) => v.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  final a = p(current), b = p(min);
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}

/// Закриває застосунок екраном «Оновіть застосунок», якщо версія нижча за мінімальну з адмінки.
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(bootstrapProvider).asData?.value;
    final version = ref.watch(appVersionProvider).asData?.value;
    final min = b?.minVersion[ref.watch(platformKeyProvider)];
    if (b == null || version == null || min == null || !isOlder(version, min)) return child;
    final l = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('update-required'),
      backgroundColor: EecoColors.splash,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.system_update, size: 72, color: Colors.white),
              const SizedBox(height: 24),
              Text(l.updateRequiredTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(l.updateRequiredBody, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            ]),
          ),
        ),
      ),
    );
  }
}
