import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/bible_screen.dart';

import 'player_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
    AppState.lastBook = 'إنجيل يوحنا';
    AppState.lastChapter = 3;
    Plans.build();
  });

  testWidgets('bible top', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const BibleScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 2500));
    });
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
    }
    await tester.pump(const Duration(milliseconds: 200));
    final imgs = tester.widgetList<Image>(find.byType(Image)).toList();
    debugPrint('IMAGES: ' + imgs.map((w) => (w.image is AssetImage) ? (w.image as AssetImage).assetName : w.image.runtimeType.toString()).join(', '));
    for (final el in find.byType(Image).evaluate()) {
      final box = el.renderObject as RenderBox?;
      debugPrint('  box size ' + (box?.size.toString() ?? '?'));
    }
    final ex = tester.takeException();
    debugPrint('EXCEPTION: $ex');
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('render_phone/new-bible.png'));
  });
}
