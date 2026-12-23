import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/retry_view.dart';
import '../../core/api.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';

/// Мережа випускників (етап 3, модуль `alumni`, типово вимкнений в адмінці).
/// Дані профілів і контактів не кешуються на пристрої: усі запити без кешу.

String alumniError(Object e, AppLocalizations l) {
  if (e is! ApiException) return l.alumniErrGeneric;
  return switch (e.code) {
    'alumni.contact_in_text' => l.alumniErrContactInText,
    'alumni.content_rejected' => l.alumniErrRejected,
    'alumni.consent_required' => l.alumniErrConsent,
    'alumni.request_exists' => l.alumniErrExists,
    'alumni.request_declined_recently' => l.alumniErrDeclinedRecently,
    'alumni.too_many_requests' => l.alumniErrTooMany,
    'alumni.not_eligible' => l.alumniErrNotEligible,
    'alumni.contact_closed' => l.alumniContactClosed,
    _ => l.alumniErrGeneric,
  };
}

String _place(Map<String, dynamic> p) => [p['city'], p['country']].whereType<String>().where((s) => s.isNotEmpty).join(', ');

String _statusText(String status, AppLocalizations l) => switch (status) {
      'approved' => l.alumniStatusApproved,
      'rejected' => l.alumniStatusRejected,
      'hidden' => l.alumniStatusHidden,
      'suspended' => l.alumniStatusSuspended,
      _ => l.alumniStatusPending,
    };

void _snack(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<bool> _confirm(BuildContext context, String text, {Key? key}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(ctx).cancel)),
          FilledButton(key: key, onPressed: () => Navigator.pop(ctx, true), child: Text(AppLocalizations.of(ctx).confirm)),
        ],
      ),
    ) ??
    false;

/// Каталог: пошук за ім'ям/заголовком, містом і країною.
class AlumniScreen extends ConsumerStatefulWidget {
  const AlumniScreen({super.key});

  @override
  ConsumerState<AlumniScreen> createState() => _AlumniScreenState();
}

class _AlumniScreenState extends ConsumerState<AlumniScreen> {
  final _q = TextEditingController(), _city = TextEditingController(), _country = TextEditingController();
  Map<String, dynamic>? _me;
  List<Map<String, dynamic>> _items = [];
  int? _next;
  bool _loading = true, _failed = false, _moreFailed = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _q.dispose();
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  String get _lang => ref.read(localeProvider).languageCode;

  Future<void> _boot() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final me = await ref.read(apiProvider).getMapFresh('/alumni/me?lang=$_lang');
      _me = me;
      if (me['eligible'] == true) {
        await _search();
      }
    } on ApiException catch (e) {
      _failed = true;
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  Uri _uri([int? cursor]) => Uri(path: '/alumni', queryParameters: {
        'lang': _lang,
        if (_q.text.trim().isNotEmpty) 'q': _q.text.trim(),
        if (_city.text.trim().isNotEmpty) 'city': _city.text.trim(),
        if (_country.text.trim().length == 2) 'country': _country.text.trim(),
        if (cursor != null) 'cursor': '$cursor',
      });

  Future<void> _search() async {
    try {
      final res = await ref.read(apiProvider).getMapFresh(_uri().toString());
      _items = [for (final e in res['data'] as List) Map<String, dynamic>.from(e as Map)];
      _next = res['next_cursor'] as int?;
      _failed = false;
    } on ApiException catch (e) {
      _failed = true;
      _error = e;
    }
    if (mounted) setState(() {});
  }

  Future<void> _more() async {
    final n = _next;
    if (n == null) return;
    try {
      final res = await ref.read(apiProvider).getMapFresh(_uri(n).toString());
      _items = [..._items, for (final e in res['data'] as List) Map<String, dynamic>.from(e as Map)];
      _next = res['next_cursor'] as int?;
      _moreFailed = false;
    } on ApiException {
      _moreFailed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final eligible = _me?['eligible'] == true;
    return Scaffold(
      appBar: AppBar(title: Text(l.alumniTitle), actions: [
        IconButton(key: const Key('alumni-requests'), tooltip: l.alumniRequestsTitle, icon: const Icon(Icons.mail_outline), onPressed: () => context.push('/alumni/requests')),
        IconButton(key: const Key('alumni-me'), tooltip: l.alumniMyProfile, icon: const Icon(Icons.person_outline), onPressed: () => context.push('/alumni/me').then((_) => _boot())),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_me == null || (_failed && _items.isEmpty && !eligible))
              ? RetryView(error: _error!, onRetry: _boot)
              : !eligible
                  ? Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.alumniNotEligible, key: const Key('alumni-not-eligible'), textAlign: TextAlign.center)))
                  : ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Column(children: [
                          TextField(key: const Key('alumni-q'), controller: _q, textInputAction: TextInputAction.search, onSubmitted: (_) => _search(), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.alumniSearchHint)),
                          Row(children: [
                            Expanded(child: TextField(key: const Key('alumni-city'), controller: _city, onSubmitted: (_) => _search(), decoration: InputDecoration(hintText: l.alumniCityHint))),
                            const SizedBox(width: 12),
                            Expanded(child: TextField(key: const Key('alumni-country'), controller: _country, maxLength: 2, textCapitalization: TextCapitalization.characters, onSubmitted: (_) => _search(), decoration: InputDecoration(hintText: l.alumniCountryHint, counterText: ''))),
                            IconButton(key: const Key('alumni-search'), icon: const Icon(Icons.search), onPressed: _search),
                          ]),
                        ]),
                      ),
                      if (_items.isEmpty) Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(_failed ? l.alumniErrGeneric : l.alumniEmpty, key: const Key('alumni-empty')))),
                      for (final p in _items)
                        Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: ListTile(
                            key: Key('alumni:${p['id']}'),
                            title: Text('${p['name']}'),
                            subtitle: Text([p['headline'], _place(p)].where((s) => s != null && '$s'.isNotEmpty).join('\n')),
                            isThreeLine: _place(p).isNotEmpty,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/alumni/${p['id']}'),
                          ),
                        ),
                      if (_next != null)
                        Padding(padding: const EdgeInsets.all(16), child: Center(child: OutlinedButton(key: const Key('alumni-more'), onPressed: _more, child: Text(_moreFailed ? l.retry : l.newsMore)))),
                    ]),
    );
  }
}

