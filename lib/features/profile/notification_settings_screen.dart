import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';

class NotificationCategory {
  const NotificationCategory(this.code, this.enabled, this.required);
  final String code;
  final bool enabled;
  final bool required;
}

String notificationCategoryLabel(AppLocalizations l, String code) => switch (code) {
      'reminder' => l.catReminder,
      'announcement' => l.catAnnouncement,
      'news' => l.tileNews,
      'assignment' => l.catAssignment,
      'material_updated' => l.catMaterialUpdated,
      'material_new' => l.catMaterialNew,
      'marketing' => l.catMarketing,
      'new_device' => l.catNewDevice,
      'exam_result' => l.catExamResult,
      'certificate' => l.catCertificate,
      'schedule_change' => l.catScheduleChange,
      'seminar_cancelled' => l.catSeminarCancelled,
      'waitlist_promoted' => l.catWaitlistPromoted,
      'registration_confirmed' => l.catRegistrationConfirmed,
      'system' => l.catSystem,
      _ => code,
    };

List<NotificationCategory> _parse(List<Map<String, dynamic>> rows) =>
    rows.map((e) => NotificationCategory(e['category'] as String, e['enabled'] as bool, e['required'] as bool? ?? false)).toList();

/// Категорії та строки нагадувань (`7d`, `1d`); старий сервер строків не віддає.
typedef NotificationSettings = ({List<NotificationCategory> categories, Map<String, bool> reminders});

final notificationSettingsProvider = FutureProvider.autoDispose<NotificationSettings>((ref) async {
  final m = await ref.watch(apiProvider).getMap('/me/notification-settings');
  return (
    categories: _parse([for (final r in m['data'] as List) Map<String, dynamic>.from(r as Map)]),
    reminders: {for (final e in ((m['reminders'] as Map?) ?? const {}).entries) '${e.key}': e.value == true},
  );
});

/// Категорії сповіщень: необов'язкові вмикаються й вимикаються, обов'язкові показані як «завжди увімкнено».
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  /// Миттєва відповідь інтерфейсу до відповіді сервера; при помилці значення повертається.
  final Map<String, bool> _pending = {};

  Future<void> _toggle(String code, bool value) async {
    final l = AppLocalizations.of(context);
    setState(() => _pending[code] = value);
    try {
      await ref.read(apiProvider).putMap('/me/notification-settings', {'prefs': {code: value}});
      ref.invalidate(notificationSettingsProvider);
      await ref.read(notificationSettingsProvider.future);
    } on ApiException {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.retry)));
    } finally {
      if (mounted) setState(() => _pending.remove(code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(notificationSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationSettings)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(notificationSettingsProvider)),
        data: (s) => ListView(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Text(l.notificationSettingsNote, style: Theme.of(context).textTheme.bodySmall)),
          for (final c in s.categories) ...[
            c.required
                ? ListTile(
                    key: Key('notif:${c.code}'),
                    title: Text(notificationCategoryLabel(l, c.code)),
                    subtitle: Text(l.alwaysOn),
                    trailing: const Icon(Icons.lock_outline, size: 18),
                  )
                : SwitchListTile(
                    key: Key('notif:${c.code}'),
                    title: Text(notificationCategoryLabel(l, c.code)),
                    value: _pending[c.code] ?? c.enabled,
                    onChanged: (v) => _toggle(c.code, v),
                  ),
            if (c.code == 'reminder' && (_pending[c.code] ?? c.enabled))
              for (final t in s.reminders.entries)
                SwitchListTile(
                  key: Key('notif:reminder_${t.key}'),
                  contentPadding: const EdgeInsetsDirectional.only(start: 40, end: 24),
                  dense: true,
                  title: Text(t.key == '7d' ? l.remindWeek : l.remindDay),
                  value: _pending['reminder_${t.key}'] ?? t.value,
                  onChanged: (v) => _toggle('reminder_${t.key}', v),
                ),
          ],
        ]),
      ),
    );
  }
}
