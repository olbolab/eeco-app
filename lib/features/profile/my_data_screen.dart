import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Права на свои данные: копия данных (без кэширования на устройстве) и заявка на удаление.
class MyDataScreen extends ConsumerStatefulWidget {
  const MyDataScreen({super.key});

  @override
  ConsumerState<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends ConsumerState<MyDataScreen> {
  bool _pending = false, _busy = false;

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
        if (_pending)
          Text(l.myDataDeletePending, key: const Key('delete-pending'))
        else
          OutlinedButton.icon(key: const Key('delete-data'), onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline), label: Text(l.myDataDelete)),
      ]),
    );
  }
}