/// Картка фахівця: опис, звернення, скарга, блокування. Контакти видно лише після згоди власника.
class AlumniDetailScreen extends ConsumerStatefulWidget {
  const AlumniDetailScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<AlumniDetailScreen> createState() => _AlumniDetailScreenState();
}

class _AlumniDetailScreenState extends ConsumerState<AlumniDetailScreen> {
  Map<String, dynamic>? _p;
  bool _gone = false, _failed = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await ref.read(apiProvider).getMapFresh('/alumni/${widget.id}?lang=${ref.read(localeProvider).languageCode}');
      if (mounted) setState(() => _p = p);
    } on ApiException catch (e) {
      _error = e;
      if (mounted) setState(() => e.status == 404 ? _gone = true : _failed = true);
    }
  }

  Future<void> _request() async {
    final l = AppLocalizations.of(context);
    final ctl = TextEditingController();
    final msg = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.alumniRequestContact),
        content: TextField(key: const Key('alumni-request-message'), controller: ctl, maxLength: 500, maxLines: 4, decoration: InputDecoration(hintText: l.alumniRequestMessage)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(key: const Key('alumni-request-send'), onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: Text(l.alumniSend)),
        ],
      ),
    );
    if (msg == null || msg.length < 3 || !mounted) return;
    try {
      await ref.read(apiProvider).post('/alumni/${widget.id}/requests', {'message': msg});
      if (!mounted) return;
      _snack(context, l.alumniRequestSent);
      await _load();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  Future<void> _report() async {
    final l = AppLocalizations.of(context);
    final reasons = {'spam': l.alumniReasonSpam, 'offensive': l.alumniReasonOffensive, 'fake': l.alumniReasonFake, 'privacy': l.alumniReasonPrivacy, 'other': l.alumniReasonOther};
    var reason = 'spam';
    final details = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.alumniReport),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButton<String>(
              key: const Key('alumni-report-reason'),
              isExpanded: true,
              value: reason,
              items: [for (final e in reasons.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => set(() => reason = v ?? reason),
            ),
            TextField(key: const Key('alumni-report-details'), controller: details, maxLength: 500, maxLines: 3, decoration: InputDecoration(hintText: l.alumniReportDetails)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(key: const Key('alumni-report-send'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.alumniSend)),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(apiProvider).post('/alumni/${widget.id}/report', {'reason': reason, if (details.text.trim().isNotEmpty) 'details': details.text.trim()});
      if (mounted) _snack(context, l.alumniReportSent);
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  Future<void> _block() async {
    final l = AppLocalizations.of(context);
    if (!await _confirm(context, l.alumniBlockConfirm, key: const Key('alumni-block-confirm')) || !mounted) return;
    try {
      await ref.read(apiProvider).put('/alumni/blocks/${widget.id}', <String, dynamic>{});
      if (!mounted) return;
      _snack(context, l.alumniBlocked);
      context.pop();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _p;
    return Scaffold(
      appBar: AppBar(title: Text(l.alumniTitle), actions: [
        if (p != null)
          PopupMenuButton<String>(
            key: const Key('alumni-menu'),
            onSelected: (v) => v == 'report' ? _report() : _block(),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'report', key: const Key('alumni-menu-report'), child: Text(l.alumniReport)),
              PopupMenuItem(value: 'block', key: const Key('alumni-menu-block'), child: Text(l.alumniBlock)),
            ],
          ),
      ]),
      body: _gone
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.itemGone, key: const Key('alumni-gone'), textAlign: TextAlign.center)))
          : _failed
              ? RetryView(error: _error!, onRetry: _load)
              : p == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      Text('${p['name']}', key: const Key('alumni-name'), style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text('${p['headline']}', style: Theme.of(context).textTheme.titleMedium),
                      if (_place(p).isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_place(p))),
                      if ((p['programs'] as List).isNotEmpty)
                        Padding(padding: const EdgeInsets.only(top: 12), child: Wrap(spacing: 8, children: [for (final x in p['programs'] as List) Chip(label: Text('${(x as Map)['name']}'))])),
                      if (p['bio'] != null && '${p['bio']}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Text('${p['bio']}')),
                      const Divider(height: 40),
                      _contactSection(l, p),
                    ]),
    );
  }

  Widget _contactSection(AppLocalizations l, Map<String, dynamic> p) {
    final contact = p['contact'] as Map?;
    if (contact != null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, key: const Key('alumni-contact'), children: [
        Text(l.alumniContactShown, style: Theme.of(context).textTheme.titleSmall),
        if (contact['email'] != null) SelectableText('${contact['email']}'),
        if (contact['phone'] != null) SelectableText('${contact['phone']}'),
      ]);
    }
    return switch (p['request_status']) {
      'pending' => Text(l.alumniRequestPending, key: const Key('alumni-pending')),
      'declined' => Text(l.alumniRequestDeclined, key: const Key('alumni-declined')),
      _ => p['contact_available'] == true
          ? FilledButton.icon(key: const Key('alumni-request'), icon: const Icon(Icons.mail_outline), onPressed: _request, label: Text(l.alumniRequestContact))
          : Text(l.alumniContactClosed, key: const Key('alumni-closed')),
    };
  }
}

