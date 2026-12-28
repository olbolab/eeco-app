import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api.dart';
import 'config.dart';
import 'demo.dart';

/// Збір збоїв на власному сервері EECO (без Google і сторонніх сервісів). Надсилається лише технічний опис помилки:
/// без входу, без імені, телефона, пошти й номера пристрою; сервер ще раз прибирає з тексту все схоже на персональні дані.
class CrashReporter {
  CrashReporter({Dio? dio, this.enabled = true, this.maxPerSession = 10})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 8), receiveTimeout: const Duration(seconds: 8)));

  final Dio _dio;
  final bool enabled;

  /// Скільки різних збоїв надсилати за один запуск: зациклена помилка не має засипати сервер.
  final int maxPerSession;
  final Set<String> _sent = {};

  /// Прибирає з тексту e-mail, телефони, адреси, токени й довгі числа-коди.
  static String scrub(String text) {
    return text
        .replaceAll(RegExp(r'bearer\s+\S+', caseSensitive: false), 'Bearer [прибрано]')
        .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '[e-mail]')
        .replaceAll(RegExp(r'https?://[^\s"' "'" r')]+'), '[url]')
        .replaceAll(RegExp(r'\+\d[\d\s().-]{6,}\d'), '[телефон]')
        .replaceAll(RegExp(r'[A-Za-z0-9_-]{32,}'), '[токен]');
  }

  /// Надсилає звіт; будь-яка помилка тут мовчки ігнорується (збір збоїв не може сам зламати застосунок).
  Future<void> report(String kind, Object error, StackTrace? stack) async {
    if (!enabled) return;
    try {
      final message = scrub(error.toString());
      final trace = scrub(stack?.toString() ?? '');
      final key = '$kind|${message.split('\n').first}|${trace.split('\n').take(2).join('|')}';
      if (_sent.length >= maxPerSession || !_sent.add(key)) return;
      await _dio.post('/client-errors',
          data: {
            'kind': kind,
            'message': message.length > 1900 ? message.substring(0, 1900) : message,
            if (trace.isNotEmpty) 'stack': trace.length > 15000 ? trace.substring(0, 15000) : trace,
            if (!kIsWeb) 'os_version': Platform.operatingSystemVersion.length > 40 ? Platform.operatingSystemVersion.substring(0, 40) : Platform.operatingSystemVersion,
          },
          options: Options(headers: {
            'X-Platform': apiPlatform(),
            if (apiAppVersion != null) 'X-App-Version': apiAppVersion,
            'Accept': 'application/json',
          }));
    } catch (_) {}
  }
}

/// Підключає збір до помилок інтерфейсу (Flutter) і необроблених помилок платформи та фону. Стандартна обробка лишається.
void installCrashReporting(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    reporter.report('flutter', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.report('platform', error, stack);
    return false;
  };
}

/// Збір вимкнений у демо й у режимі розробки (там помилки видно в консолі).
bool get crashReportingEnabled => !kDemo && !kDebugMode;
