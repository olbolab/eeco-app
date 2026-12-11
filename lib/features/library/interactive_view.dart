import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Інтерактивний матеріал: самодостатня HTML-сторінка в «закритому» WebView.
/// Сервер уже вставив CSP (без мережі). Додатково: жодних JS-каналів до застосунку, жодних переходів
/// (у т.ч. на data:-адреси без CSP) — дозволено лише початкове завантаження та якорі всередині сторінки.
class InteractiveView extends StatefulWidget {
  const InteractiveView({super.key, required this.html});
  final String html;

  @override
  State<InteractiveView> createState() => _InteractiveViewState();
}

class _InteractiveViewState extends State<InteractiveView> {
  late final WebViewController _c;
  bool _loaded = false;

  /// Чи можна виконати перехід. Публічна для тесту: правило безпеки, а не деталь інтерфейсу.
  static bool allow(String url, {required bool loaded}) => !loaded ? true : url.startsWith('about:blank#');

  @override
  void initState() {
    super.initState();
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (r) => allow(r.url, loaded: _loaded) ? NavigationDecision.navigate : NavigationDecision.prevent,
        onPageFinished: (_) => _loaded = true,
      ))
      ..loadHtmlString(widget.html);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}

@visibleForTesting
bool interactiveNavigationAllowed(String url, {required bool loaded}) => _InteractiveViewState.allow(url, loaded: loaded);
