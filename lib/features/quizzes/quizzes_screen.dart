import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/session.dart';
import '../../core/retry_view.dart';
import '../../l10n/app_localizations.dart';
import '../../core/skeleton.dart';

final quizzesProvider = FutureProvider.autoDispose((ref) => ref.watch(apiProvider).getList('/me/quizzes'));

/// Список онлайн-тестів студента. Сам модуль вмикається на сервері: коли він вимкнений, список порожній.
class QuizzesScreen extends ConsumerWidget {
  const QuizzesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.quizzesTitle)),
      body: ref.watch(quizzesProvider).when(
            loading: () => const SkeletonList(),
            error: (e, _) => RetryView(error: e, onRetry: () => ref.invalidate(quizzesProvider)),
            data: (items) => items.isEmpty
                ? Center(child: Text(l.quizzesEmpty, key: const Key('quizzes-empty')))
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(quizzesProvider),
                    child: ListView(children: [for (final q in items) _QuizTile(q)]),
                  ),
          ),
    );
  }
}

class _QuizTile extends ConsumerWidget {
  const _QuizTile(this.q);
  final Map<String, dynamic> q;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final active = q['active_attempt_id'] != null;
    final open = q['open'] == true || active;
    final max = q['max_attempts'];
    final best = q['best_percent'];
    final parts = <String>[
      '${l.quizAttempts}: ${q['attempts_used']}${max != null ? '/$max' : ''}',
      if (best != null) '${l.quizScore}: ${_num(best)}%',
      if (q['passed'] == true) l.quizPassed,
      if (!open) l.quizClosed,
    ];
    return ListTile(
      key: Key('quiz:${q['id']}'),
      leading: Icon(q['passed'] == true ? Icons.check_circle_outline : Icons.quiz_outlined, color: Theme.of(context).colorScheme.primary),
      title: Text(q['name'] as String),
      subtitle: Text(parts.join(' · ')),
      trailing: open ? FilledButton(onPressed: () => _run(context, ref), child: Text(active ? l.quizResume : l.quizStart)) : null,
      onTap: open ? () => _run(context, ref) : null,
    );
  }

  void _run(BuildContext context, WidgetRef ref) => context.push('/quizzes/${q['id']}/run').then((_) => ref.invalidate(quizzesProvider));
}

String _num(Object? v) {
  final n = (v is num) ? v : num.tryParse('$v') ?? 0;
  return n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(1);
}

String _mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

/// Проходження тесту: старт (або продовження активної спроби), автозбереження кожної відповіді, таймер за серверним часом.
class QuizRunScreen extends ConsumerStatefulWidget {
  const QuizRunScreen({super.key, required this.quizId});
  final int quizId;

  @override
  ConsumerState<QuizRunScreen> createState() => _QuizRunState();
}

class _QuizRunState extends ConsumerState<QuizRunScreen> {
  Map<String, dynamic>? _attempt;
  Map<String, dynamic>? _result;
  final Map<int, dynamic> _responses = {};
  int? _remaining;
  Timer? _ticker;
  bool _failed = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final a = await ref.read(apiProvider).post('/quizzes/${widget.quizId}/attempts', {});
      if (!mounted) return;
      for (final q in (a['questions'] as List).cast<Map>()) {
        if (q['response'] != null) _responses[q['id'] as int] = q['response'];
      }
      setState(() {
        _attempt = a;
        _remaining = a['remaining_seconds'] as int?;
      });
      if (_remaining != null) {
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
          if (_remaining == null || _result != null) return;
          setState(() => _remaining = _remaining! - 1);
          if (_remaining! <= 0) _finish(auto: true);
        });
      }
    } on ApiException {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save(int qid, dynamic value) async {
    setState(() => _responses[qid] = value);
    try {
      await ref.read(apiProvider).put('/quiz-attempts/${_attempt!['id']}/answers/$qid', {'response': value});
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'quiz.time_is_up' || e.code == 'quiz.attempt_closed') {
        _finish(auto: true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).quizSaveFailed)));
      }
    }
  }

  Future<void> _finish({bool auto = false}) async {
    if (_finishing || _result != null) return;
    final l = AppLocalizations.of(context);
    if (!auto) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l.quizFinishConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.quizKeepGoing)),
            FilledButton(key: const Key('quiz-finish-confirm'), onPressed: () => Navigator.pop(c, true), child: Text(l.quizFinish)),
          ],
        ),
      );
      if (ok != true) return;
    }
    _finishing = true;
    try {
      final r = await ref.read(apiProvider).post('/quiz-attempts/${_attempt!['id']}/finish', {});
      _ticker?.cancel();
      if (mounted) setState(() => _result = r);
    } on ApiException {
      _finishing = false;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.quizSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_failed) {
      return Scaffold(appBar: AppBar(title: Text(l.quizzesTitle)), body: Center(child: Text(l.quizStartFailed, key: const Key('quiz-start-failed'))));
    }
    if (_attempt == null) return Scaffold(appBar: AppBar(title: Text(l.quizzesTitle)), body: const Center(child: CircularProgressIndicator()));
    if (_result != null) return _ResultView(_result!, _attempt!);
    final questions = (_attempt!['questions'] as List).cast<Map>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.quizzesTitle),
        actions: [if (_remaining != null) Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text(_mmss(_remaining!.clamp(0, 359999).toInt()), key: const Key('quiz-timer'))))],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (var i = 0; i < questions.length; i++)
          _QuestionCard(index: i + 1, q: Map<String, dynamic>.from(questions[i]), value: _responses[questions[i]['id']], onChanged: (v) => _save(questions[i]['id'] as int, v)),
        FilledButton(key: const Key('quiz-finish'), onPressed: _finish, child: Text(l.quizFinish)),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.index, required this.q, required this.value, required this.onChanged});
  final int index;
  final Map<String, dynamic> q;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final id = q['id'];
    Widget body;
    switch (q['type']) {
      case 'single':
        body = Column(children: [
          for (final o in (q['options'] as List).cast<Map>())
            ListTile(
              key: Key('q$id:${o['id']}'),
              dense: true,
              leading: Icon(value == o['id'] ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(o['text'] as String),
              onTap: () => onChanged(o['id']),
            ),
        ]);
      case 'multiple':
        final chosen = ((value as List?) ?? const []).map((e) => '$e').toSet();
        body = Column(children: [
          for (final o in (q['options'] as List).cast<Map>())
            CheckboxListTile(
              key: Key('q$id:${o['id']}'),
              dense: true,
              value: chosen.contains(o['id']),
              title: Text(o['text'] as String),
              onChanged: (v) {
                final next = {...chosen};
                v == true ? next.add(o['id'] as String) : next.remove(o['id']);
                onChanged(next.toList());
              },
            ),
        ]);
      case 'truefalse':
        body = Column(children: [
          for (final b in [true, false])
            ListTile(
              key: Key('q$id:$b'),
              dense: true,
              leading: Icon(value == b ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(b ? l.quizTrue : l.quizFalse),
              onTap: () => onChanged(b),
            ),
        ]);
      case 'matching':
        final opts = Map<String, dynamic>.from(q['options'] as Map);
        final right = (opts['right'] as List).cast<Map>();
        final current = Map<String, dynamic>.from((value as Map?) ?? const {});
        body = Column(children: [
          for (final left in (opts['left'] as List).cast<Map>())
            Row(children: [
              Expanded(child: Text(left['text'] as String)),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButton<String>(
                  key: Key('q$id:${left['id']}'),
                  isExpanded: true,
                  hint: Text(l.quizPickMatch),
                  value: current[left['id']] as String?,
                  items: [for (final r in right) DropdownMenuItem(value: r['id'] as String, child: Text(r['text'] as String))],
                  onChanged: (v) => onChanged({...current, left['id'] as String: v}),
                ),
              ),
            ]),
        ]);
      default:
        body = _NumberField(key: Key('q$id:number'), initial: value == null ? '' : '$value', hint: l.quizNumberHint, onChanged: onChanged);
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$index. ${q['text']}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          body,
        ]),
      ),
    );
  }
}

