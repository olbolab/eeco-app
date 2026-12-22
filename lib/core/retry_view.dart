import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'api.dart';

/// Помилка завантаження екрана: пояснення (немає мережі / запису немає / інша помилка) і кнопка «Повторити».
class RetryView extends StatelessWidget {
  const RetryView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = error;
    final gone = e is ApiException && e.status == 404;
    final text = gone ? l.itemGone : (e is ApiException && !e.isNetwork ? l.loadFailed : l.networkError);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(gone ? Icons.search_off : Icons.cloud_off_outlined, size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, key: const Key('retry-message'), textAlign: TextAlign.center),
          if (!gone) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(l.retry)),
          ],
        ]),
      ),
    );
  }
}
