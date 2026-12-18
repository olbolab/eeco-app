import 'package:material_ui/material_ui.dart';

/// Круглое фото человека; без фото или при ошибке загрузки показываются инициалы.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.url, this.radius = 20});
  final String name;
  final String? url;
  final double radius;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = String.fromCharCode(parts.first.runes.first);
    final second = parts.length > 1 ? String.fromCharCode(parts.last.runes.first) : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        foregroundImage: url == null ? null : NetworkImage(url!),
        onForegroundImageError: url == null ? null : (_, _) {},
        child: Text(_initials),
      );
}
