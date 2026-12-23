import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Сіра заглушка на місці вмісту, що завантажується (ТЗ 03 §5: скелети замість спінерів).
/// Мерехтить повільно; коли в системі ввімкнено «зменшити рух», стоїть нерухомо.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 6});
  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.onSurface;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: base.withValues(alpha: 0.06 + 0.07 * _c.value), borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}

/// Скелет списку: кілька карток із заголовком і двома рядками. Читачі екрана чують «Завантаження…».
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loadingLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView.builder(
          key: const Key('skeleton-list'),
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: count,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Skeleton(width: 44, height: 44, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Skeleton(height: 16),
                  const SizedBox(height: 8),
                  Skeleton(width: 160.0 + (i % 3) * 30, height: 12),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
