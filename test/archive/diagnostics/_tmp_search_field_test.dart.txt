import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/search_screen.dart';

import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shoot(WidgetTester tester, String name, {String? query}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const SearchScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    if (query != null) {
      await tester.enterText(find.byType(TextField), query);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
    }
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('searchfield/$name.png'));
  }

  testWidgets('empty', (t) => shoot(t, 'empty'));
  testWidgets('results', (t) => shoot(t, 'results', query: 'المحبة'));
}
