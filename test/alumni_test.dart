import 'package:eeco_app/core/push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

Map<String, Object?> _boot({required Object alumni}) => {
      'min_version': {'ios': '1.0.0', 'android': '1.0.0'},
      'modules': {'schedule': true, 'library': true, 'alumni': alumni},
      'home': {'tiles': [for (final id in ['schedule', 'library', 'alumni']) {'id': id, 'visible': true}], 'blocks': <Object>[]},
    };

FakeAdapter _api(Map<String, (int, Object?)> extra, {Object alumni = true}) => FakeAdapter({
      'GET /me': (200, _user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, _boot(alumni: alumni)),
      ...extra,
    });

Map<String, Object?> _me({bool eligible = true, Map<String, Object?>? profile, bool review = true}) =>
    {'eligible': eligible, 'consent_version': '0-draft', 'consent_needs_legal_review': review, 'profile': profile};

Map<String, Object?> _card(int id, String name, {String headline = 'Остеопат', String city = 'Київ'}) =>
    {'id': id, 'name': name, 'headline': headline, 'country': 'UA', 'city': city, 'programs': [{'id': 1, 'name': 'Остеопатія'}]};

Map<String, Object?> _detail(int id, {String? status, bool available = true, Map<String, Object?>? contact}) =>
    {..._card(id, 'Богдан К'), 'bio': 'Практикую 5 років', 'contact_available': available, 'request_status': status, 'contact': contact};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'direction': 'osteopathy'}));

  test('alumni deep links', () {
    expect(locationForDeeplink('eeco://alumni'), '/alumni');
    expect(locationForDeeplink('eeco://alumni/requests'), '/alumni/requests');
    expect(locationForDeeplink('eeco://alumni/me'), '/alumni/me');
  });

  testWidgets('the home tile is hidden unless the module is switched on', (t) async {
    await t.pumpWidget(appWith(_api({}, alumni: false), token: 'tok', initial: '/home'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/alumni')), findsNothing);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(appWith(_api({}), token: 'tok', initial: '/home'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/alumni')), findsOneWidget);
  });

  testWidgets('without bootstrap the alumni tile does not appear', (t) async {
    final a = FakeAdapter({'GET /me': (200, _user), 'GET /notifications/unread-count': (200, {'count': 0})});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/home'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tile:/alumni')), findsNothing);
  });

  testWidgets('a user without a certificate sees an explanation instead of the catalog', (t) async {
    final a = _api({'GET /alumni/me?lang=uk': (200, _me(eligible: false))});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-not-eligible')), findsOneWidget);
    expect(a.calls, isNot(contains('GET /alumni?lang=uk')));
  });

  testWidgets('catalog: search by city, open a card, request contact and see the contact once accepted', (t) async {
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _api({
      'GET /alumni/me?lang=uk': (200, _me()),
      'GET /alumni?lang=uk': (200, {'data': [_card(5, 'Богдан К'), _card(6, 'Віра Л', city: 'Краків')], 'next_cursor': null}),
      'GET /alumni?lang=uk&city=%D0%9A%D1%80%D0%B0%D0%BA%D1%96%D0%B2': (200, {'data': [_card(6, 'Віра Л', city: 'Краків')], 'next_cursor': null}),
      'GET /alumni/5?lang=uk': (200, _detail(5)),
      'POST /alumni/5/requests': (201, {'id': 9, 'status': 'pending'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni:5')), findsOneWidget);
    expect(find.byKey(const Key('alumni:6')), findsOneWidget);

    await t.enterText(find.byKey(const Key('alumni-city')), 'Краків');
    await t.tap(find.byKey(const Key('alumni-search')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni:5')), findsNothing);
    expect(find.byKey(const Key('alumni:6')), findsOneWidget);

    await t.enterText(find.byKey(const Key('alumni-city')), '');
    await t.tap(find.byKey(const Key('alumni-search')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni:5')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-name')), findsOneWidget);
    expect(find.text('Практикую 5 років'), findsOneWidget);
    expect(find.byKey(const Key('alumni-contact')), findsNothing);

    await t.tap(find.byKey(const Key('alumni-request')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('alumni-request-message')), 'Добрий день, хочу порадитись');
    // після відправки сервер повертає вже статус «очікує»
    a.routes['GET /alumni/5?lang=uk'] = (200, _detail(5, status: 'pending'));
    await t.tap(find.byKey(const Key('alumni-request-send')));
    await t.pumpAndSettle();
    expect((a.bodies['POST /alumni/5/requests'] as Map)['message'], 'Добрий день, хочу порадитись');
    expect(find.byKey(const Key('alumni-pending')), findsOneWidget);
    expect(find.byKey(const Key('alumni-request')), findsNothing);
  });

  testWidgets('the contact is shown only when the server returns it', (t) async {
    final a = _api({
      'GET /alumni/5?lang=uk': (200, _detail(5, status: 'accepted', contact: {'email': 'bohdan@example.com', 'phone': '+380991112233'})),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/5'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-contact')), findsOneWidget);
    expect(find.text('bohdan@example.com'), findsOneWidget);
  });

  testWidgets('a person who closed contacts shows a note instead of the request button', (t) async {
    final a = _api({'GET /alumni/5?lang=uk': (200, _detail(5, available: false))});
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/5'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-closed')), findsOneWidget);
    expect(find.byKey(const Key('alumni-request')), findsNothing);
  });

  testWidgets('report and block from the card', (t) async {
    final a = _api({
      'GET /alumni/me?lang=uk': (200, _me()),
      'GET /alumni?lang=uk': (200, {'data': [_card(5, 'Богдан К')], 'next_cursor': null}),
      'GET /alumni/5?lang=uk': (200, _detail(5)),
      'POST /alumni/5/report': (201, {'id': 1}),
      'PUT /alumni/blocks/5': (204, null),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni:5')));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('alumni-menu')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-menu-report')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('alumni-report-details')), 'Реклама');
    await t.tap(find.byKey(const Key('alumni-report-send')));
    await t.pumpAndSettle();
    expect(a.bodies['POST /alumni/5/report'], {'reason': 'spam', 'details': 'Реклама'});

    await t.tap(find.byKey(const Key('alumni-menu')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-menu-block')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-block-confirm')));
    await t.pumpAndSettle();
    expect(a.calls, contains('PUT /alumni/blocks/5'));
    expect(find.byKey(const Key('alumni-name')), findsNothing); // повернулися до каталогу
  });

  testWidgets('own profile: consent is required, the draft-consent warning is shown, save sends the consent', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _api({
      'GET /alumni/me?lang=uk': (200, _me()),
      'PUT /alumni/me': (200, _me(profile: {'id': 3, 'name': 'Олена П', 'headline': 'Остеопат, Київ', 'status': 'pending', 'listed': true, 'contact_mode': 'none', 'consent_current': true, 'program_ids': <int>[]})),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/me'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-legal-review')), findsOneWidget);
    await t.enterText(find.byKey(const Key('alumni-headline')), 'Остеопат, Київ');
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(find.byKey(const Key('alumni-save'))).onPressed, isNull); // без згоди не можна

    await t.tap(find.byKey(const Key('alumni-consent')));
    await t.pumpAndSettle();
    a.routes['GET /alumni/me?lang=uk'] = (200, _me(profile: {'id': 3, 'name': 'Олена П', 'headline': 'Остеопат, Київ', 'status': 'pending', 'listed': true, 'contact_mode': 'none', 'consent_current': true, 'program_ids': <int>[]}));
    await t.tap(find.byKey(const Key('alumni-save')));
    await t.pumpAndSettle();
    final body = a.bodies['PUT /alumni/me'] as Map;
    expect(body['consent'], true);
    expect(body['headline'], 'Остеопат, Київ');
    expect(body['contact_mode'], 'none');
    expect(find.byKey(const Key('alumni-status')), findsOneWidget);
    expect(find.text('Очікує перевірки модератором'), findsOneWidget);
  });

  testWidgets('a server rejection of contacts in the text is explained to the user', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _api({
      'GET /alumni/me?lang=uk': (200, _me()),
      'PUT /alumni/me': (422, {'code': 'alumni.contact_in_text'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/me'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('alumni-headline')), 'Пишіть на me@example.com');
    await t.tap(find.byKey(const Key('alumni-consent')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-save')));
    await t.pumpAndSettle();
    expect(find.textContaining('Приберіть із тексту посилання'), findsOneWidget);
  });

  testWidgets('withdrawing consent asks for confirmation and deletes the profile', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _api({
      'GET /alumni/me?lang=uk': (200, _me(profile: {'id': 3, 'name': 'Олена П', 'headline': 'Остеопат', 'status': 'approved', 'listed': true, 'contact_mode': 'none', 'consent_current': true, 'program_ids': <int>[]})),
      'DELETE /alumni/me': (204, null),
      'GET /alumni?lang=uk': (200, {'data': <Object>[], 'next_cursor': null}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-me')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('alumni-withdraw')));
    await t.tap(find.byKey(const Key('alumni-withdraw')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('alumni-withdraw-confirm')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /alumni/me'));
  });

  testWidgets('requests: accept an incoming one, see the contact of an accepted outgoing one', (t) async {
    final a = _api({
      'GET /alumni/requests': (200, {
        'incoming': [{'id': 4, 'direction': 'incoming', 'message': 'Привіт, хочу контакт', 'status': 'pending', 'profile_id': 8, 'name': 'Гнат Д', 'contact': null, 'created_at': '2027-01-01T10:00:00+02:00'}],
        'outgoing': [{'id': 2, 'direction': 'outgoing', 'message': 'Привіт', 'status': 'accepted', 'profile_id': 5, 'name': 'Богдан К', 'contact': {'email': 'b@example.com', 'phone': null}, 'created_at': '2027-01-01T10:00:00+02:00'}],
      }),
      'PUT /alumni/requests/4': (200, {'id': 4, 'status': 'accepted'}),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/requests'));
    await t.pumpAndSettle();
    expect(find.text('Привіт, хочу контакт'), findsOneWidget);
    expect(find.textContaining('b@example.com'), findsOneWidget);
    await t.tap(find.byKey(const Key('alumni-accept:4')));
    await t.pumpAndSettle();
    expect(a.bodies['PUT /alumni/requests/4'], {'decision': 'accept'});
  });

  testWidgets('blocked users can be unblocked', (t) async {
    final a = _api({
      'GET /alumni/blocks': (200, {'data': [{'id': 5, 'name': 'Богдан К'}]}),
      'DELETE /alumni/blocks/5': (204, null),
    });
    await t.pumpWidget(appWith(a, token: 'tok', initial: '/alumni/blocks'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('alumni-blocked:5')), findsOneWidget);
    a.routes['GET /alumni/blocks'] = (200, {'data': <Object>[]});
    await t.tap(find.byKey(const Key('alumni-unblock:5')));
    await t.pumpAndSettle();
    expect(a.calls, contains('DELETE /alumni/blocks/5'));
    expect(find.byKey(const Key('alumni-no-blocks')), findsOneWidget);
  });
}
