import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Плеер защищённого видео: поток идёт по подписанной ссылке (HTTP Range), на диск ничего не сохраняется.
class VideoView extends StatefulWidget {
  const VideoView({super.key, required this.url});
  final String url;
  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  late final VideoPlayerController _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c.initialize().then((_) {
      if (mounted) setState(() {});
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
    _c.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const Center(child: Icon(Icons.error_outline));
    if (!_c.value.isInitialized) return const Center(child: CircularProgressIndicator());
    return Column(children: [
      Expanded(child: Center(child: AspectRatio(aspectRatio: _c.value.aspectRatio, child: VideoPlayer(_c)))),
      VideoProgressIndicator(_c, allowScrubbing: true, padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16)),
      IconButton(
        key: const Key('play'),
        iconSize: 40,
        icon: Icon(_c.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
        onPressed: () => _c.value.isPlaying ? _c.pause() : _c.play(),
      ),
    ]);
  }
}