/// Власний профіль: поля, видимість, згода, статус модерації, відкликання згоди.
class AlumniProfileScreen extends ConsumerStatefulWidget {
  const AlumniProfileScreen({super.key});

  @override
  ConsumerState<AlumniProfileScreen> createState() => _AlumniProfileScreenState();
}

class _AlumniProfileScreenState extends ConsumerState<AlumniProfileScreen> {
  final _headline = TextEditingController(), _bio = TextEditingController(), _city = TextEditingController(), _country = TextEditingController(), _email = TextEditingController(), _phone = TextEditingController();
  Map<String, dynamic>? _me;
  bool _listed = true, _contact = false, _consent = false, _busy = false, _failed = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_headline, _bio, _city, _country, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final me = await ref.read(apiProvider).getMapFresh('/alumni/me?lang=${ref.read(localeProvider).languageCode}');
      if (!mounted) return;
      final p = me['profile'] as Map?;
      setState(() {
        _me = me;
        _failed = false;
        if (p != null) {
          _headline.text = '${p['headline'] ?? ''}';
          _bio.text = '${p['bio'] ?? ''}';
          _city.text = '${p['city'] ?? ''}';
          _country.text = '${p['country'] ?? ''}';
          _email.text = '${p['contact_email'] ?? ''}';
          _phone.text = '${p['contact_phone'] ?? ''}';
          _listed = p['listed'] == true;
          _contact = p['contact_mode'] == 'on_request';
          _consent = p['consent_current'] == true;
        }
      });
    } on ApiException catch (e) {
      _error = e;
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final p = _me?['profile'] as Map?;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).putMap('/alumni/me', {
        'headline': _headline.text.trim(),
        'bio': _bio.text.trim(),
        'city': _city.text.trim(),
        if (_country.text.trim().length == 2) 'country': _country.text.trim(),
        'program_ids': p?['program_ids'] ?? <int>[],
        'listed': _listed,
        'contact_mode': _contact ? 'on_request' : 'none',
        if (_contact && _email.text.trim().isNotEmpty) 'contact_email': _email.text.trim(),
        if (_contact && _phone.text.trim().isNotEmpty) 'contact_phone': _phone.text.trim(),
        'consent': _consent,
      });
      if (!mounted) return;
      _snack(context, l.alumniSaved);
      await _load();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _withdraw() async {
    final l = AppLocalizations.of(context);
    if (!await _confirm(context, l.alumniWithdrawConfirm, key: const Key('alumni-withdraw-confirm')) || !mounted) return;
    try {
      await ref.read(apiProvider).delete('/alumni/me');
      if (!mounted) return;
      _snack(context, l.alumniWithdrawn);
      context.pop();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final me = _me;
    final p = me?['profile'] as Map?;
    return Scaffold(
      appBar: AppBar(title: Text(l.alumniMyProfile)),
      body: _failed
          ? RetryView(error: _error!, onRetry: _load)
          : me == null
              ? const Center(child: CircularProgressIndicator())
              : me['eligible'] != true
                  ? Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.alumniNotEligible, textAlign: TextAlign.center)))
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      if (p != null)
                        Card(child: ListTile(key: const Key('alumni-status'), leading: const Icon(Icons.verified_user_outlined), title: Text(_statusText('${p['status']}', l)), subtitle: (p['status_note'] as String?)?.isNotEmpty == true ? Text('${p['status_note']}') : null)),
                      TextField(key: const Key('alumni-headline'), controller: _headline, maxLength: 120, decoration: InputDecoration(labelText: l.alumniHeadline)),
                      TextField(key: const Key('alumni-bio'), controller: _bio, maxLength: 1500, maxLines: 5, decoration: InputDecoration(labelText: l.alumniBio)),
                      Row(children: [
                        Expanded(child: TextField(key: const Key('alumni-profile-city'), controller: _city, decoration: InputDecoration(labelText: l.alumniCityHint))),
                        const SizedBox(width: 12),
                        Expanded(child: TextField(key: const Key('alumni-profile-country'), controller: _country, maxLength: 2, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: l.alumniCountryHint, counterText: ''))),
                      ]),
                      SwitchListTile(key: const Key('alumni-listed'), contentPadding: EdgeInsets.zero, title: Text(l.alumniListed), value: _listed, onChanged: (v) => setState(() => _listed = v)),
                      SwitchListTile(key: const Key('alumni-contact-mode'), contentPadding: EdgeInsets.zero, title: Text(l.alumniContactMode), subtitle: Text(l.alumniContactHelp), value: _contact, onChanged: (v) => setState(() => _contact = v)),
                      if (_contact) ...[
                        TextField(key: const Key('alumni-contact-email'), controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.alumniContactEmail)),
                        TextField(key: const Key('alumni-contact-phone'), controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.alumniContactPhone)),
                      ],
                      const SizedBox(height: 8),
                      CheckboxListTile(key: const Key('alumni-consent'), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: Text(l.alumniConsent), value: _consent, onChanged: (v) => setState(() => _consent = v ?? false)),
                      if (me['consent_needs_legal_review'] == true) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.alumniLegalReview, key: const Key('alumni-legal-review'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
                      FilledButton(key: const Key('alumni-save'), onPressed: _busy || _headline.text.trim().length < 3 || (p == null && !_consent) ? null : _save, child: Text(p == null ? l.alumniCreateProfile : l.save)),
                      const Divider(height: 32),
                      ListTile(key: const Key('alumni-blocks'), contentPadding: EdgeInsets.zero, leading: const Icon(Icons.block), title: Text(l.alumniBlocksTitle), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/alumni/blocks')),
                      if (p != null) TextButton.icon(key: const Key('alumni-withdraw'), icon: const Icon(Icons.delete_outline), onPressed: _withdraw, label: Text(l.alumniWithdraw)),
                    ]),
    );
  }
}

