import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/commentary.dart';
import 'package:engilify/screens/daily_readings_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/remote_video.dart';
import 'package:engilify/widgets.dart';
import 'player_test.dart' show loadCairo, host;

/// Local reference renders for the newly imported screens. Not committed.
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shoot(WidgetTester tester, Widget screen, String name,
      {Future<void> Function(WidgetTester)? after}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    if (after != null) await after(tester);
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('matthew commentary', (tester) async {
    await shoot(tester, const CommentaryScreen(bookIndex: 39, chapter: 1), 'matthew-1-commentary');
  });

  testWidgets('genesis commentary (two authors)', (tester) async {
    await shoot(tester, const CommentaryScreen(bookIndex: 0, chapter: 1), 'genesis-1-commentary');
  });

  testWidgets('daily readings', (tester) async {
    await shoot(tester, DailyReadingsScreen(date: DateTime(2026, 12, 2)), 'daily-readings-2026-12-02');
  });

  for (final e in {'matthew':39,'mark':40,'romans':44,'psalms':18,'luke':41,'john':42,'acts':43,'rev':65,'moses':0,'joshua':5,'solomon':19,'isaiah':22,'elijah':27,'peter':58}.entries) {
    testWidgets('hdr ${e.key}', (tester) async {
      await shoot(tester, ReaderPageScreen(bookIndex: e.value), 'hdr-${e.key}');
    });
  }

  testWidgets('bg video picker', (tester) async {
    RemoteVideo.debugSet(have: {'bg-candles.mp4'}, loading: {'bg-train.mp4': 0.45});
    await shoot(
        tester,
        Scaffold(
          backgroundColor: const Color(0xFF0A1628),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('الخلفية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                BgPickerForTest(onPick: () {}),
              ]),
            ),
          ),
        ),
        'bg-video-picker', after: (t) async {
      await t.tap(find.text('فيديو'));
      await t.pump(const Duration(milliseconds: 400));
      await t.drag(find.byType(GridView), const Offset(0, -330));
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
      await t.pump(const Duration(milliseconds: 400));
    });
    AppState.bgId.value = 'ph-sanctuary';
  });
}
