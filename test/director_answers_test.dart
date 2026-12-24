import 'package:eeco_app/core/bootstrap.dart';
import 'package:eeco_app/core/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('відповіді директора 24.12.2026: групи вимкнені, поки сервер не ввімкне, мови bg/cs/pl приховані', () {
    expect(Bootstrap.empty.stateOf('groups'), 'off');
    expect(Bootstrap.empty.stateOf('schedule'), 'on');
    expect(AppConfig.hiddenLocales, {'bg', 'cs', 'pl'});
  });
}