/// Звернення: вхідні (прийняти / відхилити) і надіслані (контакт після згоди).
class AlumniRequestsScreen extends ConsumerStatefulWidget {
  const AlumniRequestsScreen({super.key});

  @override
  ConsumerState<AlumniRequestsScreen> createState() => _AlumniRequestsScreenState();
}

class _AlumniRequestsScreenState extends ConsumerState<AlumniRequestsScreen> {
  Map<String, dynamic>? _res;
  bool _failed = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ref.read(apiProvider).getMapFresh('/alumni/requests');
      if (mounted) setState(() => _res = r);
    } on ApiException catch (e) {
      _error = e;
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _decide(int id, bool accept) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(apiProvider).putMap('/alumni/requests/$id', {'decision': accept ? 'accept' : 'decline'});
      await _load();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  String _reqStatus(String s, AppLocalizations l) => switch (s) {
        'accepted' => l.alumniReqAccepted,
        'declined' => l.alumniDecline,
        'cancelled' => l.alumniReqCancelled,
        _ => l.alumniRequestPending,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = _res;
    List<Map<String, dynamic>> rows(String k) => [for (final e in (r?[k] as List? ?? const [])) Map<String, dynamic>.from(e as Map)];
    final incoming = rows('incoming'), outgoing = rows('outgoing');
    return Scaffold(
      appBar: AppBar(title: Text(l.alumniRequestsTitle)),
      body: _failed
          ? RetryView(error: _error!, onRetry: _load)
          : r == null
              ? const Center(child: CircularProgressIndicator())
              : (incoming.isEmpty && outgoing.isEmpty)
                  ? Center(child: Text(l.alumniNoRequests, key: const Key('alumni-no-requests')))
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      if (incoming.isNotEmpty) Text(l.alumniIncoming, style: Theme.of(context).textTheme.titleMedium),
                      for (final q in incoming)
                        Card(
                          key: Key('alumni-in:${q['id']}'),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${q['name'] ?? ''}', style: Theme.of(context).textTheme.titleSmall),
                              Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('${q['message']}')),
                              if (q['status'] == 'pending')
                                Row(children: [
                                  FilledButton(key: Key('alumni-accept:${q['id']}'), onPressed: () => _decide(q['id'] as int, true), child: Text(l.alumniAccept)),
                                  const SizedBox(width: 8),
                                  OutlinedButton(key: Key('alumni-decline:${q['id']}'), onPressed: () => _decide(q['id'] as int, false), child: Text(l.alumniDecline)),
                                ])
                              else
                                Text(_reqStatus('${q['status']}', l)),
                            ]),
                          ),
                        ),
                      if (outgoing.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Text(l.alumniOutgoing, style: Theme.of(context).textTheme.titleMedium)),
                      for (final q in outgoing)
                        Card(
                          key: Key('alumni-out:${q['id']}'),
                          child: ListTile(
                            title: Text('${q['name'] ?? ''}'),
                            subtitle: Text([_reqStatus('${q['status']}', l), if (q['contact'] is Map) ...[(q['contact'] as Map)['email'], (q['contact'] as Map)['phone']]].where((s) => s != null).join('\n')),
                            onTap: q['profile_id'] == null ? null : () => context.push('/alumni/${q['profile_id']}'),
                          ),
                        ),
                    ]),
    );
  }
}

