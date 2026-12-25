import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/app_lock.dart';
import '../../core/avatar.dart';
import '../../core/bootstrap.dart';
import '../../core/config.dart';
import '../../core/file_pick.dart';
import '../../core/photo_crop.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../study/study_screen.dart' show fmtHours, studyProvider;
import '../../core/theme_mode.dart';
import '../../l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Після зміни мови сервер одразу дізнається про неї (запит несе заголовок мови), не чекаючи наступного екрана.
  Future<void> _setLanguage(WidgetRef ref, String code) async {
    final api = ref.read(apiProvider);
    await ref.read(localeProvider.notifier).set(code);
    try {
      await api.getMapFresh('/me');
    } on ApiException {
      // немає мережі — мову передасть наступний запит
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final u = ref.watch(sessionProvider).user;
    final name = [u?['first_name'], u?['last_name']].whereType<String>().join(' ');
    final locale = ref.watch(localeProvider).languageCode;
    final languages = <String, String>{
      for (final e in const {'uk': 'Українська', 'ru': 'Русский', 'bg': 'Български', 'en': 'English', 'cs': 'Čeština', 'pl': 'Polski'}.entries)
        // мови без перевіреного перекладу не пропонуємо (лишається вибрана раніше)
        if (!AppConfig.hiddenLocales.contains(e.key) || e.key == locale) e.key: e.value,
      // додані в адмінці без випуску застосунку
      for (final x in ref.watch(bootstrapProvider).asData?.value.languages ?? const []) x.code: x.name,
    };
    final study = ref.watch(studyProvider).asData?.value;
    final rawLevel = (study?['level'] as int?) ?? 0;
    final level = rawLevel > 0 ? ((study?['level_display'] as int?) ?? rawLevel) : 0; // рівень 0 не показуємо
    final hours = (study?['card'] as Map?)?['hours'] as Map?;
    final percent = (hours?['percent'] as num?)?.toDouble();
    final normTotal = ((study?['program'] as Map?)?['norms'] as Map?)?['total'] as num?;
    final done = hours?['total_done'] as num?;
    final scheme = Theme.of(context).colorScheme;
    // Плашка рівня й картка годин лише за справжніми даними: немає рівня або норми години — не показуємо.
    final showLevel = level > 0;
    Widget group(List<Widget> rows) => Card(margin: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: Column(children: rows));
    Widget item(Key key, IconData icon, String title, VoidCallback onTap) => ListTile(
          key: key,
          leading: _IconPlaque(icon),
          title: Text(title),
          onTap: onTap,
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile), centerTitle: true),
      body: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
        // Блок з іменем на світло-зеленому тлі: кільце аватара зелене, рівень у жовтій плашці.
        Container(
          color: scheme.secondaryContainer,
          margin: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            key: const Key('profile-photo'),
            onTap: () => _photo(context, ref, u?['photo_url'] != null),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: EecoColors.green, width: 3)),
                  child: UserAvatar(name: name, url: u?['photo_url'] as String?, radius: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name.isEmpty ? '—' : name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    Text((u?['phone'] as String?) ?? '', style: Theme.of(context).textTheme.bodyMedium),
                    if (showLevel) ...[
                      const SizedBox(height: 6),
                      Container(
                        key: const Key('profile-level'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: EecoColors.yellow, borderRadius: BorderRadius.circular(14)),
                        child: Text(l.studyLevel(level), style: const TextStyle(color: EecoColors.ink, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ]),
                ),
                Icon(Icons.photo_camera_outlined, color: scheme.onSecondaryContainer),
              ]),
            ),
          ),
        ),
        if (percent != null && done != null && normTotal != null)
          Card(
            key: const Key('profile-hours'),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Flexible(child: Text(l.studyProgress, style: const TextStyle(fontWeight: FontWeight.w700))),
                  const SizedBox(width: 8),
                  Text(l.studyHoursOf(fmtHours(done), fmtHours(normTotal))),
                ]),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: (percent / 100).clamp(0.0, 1.0), minHeight: 8, borderRadius: BorderRadius.circular(4)),
              ]),
            ),
          ),
        group([
          _ChoiceTile<String>(
            title: l.language,
            value: languages.containsKey(locale) ? locale : null,
            options: languages,
            onChanged: (v) => _setLanguage(ref, v),
          ),
          _ChoiceTile<ThemeMode>(
            key: const Key('theme-mode'),
            title: l.themeTitle,
            value: ref.watch(themeModeProvider),
            options: {ThemeMode.system: l.themeSystem, ThemeMode.light: l.themeLight, ThemeMode.dark: l.themeDark},
            onChanged: (v) => ref.read(themeModeProvider.notifier).set(v),
          ),
        ]),
        group([
          item(const Key('name-change'), Icons.badge_outlined, l.nameChangeTitle, () => context.push('/name')),
          item(const Key('contact'), Icons.alternate_email, l.contactTitle, () => context.push('/contact')),
          item(const Key('notification-settings'), Icons.notifications_outlined, l.notificationSettings, () => context.push('/settings/notifications')),
          item(const Key('devices'), Icons.devices_outlined, l.devicesTitle, () => context.push('/devices')),
          item(const Key('my-data'), Icons.privacy_tip_outlined, l.myData, () => context.push('/my-data')),
          if (ref.watch(biometricAvailableProvider).asData?.value ?? false)
            SwitchListTile(
              key: const Key('biometric-lock'),
              secondary: const _IconPlaque(Icons.fingerprint),
              title: Text(l.biometricLockTitle),
              subtitle: Text(l.biometricLockNote),
              value: ref.watch(biometricLockSettingProvider),
              onChanged: (v) async {
                // включение подтверждается биометрией, чтобы не включить блокировку, которую потом нельзя снять
                if (v && !await ref.read(biometricAuthProvider).authenticate(l.lockReason)) return;
                await ref.read(biometricLockSettingProvider.notifier).set(v);
              },
            ),
          if (ref.watch(bootstrapProvider).asData?.value.stateOf('groups') != 'off')
            item(const Key('my-groups'), Icons.groups_outlined, l.groupsTitle, () => context.push('/groups')),
          item(const Key('about'), Icons.info_outline, l.aboutTitle, () => context.push('/about')),
          item(const Key('logout'), Icons.logout, l.logout, () => ref.read(sessionProvider.notifier).logout()),
        ]),
      ]),
    );
  }

  /// Фото добавляет сам пользователь; его видят только преподаватели семинаров, на которые он записан.
  Future<void> _photo(BuildContext context, WidgetRef ref, bool has) async {
    final l = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(l.profilePhotoHint)),
          ListTile(key: const Key('photo-pick'), leading: const Icon(Icons.photo_library_outlined), title: Text(has ? l.profilePhotoChange : l.profilePhotoAdd), onTap: () => Navigator.pop(ctx, 'pick')),
          if (has) ListTile(key: const Key('photo-remove'), leading: const Icon(Icons.delete_outline), title: Text(l.profilePhotoRemove), onTap: () => Navigator.pop(ctx, 'remove')),
        ]),
      ),
    );
    if (action == null || !context.mounted) return;
    String? msg;
    try {
      if (action == 'remove') {
        await ref.read(apiProvider).delete('/me/photo');
      } else {
        final picked = await ref.read(filePickProvider)(const ['jpg', 'jpeg', 'png']);
        if (picked == null || !context.mounted) return;
        final file = await ref.read(photoCropProvider)(context, picked);
        if (file == null) return;
        await ref.read(apiProvider).postFile('/me/photo', field: 'photo', filename: file.name, bytes: file.bytes);
        msg = l.profilePhotoSaved;
      }
      await ref.read(sessionProvider.notifier).restore();
    } on ApiException {
      msg = l.profilePhotoFailed;
    }
    if (msg != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

/// Значок пункту меню на світло-зеленій підкладці (брендбук: салатовий + основний колір факультету).
class _IconPlaque extends StatelessWidget {
  const _IconPlaque(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, size: 22, color: scheme.primary),
    );
  }
}

/// Рядок налаштування з випадним списком. З великим системним шрифтом список переїжджає під назву.
class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({super.key, required this.title, required this.value, required this.options, required this.onChanged});
  final String title;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final list = DropdownButton<T>(
      value: value,
      isExpanded: large,
      items: [for (final e in options.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))],
      onChanged: (v) => v == null ? null : onChanged(v),
    );
    return ListTile(title: Text(title), subtitle: large ? list : null, trailing: large ? null : list);
  }
}
