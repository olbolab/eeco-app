import 'dart:async';

import 'package:eeco_app/features/library/image_view.dart';
import 'package:eeco_app/features/library/video_view.dart';
import 'package:eeco_app/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

// 1×1 прозорий PNG
final _png = Uint8List.fromList(const [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 0, 1, 0, 0, 5, 0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130
]);

class FakeVideoPlatform extends VideoPlayerPlatform {
  final seeks = <Duration>[];
  final _events = StreamController<VideoEvent>();
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    _events.add(VideoEvent(eventType: VideoEventType.initialized, duration: const Duration(minutes: 2), size: const Size(160, 90)));
    return 1;
  }
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;
  @override
  Future<void> seekTo(int playerId, Duration position) async => seeks.add(position);
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
}

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('image: double tap zooms in and a second double tap returns to fit', (t) async {
    await t.pumpWidget(_host(ImageView(bytes: _png)));
    await t.pump();
    final viewer = find.byType(InteractiveViewer);
    Matrix4 m() => t.widget<InteractiveViewer>(viewer).transformationController!.value;
    expect(m().getMaxScaleOnAxis(), 1);

    Future<void> doubleTap() async {
      final p = t.getCenter(find.byKey(const Key('image-zoom')));
      await t.tapAt(p);
      await t.pump(const Duration(milliseconds: 50));
      await t.tapAt(p);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    }

    await doubleTap();
    expect(m().getMaxScaleOnAxis(), closeTo(3, 0.01));
    await doubleTap();
    expect(m().getMaxScaleOnAxis(), closeTo(1, 0.01));
  });

  testWidgets('video: slider, ±10 s buttons and speed menu seek and change speed', (t) async {
    final fake = FakeVideoPlatform();
    VideoPlayerPlatform.instance = fake;
    await t.pumpWidget(_host(const VideoView(url: 'http://x/v.mp4')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('02:00'), findsOneWidget);

    await t.tap(find.byKey(const Key('forward')));
    await t.pump();
    expect(fake.seeks.last, const Duration(seconds: 10));
    await t.tap(find.byKey(const Key('rewind')));
    await t.pump();
    expect(fake.seeks.last, Duration.zero); // не йде нижче нуля

    await t.drag(find.byKey(const Key('video-seek')), const Offset(5000, 0));
    await t.pump();
    expect(fake.seeks.last, const Duration(minutes: 2));

    await t.tap(find.byKey(const Key('speed')));
    await t.pumpAndSettle();
    await t.tap(find.text('1.5x').last);
    await t.pumpAndSettle();
    expect(find.text('1.5x'), findsOneWidget); // швидкість змінено (платформі передається при відтворенні)
    await t.pumpWidget(const SizedBox());
  });
}
