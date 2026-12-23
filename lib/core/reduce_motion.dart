import 'package:material_ui/material_ui.dart';

/// Системна настройка «зменшити рух» (ТЗ 03 §5): екрани відкриваються без ковзання. Скелети завантаження
/// ([Skeleton]) і рухомий водяний знак самі дивляться на [MediaQuery.disableAnimationsOf].
class ReduceMotion extends StatelessWidget {
  const ReduceMotion({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!MediaQuery.disableAnimationsOf(context)) return child;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        pageTransitionsTheme: PageTransitionsTheme(builders: {
          for (final p in TargetPlatform.values) p: const _NoTransitions(),
        }),
      ),
      child: child,
    );
  }
}

class _NoTransitions extends PageTransitionsBuilder {
  const _NoTransitions();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) => child;
}
