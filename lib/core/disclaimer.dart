import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// Застереження про навчальний характер атласу й калькуляторів (M0-9).
Future<void> showDisclaimer(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.disclaimerTitle),
      content: Text(l.disclaimerText),
      actions: [FilledButton(key: const Key('disclaimer-accept'), onPressed: () => Navigator.of(c).pop(), child: Text(l.disclaimerAccept))],
    ),
  );
}

/// Показує застереження один раз; прийняття спільне для атласу й калькуляторів.
Future<void> disclaimerOnce(BuildContext context) async {
  const key = 'atlas_disclaimer_accepted';
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(key) == true || !context.mounted) return;
  await showDisclaimer(context);
  await prefs.setBool(key, true);
}
