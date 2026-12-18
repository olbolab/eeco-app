import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap.dart';
import '../../l10n/app_localizations.dart';

/// Розділи напряму «остеопатія», якщо сервер ще не віддав їх у bootstrap (немає мережі й кешу).
const kDefaultOsteoSections = <Map<String, dynamic>>[
  {'id': 'atlas', 'kind': 'atlas_maps'},
  {'id': 'techniques', 'kind': 'library', 'category': 'osteo_techniques'},
  {'id': 'diagnostics', 'kind': 'library', 'category': 'osteo_diagnostics'},
  {'id': 'algorithms', 'kind': 'library', 'category': 'osteo_algorithms'},
  {'id': 'indications', 'kind': 'library', 'category': 'osteo_indications'},
  {'id': 'study', 'kind': 'library', 'category': 'osteo_study'},
  {'id': 'tests', 'kind': 'quizzes'},
];

/// Головна сторінка напряму «остеопатія»: атлас, техніки, діагностика, алгоритми, показання, матеріали, тести.
/// Склад і порядок розділів задає сервер; наповнення (матеріали, тести, карти) вносить колледж.
class OsteopathyScreen extends ConsumerWidget {
  const OsteopathyScreen({super.key});

  static (String, IconData) _meta(AppLocalizations l, String id) => switch (id) {
        'atlas' => (l.osteoAtlas, Icons.accessibility_new),
        'techniques' => (l.osteoTechniques, Icons.pan_tool_alt_outlined),
        'diagnostics' => (l.osteoDiagnostics, Icons.fact_check_outlined),
        'algorithms' => (l.osteoAlgorithms, Icons.account_tree_outlined),
        'indications' => (l.osteoIndications, Icons.rule),
        'study' => (l.osteoStudy, Icons.menu_book),
        'tests' => (l.osteoTests, Icons.quiz_outlined),
        _ => (id, Icons.folder_open),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final boot = ref.watch(bootstrapProvider).asData?.value ?? Bootstrap.empty;
    final sections = boot.directionSections['osteopathy'] ?? kDefaultOsteoSections;
    return Scaffold(
      appBar: AppBar(title: Text(l.dirOsteopathy)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final s in sections)
          Builder(builder: (context) {
            final (title, icon) = _meta(l, '${s['id']}');
            return Card(
              child: ListTile(
                key: Key('osteo:${s['id']}'),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: const BorderRadius.all(Radius.circular(12))),
                  child: Icon(icon, color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => switch (s['kind']) {
                  'atlas_maps' => context.push('/atlas/maps'),
                  'quizzes' => context.push('/quizzes'),
                  'library' when s['category'] is String => context.push('/osteopathy/library/${s['category']}', extra: title),
                  _ => null,
                },
              ),
            );
          }),
      ]),
    );
  }
}
