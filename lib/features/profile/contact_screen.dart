import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Смена телефона (вход в приложение!) и e-mail: код на новое значение; телефон дополнительно одобряет администратор.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _phone = TextEditingController(), _email = TextEditingController();
  final _phoneCode = TextEditingController(),
      _emailCode = TextEditingController();
  bool _phoneSent = false, _emailSent = false, _busy = false;
  Map<String, dynamic>? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await ref.read(apiProvider).getMap('/me/contact');
      if (mounted) {
        setState(() => _status = s);
      }
    } on ApiException {
      // экран работает и без статуса
    }
  }

  String _error(ApiException e, AppLocalizations l) => switch (e.code) {
    'contact.unavailable' => l.contactUnavailable,
    'contact.code_invalid' => l.contactCodeWrong,
    'contact.too_many_requests' => l.contactTooMany,
    _ => l.contactInvalid,
  };

  Future<void> _run(Future<void> Function() f) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await f();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_error(e, l))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final api = ref.read(apiProvider);
    final messenger = ScaffoldMessenger.of(context);
    final pending = _status?['phone'] as Map?;
    return Scaffold(
      appBar: AppBar(title: Text(l.contactTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l.contactChangePhone,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (pending?['status'] == 'awaiting_approval')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l.contactPending(pending!['new_value'] as String),
                key: const Key('contact-pending'),
              ),
            ),
          if (pending?['status'] == 'rejected')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l.contactRejected,
                key: const Key('contact-rejected'),
              ),
            ),
          TextField(
            key: const Key('contact-phone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l.contactPhoneNew,
              hintText: l.phoneHint,
            ),
          ),
          if (_phoneSent)
            TextField(
              key: const Key('contact-phone-code'),
              controller: _phoneCode,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.contactCodeLabel),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('contact-phone-go'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                    if (!_phoneSent) {
                      await api.post('/me/contact/phone', {
                        'phone': _phone.text.trim(),
                      });
                      setState(() => _phoneSent = true);
                    } else {
                      await api.post('/me/contact/phone/confirm', {
                        'code': _phoneCode.text.trim(),
                      });
                      setState(() => _phoneSent = false);
                      _phone.clear();
                      _phoneCode.clear();
                      await _load();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l.contactPhoneAwaiting)),
                      );
                    }
                  }),
            child: Text(_phoneSent ? l.contactConfirm : l.sendCode),
          ),
          const Divider(height: 40),
          Text(
            l.contactAddEmail,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          TextField(
            key: const Key('contact-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l.contactEmailNew),
          ),
          if (_emailSent)
            TextField(
              key: const Key('contact-email-code'),
              controller: _emailCode,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.contactCodeLabel),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('contact-email-go'),
            onPressed: _busy
                ? null
                : () => _run(() async {
                    if (!_emailSent) {
                      await api.post('/me/contact/email', {
                        'email': _email.text.trim(),
                      });
                      setState(() => _emailSent = true);
                    } else {
                      await api.post('/me/contact/email/confirm', {
                        'code': _emailCode.text.trim(),
                      });
                      setState(() => _emailSent = false);
                      _email.clear();
                      _emailCode.clear();
                      await ref.read(sessionProvider.notifier).restore();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l.contactEmailSaved)),
                      );
                    }
                  }),
            child: Text(_emailSent ? l.contactConfirm : l.sendCode),
          ),
        ],
      ),
    );
  }
}
