import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../../l10n/app_localizations.dart';

/// Плеер защищённого видео: поток идёт по подписанной ссылке (HTTP Range), на диск ничего не сохраняется.
class VideoView extends StatefulWidget {
  const VideoView({super.key, required this.url, this.memoryKey});
  final String url;
  /// Стабільний ключ матеріалу (посилання щоразу нове): за ним запам'ятовується місце, де зупинилось відтворення.
  final String? memoryKey;
  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  late final VideoPlayerController _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;
  int _lastSaved = 0;

  String get _posKey => 'video.pos.${widget.memoryKey}';

  /// Повертає на збережене місце, якщо воно не на самому початку й не в самому кінці.
  Future<void> _restore() async {
    if (widget.memoryKey == null) return;
    try {
      final ms = (await SharedPreferences.getInstance()).getInt(_posKey);
      final total = _c.value.duration.inMilliseconds;
      if (ms != null && ms > 5000 && ms < total - 5000) await _c.seekTo(Duration(milliseconds: ms));
    } catch (_) {}
  }

  void _save() {
    if (widget.memoryKey == null) return;
    final ms = _c.value.position.inMilliseconds;
    final total = _c.value.duration.inMilliseconds;
    // Дивитися до кінця = почати наступного разу спочатку.
    final v = total > 0 && ms > total - 5000 ? 0 : ms;
    if ((v - _lastSaved).abs() < 4000 && v != 0) return;
    _lastSaved = v;
    SharedPreferences.getInstance().then((p) => v == 0 ? p.remove(_posKey) : p.setInt(_posKey, v)).catchError((_) => false);
  }

  @override
  void initState() {
    super.initState();
    _c.initialize().then((_) async {
      await _restore();
      if (mounted) setState(() {});
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
    _c.addListener(() {
      if (_c.value.isInitialized) _save();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    if (_c.value.isInitialized) _save();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const Center(child: Icon(Icons.error_outline));
    if (!_c.value.isInitialized) return const Center(child: CircularProgressIndicator());
    final v = _c.value;
    final total = v.duration.inMilliseconds;
    final pos = (_drag ?? v.position.inMilliseconds).clamp(0, total > 0 ? total : 1).toDouble();
    final l = AppLocalizations.of(context);
    return Column(children: [
      Expanded(child: Center(child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(_c)))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          Text(_fmt(Duration(milliseconds: pos.round())), key: const Key('video-pos')),
          Expanded(
            child: Slider(
              key: const Key('video-seek'),
              value: pos,
              max: total > 0 ? total.toDouble() : 1,
              onChanged: total > 0 ? (x) => setState(() => _drag = x.round()) : null,
              onChangeEnd: (x) {
                _drag = null;
                _seek(Duration(milliseconds: x.round()));
              },
            ),
          ),
          Text(_fmt(v.duration), key: const Key('video-dur')),
        ]),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(
          key: const Key('rewind'),
          tooltip: l.videoBack10,
          iconSize: 32,
          icon: const Icon(Icons.replay_10),
          onPressed: () => _seek(v.position - const Duration(seconds: 10)),
        ),
        IconButton(
          key: const Key('play'),
          tooltip: v.isPlaying ? l.videoPause : l.videoPlay,
          iconSize: 48,
          icon: Icon(v.isPlaying ? Icons.pause_circle : Icons.play_circle),
          onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
        ),
        IconButton(
          key: const Key('forward'),
          tooltip: l.videoForward10,
          iconSize: 32,
          icon: const Icon(Icons.forward_10),
          onPressed: () => _seek(v.position + const Duration(seconds: 10)),
        ),
        PopupMenuButton<double>(
          key: const Key('speed'),
          tooltip: l.videoSpeed,
          initialValue: v.playbackSpeed,
          onSelected: _c.setPlaybackSpeed,
          itemBuilder: (_) => [for (final s in _speeds) PopupMenuItem(value: s, child: Text('${s}x'))],
          child: Padding(padding: const EdgeInsets.all(12), child: Text('${v.playbackSpeed}x')),
        ),
      ]),
      const SizedBox(height: 8),
    ]);
  }

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  int? _drag;

  Future<void> _seek(Duration to) {
    final max = _c.value.duration;
    final t = to < Duration.zero ? Duration.zero : (to > max ? max : to);
    return _c.seekTo(t);
  }

  static String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    return h > 0 ? '$h:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}' : '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';
  }
}
