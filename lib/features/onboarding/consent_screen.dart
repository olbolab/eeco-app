import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/consent.dart';
import '../../l10n/app_localizations.dart';

/// Екран згод при першому вході: умови й політика (обов'язково), аналітика й маркетингові сповіщення (окремо, типово вимкнено).
/// Остаточні тексти документів дає юрист; тут показуються наявні чернетки за посиланнями.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});
  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _terms = false, _analytics = false, _marketing = false, _busy = false, _failed = false;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref.read(consentProvider.notifier).accept(analytics: _analytics, marketing: _marketing);
    } on ApiException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: Text(l.consentTitle), automaticallyImplyLeading: false),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.consentIntro),
            const SizedBox(height: 8),
            ListTile(key: const Key('consent-privacy'), contentPadding: EdgeInsets.zero, leading: const Icon(Icons.privacy_tip_outlined), title: Text(l.aboutPrivacy), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/about/privacy')),
            ListTile(key: const Key('consent-terms-link'), contentPadding: EdgeInsets.zero, leading: const Icon(Icons.description_outlined), title: Text(l.aboutTerms), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/about/terms')),
            const Divider(),
            CheckboxListTile(key: const Key('consent-terms'), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, value: _terms, onChanged: (v) => setState(() => _terms = v ?? false), title: Text(l.consentTerms)),
            SwitchListTile(key: const Key('consent-analytics'), contentPadding: EdgeInsets.zero, value: _analytics, onChanged: (v) => setState(() => _analytics = v), title: Text(l.analyticsConsent), subtitle: Text(l.analyticsConsentSub)),
            SwitchListTile(key: const Key('consent-marketing'), contentPadding: EdgeInsets.zero, value: _marketing, onChanged: (v) => setState(() => _marketing = v), title: Text(l.consentMarketing), subtitle: Text(l.consentMarketingSub)),
            const SizedBox(height: 8),
            Text(l.consentChange, style: Theme.of(context).textTheme.bodySmall),
            if (_failed) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.networkError, key: const Key('consent-error'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
            const SizedBox(height: 16),
            FilledButton(key: const Key('consent-continue'), onPressed: _terms && !_busy ? _save : null, child: Text(l.consentContinue)),
          ]),
        ),
      ),
    );
  }
}
