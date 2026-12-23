import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import '../../core/api.dart';

/// Права на свои данные: копия данных (без кэширования на устройстве) и заявка на удаление.
class MyDataScreen extends ConsumerStatefulWidget {
  const MyDataScreen({super.key});

  @override
  ConsumerState<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends ConsumerState<MyDataScreen> {
  bool _pending = false, _busy = false;
  bool? _analytics;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ref.read(apiProvider).dio.get('/me/data-requests');
      final list = (r.data as List).cast<Map>();
      if (mounted) setState(() => _pending = list.any((e) => e['status'] == 'new'));
    } catch (_) {}
    try {
      final c = await ref.read(apiProvider).getMapFresh('/me/consents');
      if (mounted) setState(() => _analytics = c['analytics'] == true);
    } catch (_) {}
  }

  void _say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final r = await ref.read(apiProvider).dio.get('/me/data-export');
      await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(r.data)));
      if (mounted) _say(l.myDataCopied);
    } catch (_) {
      if (mounted) _say(l.retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _email() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final r = await ref.read(apiProvider).post('/me/data-export/email');
      if (mounted) _say(l.myDataEmailSent('${r['sent_to']}'));
    } on ApiException catch (e) {
      if (mounted) _say(e.code == 'export.no_email' ? l.myDataNoEmail : l.retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setAnalytics(bool v) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(apiProvider).putMap('/me/consents', {'analytics': v});
      if (mounted) setState(() => _analytics = v);
    } on ApiException {
      if (mounted) _say(l.retry);
    }
  }

  Future<void> _report() async {
    final l = AppLocalizations.of(context);
    final text = await showDialog<String>(context: context, builder: (_) => const _MistakeDialog());
    if (text == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post('/me/data-correction', {'note': text});
      if (mounted) _say(l.myDataMistakeSent);
    } on ApiException {
      if (mounted) _say(l.retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.myDataDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(key: const Key('confirm-delete'), onPressed: () => Navigator.pop(c, true), child: Text(l.myDataDelete)),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).post('/me/data-requests');
      if (mounted) {
        setState(() => _pending = true);
        _say(l.myDataDeleteSent);
      }
    } catch (_) {
      if (mounted) _say(l.retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.myData)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.myDataIntro),
        const SizedBox(height: 16),
        OutlinedButton.icon(key: const Key('copy-data'), onPressed: _busy ? null : _copy, icon: const Icon(Icons.copy), label: Text(l.myDataCopy)),
        const SizedBox(height: 12),
        OutlinedButton.icon(key: const Key('email-data'), onPressed: _busy ? null : _email, icon: const Icon(Icons.mail_outline), label: Text(l.myDataEmail)),
        const SizedBox(height: 12),
        if (_analytics != null)
          SwitchListTile(key: const Key('analytics-consent'), contentPadding: EdgeInsets.zero, value: _analytics!, onChanged: _setAnalytics, title: Text(l.analyticsConsent), subtitle: Text(l.analyticsConsentSub)),
        const SizedBox(height: 12),
        OutlinedButton.icon(key: const Key('report-mistake'), onPressed: _busy ? null : _report, icon: const Icon(Icons.report_gmailerrorred_outlined), label: Text(l.myDataMistake)),
        const SizedBox(height: 12),
        if (_pending)
          Text(l.myDataDeletePending, key: const Key('delete-pending'))
        else
          OutlinedButton.icon(key: const Key('delete-data'), onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline), label: Text(l.myDataDelete)),
      ]),
    );
  }
}

class _MistakeDialog extends StatefulWidget {
  const _MistakeDialog();
  @override
  State<_MistakeDialog> createState() => _MistakeDialogState();
}

class _MistakeDialogState extends State<_MistakeDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.myDataMistake),
      scrollable: true,
      content: TextField(
        key: const Key('mistake-text'),
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        decoration: InputDecoration(labelText: l.myDataMistakeHint, alignLabelWithHint: true),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('mistake-send'), onPressed: _text.text.trim().isEmpty ? null : () => Navigator.pop(context, _text.text.trim()), child: Text(l.myDataMistakeSend)),
      ],
    );
  }
}