/// Заблоковані користувачі з можливістю розблокувати.
class AlumniBlocksScreen extends ConsumerStatefulWidget {
  const AlumniBlocksScreen({super.key});

  @override
  ConsumerState<AlumniBlocksScreen> createState() => _AlumniBlocksScreenState();
}

class _AlumniBlocksScreenState extends ConsumerState<AlumniBlocksScreen> {
  List<Map<String, dynamic>>? _rows;
  bool _failed = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ref.read(apiProvider).getMapFresh('/alumni/blocks');
      if (mounted) setState(() => _rows = [for (final e in r['data'] as List) Map<String, dynamic>.from(e as Map)]);
    } on ApiException catch (e) {
      _error = e;
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _unblock(int id) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(apiProvider).delete('/alumni/blocks/$id');
      await _load();
    } catch (e) {
      if (mounted) _snack(context, alumniError(e, l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: Text(l.alumniBlocksTitle)),
      body: _failed
          ? RetryView(error: _error!, onRetry: _load)
          : rows == null
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? Center(child: Text(l.alumniNoBlocks, key: const Key('alumni-no-blocks')))
                  : ListView(children: [
                      for (final b in rows) ListTile(key: Key('alumni-blocked:${b['id']}'), title: Text('${b['name']}'), trailing: TextButton(key: Key('alumni-unblock:${b['id']}'), onPressed: () => _unblock(b['id'] as int), child: Text(l.alumniUnblock))),
                    ]),
    );
  }
}
