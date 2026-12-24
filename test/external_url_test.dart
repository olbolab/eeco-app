import 'package:eeco_app/features/seminars/seminars.dart' show externalUrlAllowed;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('назовні відкриваються лише веб-посилання, пошта й телефон', () {
    for (final ok in ['https://example.org/v', 'http://example.org', 'mailto:a@b.org', 'tel:+380000000000', 'HTTPS://EXAMPLE.ORG']) {
      expect(externalUrlAllowed(Uri.parse(ok)), isTrue, reason: ok);
    }
    for (final bad in ['intent://x#Intent;scheme=a;end', 'file:///data/data/x', 'content://x/y', 'market://details?id=x', 'javascript:alert(1)', 'sms:+380000000000', 'data:text/html,x', 'eeco://seminar/1', '/relative']) {
      expect(externalUrlAllowed(Uri.parse(bad)), isFalse, reason: bad);
    }
  });
}
