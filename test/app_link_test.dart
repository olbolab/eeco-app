import 'package:eeco_app/core/push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android App Link /open/... відкриває той самий екран, що й eeco://...', () {
    expect(locationForAppLinkPath('/open/seminar/7'), '/seminars/7');
    expect(locationForAppLinkPath('/open/library'), '/library');
    expect(locationForAppLinkPath('/open/невідомо'), '/notifications');
  });

  test('Шляхи поза /open/ не чіпаємо', () {
    expect(locationForAppLinkPath('/seminars/7'), isNull);
    expect(locationForAppLinkPath('/app/'), isNull);
  });
}
