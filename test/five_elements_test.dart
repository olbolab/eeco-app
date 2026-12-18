import 'package:eeco_app/core/secure_cache.dart';
import 'package:eeco_app/features/five_elements/five_elements_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _user = {'id': 1, 'first_name': 'Олена', 'last_name': 'П', 'phone': '+380671112233', 'roles': ['student']};

// Скорочений відповідь API: лише те, що потрібно перевірити. Нічого медичного, лише довідкові факти з плаката.
Map<String, Object?> _el(String c, String name, String gen, String genBy, String ctl, String ctlBy, List<String> m) =>
    {'code': c, 'name': name, 'pinyin': 'p', 'hanzi': 'h', 'color': null, 'generates': gen, 'generated_by': genBy, 'controls': ctl, 'controlled_by': ctlBy, 'meridians': m};

final _pkg = {
  'elements': [
    _el('wood', 'Дерево', 'fire', 'water', 'earth', 'metal', ['LIV']),
    _el('fire', 'Вогонь', 'earth', 'wood', 'metal', 'water', []),
    _el('earth', 'Земля', 'metal', 'fire', 'water', 'wood', []),
    _el('metal', 'Метал', 'water', 'earth', 'wood', 'fire', ['LU']),
    _el('water', 'Вода', 'wood', 'metal', 'fire', 'earth', []),
  ],
  'meridians': [
    {
      'code': 'LU', 'a3_code': 'Lu', 'element': 'metal', 'polarity': 'yin', 'name': 'Легені', 'channel': 'Shǒu Tài Yīn', 'channel_name': 'Великий інь рук',
      'shu': [
        {'kind': 'jing_well', 'point': 'LU-11', 'element': 'wood', 'source': 'a3_p6', 'in_atlas': false},
        {'kind': 'he_sea', 'point': 'LU-5', 'element': 'water', 'source': 'a3_p6', 'in_atlas': true},
      ],
    },
    {'code': 'LIV', 'a3_code': 'Liv', 'element': 'wood', 'polarity': 'yin', 'name': 'Печінка', 'channel': 'Zú Jué Yīn', 'channel_name': 'Абсолютний інь ніг', 'shu': []},
  ],
  'shu_kinds': [
    {'code': 'jing_well', 'name': 'Джерело', 'pinyin': 'Jǐng', 'hanzi': '井'},
    {'code': 'he_sea', 'name': 'Гирло', 'pinyin': 'Hé', 'hanzi': '合'},
  ],
  'cycles': {
    'sheng': ['wood', 'fire', 'earth', 'metal', 'water'],
    'ke': [['wood', 'earth'], ['earth', 'water'], ['water', 'fire'], ['fire', 'metal'], ['metal', 'wood']],
    'harmonizing': null,
  },
  'calc': {'available': false, 'states': ['deficiency', 'excess', 'stagnation']},
  'complete': false,
};

FakeAdapter _adapter({Map<String, Object?>? calc}) => FakeAdapter({
      'GET /me': (200, _user),
      'GET /notifications/unread-count': (200, {'count': 0}),
      'GET /app/bootstrap': (200, {'modules': {'five_elements': true}}),
      'GET /five-elements?lang=uk': (200, _pkg),
      'POST /five-elements/calculate?lang=uk': (200, calc ?? {'available': false, 'status': 'rules_pending', 'points': [], 'explanation': []}),
      'GET /atlas/points/LU-5?lang=uk': (200, {'code': 'LU-5', 'name': 'Тестова точка', 'element': 'water'}),
    });

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'atlas_disclaimer_accepted': true}));

  test('relationOf names the four relations and ignores the element itself', () {
    final wood = Map<String, dynamic>.from((_pkg['elements']! as List)[0] as Map);
    expect(relationOf(wood, 'fire'), 'generates');
    expect(relationOf(wood, 'water'), 'generatedBy');
    expect(relationOf(wood, 'earth'), 'controls');
    expect(relationOf(wood, 'metal'), 'controlledBy');
    expect(relationOf(wood, 'wood'), isNull);
  });

  test('module is off by default for old servers', () {
    expect(fiveElementsEnabled('off'), isFalse);
    expect(fiveElementsEnabled('on'), isTrue);
  });

  testWidgets('diagram: tap highlights relations, lists meridians and opens the atlas point', (t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(appWith(_adapter(), token: 'tok', cache: MemoryCacheStore(), initial: '/five-elements'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('five-hint')), findsOneWidget);
    await t.tap(find.byKey(const Key('el:metal')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('five-details')), findsOneWidget);
    expect(find.byKey(const Key('role:wood')), findsOneWidget); // метал контролює дерево
    expect(t.widget<Text>(find.byKey(const Key('role:wood'))).data, 'Контролює');
    expect(find.descendant(of: find.byKey(const Key('rel:generates')), matching: find.text('Вода')), findsOneWidget);
    expect(find.byKey(const Key('mer:LU')), findsOneWidget);
    // точки, якої немає в атласі, — повідомлення; точка з атласу — її профіль
    await t.ensureVisible(find.byKey(const Key('shu:LU-11')));
    await t.tap(find.byKey(const Key('shu:LU-11')));
    await t.pump();
    expect(find.text('Цієї точки ще немає в атласі'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 5));
    await t.ensureVisible(find.byKey(const Key('shu:LU-5')));
    await t.tap(find.byKey(const Key('shu:LU-5')));
    await t.pumpAndSettle();
    expect(find.text('Тестова точка'), findsOneWidget);
  });

  testWidgets('reference tab: pick a meridian, see its element relations and the empty harmonizing cycle', (t) async {
    t.view.physicalSize = const Size(390, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(appWith(_adapter(), token: 'tok', cache: MemoryCacheStore(), initial: '/five-elements'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('five-tab:info')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('pick-mer:LU')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('info-title')), findsOneWidget);
    expect(find.byKey(const Key('shu:LU-11')), findsOneWidget);
    expect(find.text('Дерево → Вогонь → Земля → Метал → Вода'), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('cycle-harmony')));
    expect(find.text('Дані ще не надані'), findsOneWidget);
  });

  testWidgets('calculation tab: shows that rules are pending and invents nothing', (t) async {
    t.view.physicalSize = const Size(390, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _adapter();
    await t.pumpWidget(appWith(a, token: 'tok', cache: MemoryCacheStore(), initial: '/five-elements'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('five-tab:calc')));
    await t.pumpAndSettle();
    expect(tester(t, 'calc-run').onPressed, isNull); // меридіан не обрано
    await t.tap(find.byKey(const Key('calc-mer:LU')));
    await t.tap(find.byKey(const Key('calc-state:excess')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc-run')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('calc-pending')), findsOneWidget);
    expect(a.bodies['POST /five-elements/calculate?lang=uk'], {'meridian': 'LU', 'state': 'excess'});
    expect(find.byKey(const Key('res:LU-5')), findsNothing);
  });

  testWidgets('calculation tab: shows points and explanation once the server has rules', (t) async {
    t.view.physicalSize = const Size(390, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final a = _adapter(calc: {
      'available': true,
      'points': [{'code': 'LU-5', 'role': 'test', 'quality': null}],
      'explanation': [{'step': '1', 'text': 'Тестове пояснення'}],
    });
    await t.pumpWidget(appWith(a, token: 'tok', cache: MemoryCacheStore(), initial: '/five-elements'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('five-tab:calc')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc-mer:LU')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('calc-run')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('res:LU-5')), findsOneWidget);
    expect(find.text('Тестове пояснення'), findsOneWidget);
  });
}

FilledButton tester(WidgetTester t, String key) => t.widget<FilledButton>(find.byKey(Key(key)));
