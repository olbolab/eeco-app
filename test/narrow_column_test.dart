import 'package:eeco_app/main.dart' show NarrowColumn;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester t, Size size) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(const MaterialApp(home: Scaffold(body: NarrowColumn(child: SizedBox.expand(key: Key('inner'))))));
}

void main() {
  testWidgets('wide screen: content is a centred column up to 720 px', (t) async {
    await _pump(t, const Size(1280, 800));
    expect(t.getSize(find.byKey(const Key('inner'))).width, 720);
    expect(t.getCenter(find.byKey(const Key('inner'))).dx, 640);
  });

  testWidgets('phone width: content is not constrained', (t) async {
    await _pump(t, const Size(390, 800));
    expect(t.getSize(find.byKey(const Key('inner'))).width, 390);
  });
}
