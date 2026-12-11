import 'package:dio/dio.dart';
import 'package:eeco_app/core/demo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo adapter answers the main screens with fictional data and rejects the rest', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = DemoAdapter();
    expect((await dio.post('/auth/otp/verify', data: {})).data['user']['first_name'], 'Демо');
    expect(((await dio.get('/seminars')).data['data'] as List).length, 3);
    expect((await dio.get('/atlas/points/XX-1')).data['code'], 'XX-1');
    expect(((await dio.get('/me/study')).data['items'] as List), isNotEmpty);
    await expectLater(dio.get('/library/materials/1/file'), throwsA(isA<DioException>()));
  });
}
