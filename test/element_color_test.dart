import 'package:eeco_app/features/atlas/atlas_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('server color wins; invalid or missing falls back to built-in element color', () {
    expect(elementColor('wood', '#112233'), const Color(0xFF112233));
    expect(elementColor('wood', 'oops'), elementColor('wood'));
    expect(elementColor(null), const Color(0xFF9E9E9E));
  });
}
