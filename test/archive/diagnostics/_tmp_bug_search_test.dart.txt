import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/search_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('search field', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(const SearchScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byType(TextField).first, 'المزمور');
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    final err = t.takeException();
    if (err != null) debugPrint('SCREEN FAIL: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agbottom/search-after.png'));
  });
}
