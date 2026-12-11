import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/demo.dart';
import '../../core/session.dart';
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
      setState(() => _error = e.isNetwork ? l.networkError : (e.code == 'auth.invalid_code' ? l.invalidCode : e.message ?? e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
                if (kDemo) const Padding(padding: EdgeInsets.only(top: 8), child: Text('ДЕМО-збірка: вигадані дані. Введіть будь-який номер і будь-який код.', key: Key('demo-hint'), textAlign: TextAlign.center, style: TextStyle(color: Colors.amber))),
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
