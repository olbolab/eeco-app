import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Застосунок бере мову телефона; тести перевіряють українські тексти, тож «телефон» тут український.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  binding.platformDispatcher.localesTestValue = const [Locale('uk')];
  await testMain();
}
