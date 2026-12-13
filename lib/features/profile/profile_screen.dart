import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final u = ref.watch(sessionProvider).user;
    final name = [u?['first_name'], u?['last_name']].whereType<String>().join(' ');
    final locale = ref.watch(localeProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile)),
      body: ListView(children: [
        ListTile(title: Text(name.isEmpty ? '—' : name), subtitle: Text((u?['phone'] as String?) ?? '')),
        ListTile(
          title: Text(l.language),
          trailing: DropdownButton<String>(
            value: locale,
            items: const [
              DropdownMenuItem(value: 'uk', child: Text('Українська')),
              DropdownMenuItem(value: 'ru', child: Text('Русский')),
              DropdownMenuItem(value: 'bg', child: Text('Български')),
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'cs', child: Text('Čeština')),
              DropdownMenuItem(value: 'pl', child: Text('Polski')),
            ],
            onChanged: (v) => v == null ? null : ref.read(localeProvider.notifier).set(v),
          ),
        ),
        ListTile(key: const Key('name-change'), leading: const Icon(Icons.badge_outlined), title: Text(l.nameChangeTitle), onTap: () => context.push('/name')),
        ListTile(key: const Key('contact'), leading: const Icon(Icons.alternate_email), title: Text(l.contactTitle), onTap: () => context.push('/contact')),
        ListTile(key: const Key('my-data'), leading: const Icon(Icons.privacy_tip_outlined), title: Text(l.myData), onTap: () => context.push('/my-data')),
        ListTile(key: const Key('logout'), leading: const Icon(Icons.logout), title: Text(l.logout), onTap: () => ref.read(sessionProvider.notifier).logout()),
      ]),
    );
  }
}
