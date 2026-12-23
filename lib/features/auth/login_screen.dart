import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/bootstrap.dart';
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
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false, _busy = false, _byEmail = false;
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
    if (e.status == 422) return _byEmail ? l.emailInvalid : l.phoneInvalid;
    return e.code.startsWith('http_') ? l.networkError : (e.message ?? l.networkError);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.read(sessionProvider.notifier);
    // Перемикач каналу показуємо лише якщо e-mail увімкнено на сервері, і лише до відправки коду.
    final emailAllowed = ref.watch(bootstrapProvider).asData?.value.emailLogin ?? false;
    final byEmail = _byEmail && emailAllowed;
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
                if (byEmail)
                  TextField(
                    key: const Key('email'),
                    controller: _email,
                    enabled: !_codeSent,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(labelText: l.emailLabel, hintText: l.emailHint),
                  )
                else
                  TextField(
                    key: const Key('phone'),
                    controller: _phone,
                    enabled: !_codeSent,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l.phoneLabel, hintText: l.phoneHint),
                  ),
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  TextField(key: const Key('code'), controller: _code, keyboardType: TextInputType.number, maxLength: kOtpCodeLength, inputFormatters: [FilteringTextInputFormatter.digitsOnly], onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: byEmail ? l.codeEmailLabel : l.codeLabel)),
                ],
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('error'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('submit'),
                  onPressed: _busy || (_codeSent && _code.text.trim().length < kOtpCodeLength)
                      ? null
                      : () => _run(() async {
                            if (!_codeSent) {
                              if (byEmail) {
                                await s.requestEmailCode(_email.text.trim());
                              } else {
                                await s.requestCode(_phone.text.trim());
                              }
                              setState(() => _codeSent = true);
                            } else if (byEmail) {
                              await s.verifyEmail(_email.text.trim(), _code.text.trim());
                            } else {
                              await s.verify(_phone.text.trim(), _code.text.trim());
                            }
                          }),
                  child: Text(_codeSent ? l.confirm : l.sendCode),
                ),
                if (emailAllowed && !_codeSent)
                  TextButton(
                    key: const Key('switch-channel'),
                    onPressed: _busy ? null : () => setState(() { _byEmail = !_byEmail; _error = null; }),
                    child: Text(byEmail ? l.loginUsePhone : l.loginUseEmail),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
