import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:eeco_app/core/crash_report.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  CrashReporter make(_Recorder r, {bool enabled = true, int max = 10}) =>
      CrashReporter(dio: Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = r, enabled: enabled, maxPerSession: max);

  test('report sends kind and cleaned text without any identifier', () async {
    final r = _Recorder();
    await make(r).report('flutter', 'Bad anna@example.com +380671112233 Bearer abc.def https://x.test/a?t=1', StackTrace.fromString('#0 main (main.dart:1:1)'));

    expect(r.requests, hasLength(1));
    final body = r.requests.single.data as Map;
    expect(body['kind'], 'flutter');
    final text = '${body['message']}${body['stack']}';
    for (final secret in ['anna@example.com', '380671112233', 'abc.def', 'x.test']) {
      expect(text.contains(secret), isFalse, reason: secret);
    }
    expect(r.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('same error is sent once per launch and the number per launch is capped', () async {
    final r = _Recorder();
    final c = make(r, max: 2);
    await c.report('flutter', 'one', null);
    await c.report('flutter', 'one', null);
    await c.report('flutter', 'two', null);
    await c.report('flutter', 'three', null);
    expect(r.requests, hasLength(2));
  });

  test('disabled reporter sends nothing', () async {
    final r = _Recorder();
    await make(r, enabled: false).report('flutter', 'x', null);
    expect(r.requests, isEmpty);
  });
}
