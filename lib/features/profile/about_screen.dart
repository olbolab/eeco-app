import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bootstrap.dart' show appVersionProvider;
import '../../core/locale.dart';
import '../../core/mini_markdown.dart';
import '../../core/disclaimer.dart';
import '../../l10n/app_localizations.dart';
import '../pages/pages_screen.dart';

/// Поки юрист коледжу не затвердив тексти, під ними показується примітка. Змінити на true після затвердження.
const legalTextsReviewed = false;

/// Мови, для яких є юридичні тексти (assets/legal). Для решти мов показується англійська редакція.
const legalLanguages = ['uk', 'ru', 'en', 'bg', 'cs', 'pl'];

String legalAsset(String kind, String lang) => 'assets/legal/$kind-${legalLanguages.contains(lang) ? lang : 'en'}.md';

/// Текст береться з пакета застосунку, тому відкривається й без мережі.
final legalTextProvider = FutureProvider.autoDispose.family<String, String>((ref, kind) {
  final lang = ref.watch(localeProvider).languageCode;
  return rootBundle.loadString(legalAsset(kind, lang));
});

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final version = ref.watch(appVersionProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.aboutTitle)),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Column(children: [
            Text('EECO Academy', style: Theme.of(context).textTheme.headlineSmall),
            if (version != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.aboutVersion(version), key: const Key('about-version'))),
            Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.aboutProvider, textAlign: TextAlign.center)),
          ]),
        ),
        const Divider(),
        ListTile(key: const Key('about-branch-contacts'), leading: const Icon(Icons.call_outlined), title: Text(l.branchContactsTitle), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/about/branch-contacts')),
        ListTile(key: const Key('about-privacy'), leading: const Icon(Icons.privacy_tip_outlined), title: Text(l.aboutPrivacy), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/about/privacy')),
        ListTile(key: const Key('about-terms'), leading: const Icon(Icons.gavel_outlined), title: Text(l.aboutTerms), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/about/terms')),
        ListTile(key: const Key('about-disclaimer'), leading: const Icon(Icons.info_outline), title: Text(l.disclaimerTitle), onTap: () => showDisclaimer(context)),
        ListTile(key: const Key('about-licenses'), leading: const Icon(Icons.description_outlined), title: Text(l.aboutLicenses), trailing: const Icon(Icons.chevron_right), onTap: () => showLicensePage(context: context, applicationName: 'EECO Academy', applicationVersion: version)),
        // Сторінки, які адміністратор створив у розділі «Сторінки» й позначив «показувати в меню».
        for (final p in ref.watch(menuPagesProvider).asData?.value ?? const <({String slug, String title})>[])
          ListTile(key: Key('about-page:${p.slug}'), leading: const Icon(Icons.article_outlined), title: Text(p.title), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/pages/${p.slug}')),
      ]),
    );
  }
}

/// kind: `privacy` або `terms`.
class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key, required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(legalTextProvider(kind));
    return Scaffold(
      appBar: AppBar(title: Text(kind == 'terms' ? l.aboutTerms : l.aboutPrivacy)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.legalLoadFailed)),
        data: (text) => ListView(padding: const EdgeInsets.all(16), children: [
          if (!legalTextsReviewed)
            Container(
              key: const Key('legal-review-note'),
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outline), borderRadius: BorderRadius.circular(8)),
              child: Text(l.legalReviewNote),
            ),
          MiniMarkdown(text),
        ]),
      ),
    );
  }
}
