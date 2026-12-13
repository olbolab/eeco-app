import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/demo.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Довжина коду з SMS: має збігатися з EECO_CODE_LENGTH на сервері (за замовчуванням 6).
const int kOtpCodeLength = 6;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false, _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() f) async {
    final l = AppLocalizations.of(context);
    setState(() { _busy = true; _error = null; });
    try {
      await f();
    } on ApiException catch (e) {
      setState(() => _error = _message(e, l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Людський текст замість технічного `http_422`: 422 на кроці коду = код хибний
  /// (у т.ч. неповний), на кроці номера = номер не схожий на телефон.
  String _message(ApiException e, AppLocalizations l) {
    if (e.isNetwork) return l.networkError;
    if (e.code == 'auth.invalid_code' || (e.status == 422 && _codeSent)) return l.invalidCode;
    if (e.status == 422) return l.phoneHint;
    return e.code.startsWith('http_') ? l.networkError : (e.message ?? l.networkError);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.read(sessionProvider.notifier);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('EECO', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 8),
                Text(l.loginTitle, textAlign: TextAlign.center),
                if (kDemo) const EecoNotice(margin: EdgeInsets.only(top: 8), textKey: Key('demo-hint'), text: 'ДЕМО-збірка: вигадані дані. Введіть будь-який номер і будь-який код.'),
                const SizedBox(height: 24),
                TextField(
                  key: const Key('phone'),
                  controller: _phone,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: l.phoneLabel, hintText: l.phoneHint),
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  TextField(key: const Key('code'), controller: _code, keyboardType: TextInputType.number, maxLength: kOtpCodeLength, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: InputDecoration(labelText: l.codeLabel)),
                ],
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('error'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('submit'),
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                            if (!_codeSent) {
                              await s.requestCode(_phone.text.trim());
                              setState(() => _codeSent = true);
                            } else {
                              await s.verify(_phone.text.trim(), _code.text.trim());
                            }
                          }),
                  child: Text(_codeSent ? l.confirm : l.sendCode),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
