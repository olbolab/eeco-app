import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Мінімальний показ Markdown для юридичних текстів: заголовки `#`/`##`, абзаци, списки `-`, таблиці `| a | b |`, **жирний**.
/// Посилання `[текст](https://…)` відкриваються у браузері; лише http/https. HTML не виконується, усе інше показується як звичайний текст.
class MiniMarkdown extends StatefulWidget {
  const MiniMarkdown(this.text, {super.key});
  final String text;

  @override
  State<MiniMarkdown> createState() => _MiniMarkdownState();
}

final _linkPattern = RegExp(r'\[([^\]]+)\]\((https?://[^)\s]+)\)');

class _MiniMarkdownState extends State<MiniMarkdown> {
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _taps) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _taps) {
      r.dispose();
    }
    _taps.clear();
    final text = widget.text;
    final t = Theme.of(context).textTheme;
    final out = <Widget>[];
    final lines = text.replaceAll('\r', '').split('\n');
    var i = 0;
    while (i < lines.length) {
      final line = lines[i].trimRight();
      if (line.trim().isEmpty) {
        i++;
      } else if (line.startsWith('### ')) {
        out.add(Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(line.substring(4), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600))));
        i++;
      } else if (line.startsWith('## ')) {
        out.add(Padding(padding: const EdgeInsets.only(top: 20, bottom: 6), child: Text(line.substring(3), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600))));
        i++;
      } else if (line.startsWith('# ')) {
        out.add(Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(line.substring(2), style: t.headlineSmall)));
        i++;
      } else if (line.startsWith('|')) {
        final rows = <List<String>>[];
        while (i < lines.length && lines[i].trimLeft().startsWith('|')) {
          final cells = _cells(lines[i]);
          if (!cells.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c.trim()))) rows.add(cells);
          i++;
        }
        out.add(_table(context, rows));
      } else if (RegExp(r'^\d+[.)] ').hasMatch(line)) {
        var n = 0;
        while (i < lines.length && RegExp(r'^\d+[.)] ').hasMatch(lines[i].trimLeft())) {
          n++;
          out.add(Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$n.  '),
              Expanded(child: _rich(context, lines[i].trimLeft().replaceFirst(RegExp(r'^\d+[.)] '), ''))),
            ]),
          ));
          i++;
        }
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        while (i < lines.length && (lines[i].trimLeft().startsWith('- ') || lines[i].trimLeft().startsWith('* '))) {
          out.add(Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  '),
              Expanded(child: _rich(context, lines[i].trimLeft().substring(2))),
            ]),
          ));
          i++;
        }
      } else {
        out.add(Padding(padding: const EdgeInsets.only(bottom: 8), child: _rich(context, line)));
        i++;
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: out);
  }

  List<String> _cells(String row) {
    var r = row.trim();
    if (r.startsWith('|')) r = r.substring(1);
    if (r.endsWith('|')) r = r.substring(0, r.length - 1);
    return r.split('|').map((c) => c.trim()).toList();
  }

  /// Вузький екран: кожен рядок таблиці — окремий блок; перша клітинка жирним, решта з назвою стовпця.
  Widget _table(BuildContext context, List<List<String>> rows) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final head = rows.first;
    final body = rows.skip(1).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final r in body)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(8)),
          width: double.infinity,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _rich(context, '**${r.first}**'),
            for (var c = 1; c < r.length; c++)
              Padding(padding: const EdgeInsets.only(top: 3), child: _rich(context, '**${c < head.length ? head[c] : ''}:** ${r[c]}')),
          ]),
        ),
    ]);
  }

  Widget _rich(BuildContext context, String s) {
    final base = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final spans = <InlineSpan>[];
    final parts = s.split('**');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      final style = i.isOdd ? base.copyWith(fontWeight: FontWeight.w700) : base;
      var from = 0;
      for (final m in _linkPattern.allMatches(parts[i])) {
        if (m.start > from) spans.add(TextSpan(text: parts[i].substring(from, m.start), style: style));
        final uri = Uri.tryParse(m.group(2)!);
        final tap = TapGestureRecognizer()..onTap = () => uri == null ? null : launchUrl(uri, mode: LaunchMode.externalApplication);
        _taps.add(tap);
        spans.add(TextSpan(text: m.group(1), recognizer: tap, style: style.copyWith(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline)));
        from = m.end;
      }
      if (from < parts[i].length) spans.add(TextSpan(text: parts[i].substring(from), style: style));
    }
    return Text.rich(TextSpan(children: spans, style: base));
  }
}
