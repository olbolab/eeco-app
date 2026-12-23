import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'file_pick.dart';

/// Обрізання фото профілю перед надсиланням (ТЗ M3-1): користувач рухає й наближає знімок у квадраті,
/// на сервер йде квадратний PNG 800×800. Не вдалося прочитати зображення: лишається вихідний файл.
/// У тестах підміняється. null — користувач скасував.
typedef PhotoCrop = Future<PickedFile?> Function(BuildContext context, PickedFile source);

final photoCropProvider = Provider<PhotoCrop>((_) => (context, source) async {
      final bytes = source.bytes;
      try {
        final codec = await ui.instantiateImageCodec(bytes);
        (await codec.getNextFrame()).image.dispose();
      } catch (_) {
        return source;
      }
      if (!context.mounted) return null;
      final out = await showDialog<Uint8List>(context: context, barrierDismissible: false, builder: (_) => _CropDialog(bytes));
      if (out == null) return null;
      final base = source.name.contains('.') ? source.name.substring(0, source.name.lastIndexOf('.')) : source.name;
      return PickedFile('$base.png', out);
    });

class _CropDialog extends StatefulWidget {
  const _CropDialog(this.bytes);
  final Uint8List bytes;
  @override
  State<_CropDialog> createState() => _CropDialogState();
}

class _CropDialogState extends State<_CropDialog> {
  final _boundary = GlobalKey();
  static const _side = 280.0;
  bool _busy = false;

  Future<void> _done() async {
    setState(() => _busy = true);
    final b = _boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await b.toImage(pixelRatio: 800 / _side);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (mounted) Navigator.pop(context, data!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.photoCropTitle),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(l.photoCropHint),
        const SizedBox(height: 12),
        RepaintBoundary(
          key: _boundary,
          child: ClipRect(
            child: SizedBox(
              key: const Key('crop-area'),
              width: _side,
              height: _side,
              child: ColoredBox(
                color: Colors.black12,
                child: InteractiveViewer(minScale: 1, maxScale: 6, child: Image.memory(widget.bytes, fit: BoxFit.cover, width: _side, height: _side)),
              ),
            ),
          ),
        ),
      ]),
      actions: [
        TextButton(key: const Key('crop-cancel'), onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l.photoCropCancel)),
        FilledButton(key: const Key('crop-save'), onPressed: _busy ? null : _done, child: Text(l.photoCropSave)),
      ],
    );
  }
}
