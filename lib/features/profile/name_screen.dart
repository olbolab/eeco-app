import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Заявка на виправлення імені: ім'я друкується в сертифікатах, тому змінює його адміністратор після перевірки.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _first = TextEditingController(), _last = TextEditingController();
  bool _busy = false;
  Map<String, dynamic>? _request;

  @override
  void initState() {
    super.initState();
    final u = ref.read(sessionProvider).user;
    _first.text = (u?['first_name'] as String?) ?? '';
    _last.text = (u?['last_name'] as String?) ?? '';
    _load();
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final s = await ref.read(apiProvider).getMap('/me/name');
      if (mounted) setState(() => _request = s['request'] as Map<String, dynamic>?);
    } on ApiException {
      // екран працює і без статусу
    }
  }

  String _error(ApiException e, AppLocalizations l) => switch (e.code) {
    'name.same' => l.nameSame,
    'contact.too_many_requests' => l.contactTooMany,
    _ => l.contactInvalid,
  };

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post('/me/name', {
        'first_name': _first.text.trim(),
        'last_name': _last.text.trim(),
      });
      await _load();
      messenger.showSnackBar(SnackBar(content: Text(l.nameSent)));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.isNetwork ? l.networkError : _error(e, l))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = _request?['status'];
    final requested = [_request?['first_name'], _request?['last_name']].whereType<String>().join(' ');
    return Scaffold(
      appBar: AppBar(title: Text(l.nameChangeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.nameHint),
          if (status == 'awaiting_approval')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(l.namePending(requested), key: const Key('name-pending')),
            ),
          if (status == 'rejected')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                [l.nameRejected, if (_request?['note'] case final String n when n.isNotEmpty) n].join('\n'),
                key: const Key('name-rejected'),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('name-first'),
            controller: _first,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.nameFirstLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('name-last'),
            controller: _last,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.nameLastLabel),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('name-send'),
            onPressed: _busy ? null : _send,
            child: Text(l.nameSend),
          ),
        ],
      ),
    );
  }
}
