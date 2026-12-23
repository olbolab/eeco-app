import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Зображення з масштабуванням щипком і подвійним дотиком (повертається до розміру «вмістити»).
class ImageView extends StatefulWidget {
  const ImageView({super.key, required this.bytes});
  final Uint8List bytes;
  @override
  State<ImageView> createState() => _ImageViewState();
}

class _ImageViewState extends State<ImageView> with SingleTickerProviderStateMixin {
  static const double _zoomed = 3;
  final TransformationController _t = TransformationController();
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
  Offset _tap = Offset.zero;

  @override
  void dispose() {
    _anim.dispose();
    _t.dispose();
    super.dispose();
  }

  void _toggle() {
    final from = _t.value.clone();
    final zoomedIn = from.getMaxScaleOnAxis() > 1.01;
    final to = zoomedIn
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translateByDouble(-_tap.dx * (_zoomed - 1), -_tap.dy * (_zoomed - 1), 0, 1)
          ..scaleByDouble(_zoomed, _zoomed, 1, 1));
    // «Зменшити рух» у системі: наближення без плавної анімації.
    _anim.duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200);
    final tween = Matrix4Tween(begin: from, end: to).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    void tick() => _t.value = tween.value;
    _anim
      ..reset()
      ..addListener(tick)
      ..forward().whenComplete(() => _anim.removeListener(tick));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('image-zoom'),
      behavior: HitTestBehavior.opaque,
      onDoubleTapDown: (d) => _tap = d.localPosition,
      onDoubleTap: _toggle,
      child: InteractiveViewer(
        transformationController: _t,
        minScale: 1,
        maxScale: 6,
        child: Center(child: Image.memory(widget.bytes)),
      ),
    );
  }
}
