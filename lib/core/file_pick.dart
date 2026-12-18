import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Выбранный пользователем файл: имя и содержимое.
class PickedFile {
  PickedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// Выбор файла на устройстве; в тестах подменяется. null — пользователь отказался.
typedef FilePick = Future<PickedFile?> Function(List<String> extensions);

final filePickProvider = Provider<FilePick>((_) => (extensions) async {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: extensions);
      if (f == null) return null;
      return PickedFile(f.name, await f.readAsBytes());
    });
