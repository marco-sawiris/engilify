import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/home_cards_screen.dart';
import 'package:engilify/screens/home_v2_screen.dart';
import 'package:engilify/widgets.dart';
import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shootHome(WidgetTester tester, Widget screen, String name) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 3000));
    });
    debugClearVideoError();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('home cards without animated rim', (tester) async {
    await shootHome(tester, const HomeCardsScreen(), 'home-cards-norim');
  });

  testWidgets('home v2 restructure proposal', (tester) async {
    await shootHome(tester, const HomeV2Screen(), 'home-v2-proposal');
  });

  testWidgets('home v2 on photo background (glass visible)', (tester) async {
    AppState.baseBgId = 'ph-sanctuary';
    addTearDown(() => AppState.baseBgId = 'v-blue');
    await shootHome(tester, const HomeV2Screen(), 'home-v2-proposal-glass');
  });
}
