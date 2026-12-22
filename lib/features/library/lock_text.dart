import '../../l10n/app_localizations.dart';
import '../seminars/seminar_filters.dart';

/// «Доступно з рівня 2 (Практик)»: рівні 1–3 мають ті самі назви, що й типи семінарів.
String levelLockText(AppLocalizations l, int level) {
  const types = {1: 'basic', 2: 'practitioner', 3: 'specialist'};
  final type = types[level];
  return type == null ? l.lockedLevel(level) : '${l.lockedLevel(level)} (${seminarTypeLabel(l, type)})';
}
