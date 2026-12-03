import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/reader_screen.dart';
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

  test('nextChapterTrack finds same-reader next chapter', () {
    // مرقس = 40، برسوم مسجل 1-16
    final t2 = nextChapterTrack(40, 1, 'برسوم القمص إسحق');
    expect(t2, isNotNull);
    expect(t2!.chapter, 2);
    expect(t2.subtitle, 'برسوم القمص إسحق');
    // آخر إصحاح متاح: مفيش انتقال
    expect(nextChapterTrack(40, 16, 'برسوم القمص إسحق'), isNull);
    // قارئ مش موجود للإصحاح اللي بعده: مفيش فبركة
    expect(nextChapterTrack(40, 1, 'قارئ وهمي'), isNull);
    // سفر من غير تسجيلات: مفيش انتقال
    expect(nextChapterTrack(0, 1, 'برسوم القمص إسحق'), isNull);
  });

  testWidgets('reader end of chapter clears floating bars', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const ReaderScreen(bookIndex: 40, chapter: 1)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    // ننزل لآخر الإصحاح
    final scrollable = find.byType(Scrollable).first;
    final state = tester.state<ScrollableState>(scrollable);
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/reader-end-clearance.png'));
  });
}
