import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Коротке повідомлення, що дію збережено й вона піде, коли з'явиться мережа.
void showQueued(BuildContext context) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).queueSaved)));