/// Числова відповідь зберігається з невеликою затримкою після останнього символу.
class _NumberField extends StatefulWidget {
  const _NumberField({super.key, required this.initial, required this.hint, required this.onChanged});
  final String initial;
  final String hint;
  final ValueChanged<dynamic> onChanged;

  @override
  State<_NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<_NumberField> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(hintText: widget.hint),
        onChanged: (t) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 600), () => widget.onChanged(t));
        },
      );
}

class _ResultView extends StatelessWidget {
  const _ResultView(this.r, this.attempt);
  final Map<String, dynamic> r;
  final Map<String, dynamic> attempt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final passed = r['passed'] == true;
    final review = (r['review'] as List?)?.cast<Map>();
    return Scaffold(
      appBar: AppBar(title: Text(l.quizzesTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Icon(passed ? Icons.check_circle : Icons.cancel_outlined, size: 64, color: passed ? Colors.green : Theme.of(context).colorScheme.error),
        const SizedBox(height: 8),
        Center(child: Text(passed ? l.quizPassed : l.quizFailed, key: const Key('quiz-verdict'), style: Theme.of(context).textTheme.headlineSmall)),
        Center(child: Text('${l.quizScore}: ${_num(r['score'])}/${_num(r['max_score'])} (${_num(r['percent'])}%)', key: const Key('quiz-score'))),
        if (review != null) ...[
          const SizedBox(height: 16),
          Text(l.quizReview, style: Theme.of(context).textTheme.titleMedium),
          for (final q in review) _ReviewCard(q, l),
        ],
        const SizedBox(height: 16),
        FilledButton(key: const Key('quiz-done'), onPressed: () => context.pop(), child: Text(l.quizzesTitle)),
      ]),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.q, this.l);
  final Map q;
  final AppLocalizations l;

  String _text(dynamic v) {
    if (v == null) return '—';
    final opts = q['options'];
    String optionText(dynamic id, [dynamic list]) {
      for (final o in ((list ?? opts) as List).cast<Map>()) {
        if ('${o['id']}' == '$id') return o['text'] as String;
      }
      return '$id';
    }

    switch (q['type']) {
      case 'single':
        return optionText(v);
      case 'multiple':
        return (v as List).isEmpty ? '—' : (v).map(optionText).join(', ');
      case 'truefalse':
        return v == true ? l.quizTrue : l.quizFalse;
      case 'matching':
        final m = Map<String, dynamic>.from(opts as Map);
        return Map<String, dynamic>.from(v as Map).entries.map((e) => '${optionText(e.key, m['left'])} → ${optionText(e.value, m['right'])}').join('\n');
      default:
        return v is Map ? '${v['value']}' : '$v';
    }
  }

  @override
  Widget build(BuildContext context) {
    final full = (q['score'] as num) >= (q['points'] as num);
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(full ? Icons.check_circle_outline : Icons.highlight_off, color: full ? Colors.green : Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            Expanded(child: Text(q['text'] as String, style: Theme.of(context).textTheme.titleSmall)),
            Text('${_num(q['score'])}/${_num(q['points'])}'),
          ]),
          const SizedBox(height: 6),
          Text(_text(q['response'])),
          if (!full) Text('${l.quizCorrectAnswer}: ${_text(q['correct'])}'),
          if (q['explanation'] != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(q['explanation'] as String, style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ),
    );
  }
}
