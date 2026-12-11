import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CaptureEvent { screenshot, captureStarted, captureStopped }

/// Защита экрана на время просмотра материала.
/// Android: FLAG_SECURE (скриншоты и запись экрана дают чёрный кадр, превью в переключателе приложений скрыто).
/// iOS: скриншот запретить нельзя — приходят события «снимок сделан» и «началась запись экрана»;
/// приложение скрывает содержимое на время записи и сообщает на сервер (журнал доступа).
abstract class ScreenProtector {
  Future<void> enable();
  Future<void> disable();
  Stream<CaptureEvent> get events;
}

class ChannelScreenProtector implements ScreenProtector {
  ChannelScreenProtector() {
    _method.setMethodCallHandler((c) async {
      final e = switch (c.method) {
        'screenshot' => CaptureEvent.screenshot,
        'captureStarted' => CaptureEvent.captureStarted,
        'captureStopped' => CaptureEvent.captureStopped,
        _ => null,
      };
      if (e != null) _events.add(e);
    });
  }
  static const _method = MethodChannel('eu.eeco/screen_protect');
  final _events = StreamController<CaptureEvent>.broadcast();

  @override
  Future<void> enable() => _safe('enable');
  @override
  Future<void> disable() => _safe('disable');
  @override
  Stream<CaptureEvent> get events => _events.stream;

  // На платформах без нативной части (тесты, web) вызов молча игнорируется.
  Future<void> _safe(String m) async {
    try {
      await _method.invokeMethod<void>(m);
    } on MissingPluginException {
      // нет нативной реализации
    }
  }
}

final screenProtectorProvider = Provider<ScreenProtector>((_) => ChannelScreenProtector());
