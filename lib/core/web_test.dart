import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'theme.dart';

/// Тексти лише для тестової веб-версії (iPhone, поки немає облікового запису Apple). У магазинних збірках не показуються,
/// тому не винесені в .arb: мови поза uk/ru/en отримують англійський текст.
String _t(BuildContext context, {required String uk, required String ru, required String en}) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'uk':
      return uk;
    case 'ru':
      return ru;
    default:
      return en;
  }
}

/// Постійна жовта смуга зверху: це тестова збірка в браузері, а не застосунок із магазину.
/// Показується лише коли збірка зроблена з `--dart-define=WEB_TEST=true`.
class WebTestBanner extends StatelessWidget {
  const WebTestBanner({super.key, required this.child, this.enabled = AppConfig.webTest});
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final text = _t(context,
        uk: 'Тестова веб-версія · без push і офлайн-режиму',
        ru: 'Тестовая веб-версия · без push и офлайн-режима',
        en: 'Test web version · no push or offline mode');
    return Column(children: [
      Material(
        key: const Key('web-test-banner'),
        color: EecoColors.yellow,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: EecoColors.ink, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
      // Верхній відступ уже «з'їла» смуга, тож екрани під нею не додають свій.
      Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child)),
    ]);
  }
}

/// Замість інтерактивного матеріалу (HTML у «закритому» WebView): у браузері такої ізоляції немає, тож не показуємо.
class WebTestUnsupported extends StatelessWidget {
  const WebTestUnsupported({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _t(context,
                uk: 'Інтерактивні матеріали доступні лише в застосунку.',
                ru: 'Интерактивные материалы доступны только в приложении.',
                en: 'Interactive materials are available in the app only.'),
            textAlign: TextAlign.center,
          ),
        ),
      );
}
