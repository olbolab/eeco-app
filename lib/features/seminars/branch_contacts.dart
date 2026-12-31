import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../core/skeleton.dart';
import '../../l10n/app_localizations.dart';
import 'seminars.dart';

/// Контакти на місці: країна, місто, ім'я або організація й телефон. Сервер віддає лише філії, де контакт заданий.
class BranchContactEntry {
  const BranchContactEntry({required this.city, this.country, this.name, required this.contact});
  final String city;
  final String? country;
  final String? name;
  final BranchContact contact;
}

final branchContactsProvider = FutureProvider.autoDispose<List<BranchContactEntry>>((ref) async {
  final r = await ref.watch(apiProvider).getMap('/branch-contacts');
  return [
    for (final e in (r['data'] as List? ?? const []))
      if (e is Map && e['city'] is String && BranchContact.fromJson(e) != null)
        BranchContactEntry(city: e['city'] as String, country: e['country'] as String?, name: e['name'] as String?, contact: BranchContact.fromJson(e)!),
  ];
});

/// Телефон, на який можна натиснути, щоб подзвонити.
class CallButton extends ConsumerWidget {
  const CallButton(this.contact, {super.key});
  final BranchContact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
        onPressed: () => ref.read(urlOpenerProvider)(contact.callUri),
        icon: const Icon(Icons.call_outlined, size: 18),
        label: Text(contact.phone),
      );
}

/// «Контакти філій» у розділі «Про застосунок».
class BranchContactsScreen extends ConsumerWidget {
  const BranchContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(branchContactsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.branchContactsTitle)),
      body: async.when(
        loading: () => const SkeletonList(),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(branchContactsProvider)),
        data: (items) => items.isEmpty
            ? Center(child: Text(l.branchContactsEmpty, key: const Key('branch-contacts-empty')))
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final c in items)
                  Card(
                    key: Key('branch-contact:${c.city}'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text([c.city, c.country].whereType<String>().join(', '), style: Theme.of(context).textTheme.titleMedium),
                        if (c.name != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(c.name!)),
                        CallButton(c.contact),
                      ]),
                    ),
                  ),
              ]),
      ),
    );
  }
}
