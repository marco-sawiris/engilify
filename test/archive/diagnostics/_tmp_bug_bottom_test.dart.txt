import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';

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

  const link = 'https://engilify-agpeya.pages.dev/barsoum/03.opus';
  const total = Duration(minutes: 46, seconds: 6, milliseconds: 700);

  Future<void> openScreen(WidgetTester tester, {Duration? pos}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final sext = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-sext');
    final p = AgpeyaPlayer.instance;
    if (pos == null) {
      p.url.value = null;
      p.entryId.value = '';
      p.playing.value = false;
      p.position.value = Duration.zero;
      p.duration.value = Duration.zero;
      p.localLinks.value = {};
    } else {
      p.links = {'agpeya-sext': link};
      p.readerName = 'برسوم القمص إسحق';
      p.url.value = link;
      p.entryId.value = 'agpeya-sext';
      p.title.value = sext.title;
      p.playing.value = true;
      p.position.value = pos;
      p.duration.value = total;
      p.localLinks.value = {link};
    }
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: sext)));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> toBottom(WidgetTester tester) async {
    final scrollable = find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first;
    final pos = tester.state<ScrollableState>(scrollable).position;
    pos.jumpTo(pos.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 400));
    debugPrint('BOTTOM max=${pos.maxScrollExtent} px=${pos.pixels}');
    final lv = find.byType(ListView).evaluate().first.renderObject as RenderBox;
    debugPrint('LISTVIEW size=${lv.size} topLeft=${lv.localToGlobal(Offset.zero)}');
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agbottom/$name.png'));
  }

  testWidgets('idle bottom', (t) async {
    await openScreen(t);
    await toBottom(t);
    await shoot(t, 'idle-bottom');
  });

  testWidgets('choice bottom', (t) async {
    await openScreen(t);
    final p = AgpeyaPlayer.instance;
    p.links = {'agpeya-sext': link};
    p.readerName = 'برسوم القمص إسحق';
    p.entryId.value = 'agpeya-sext';
    p.title.value = 'ملائة الساعة السادسة';
    p.localLinks.value = {};
    await t.pump(const Duration(milliseconds: 400));
    await toBottom(t);
    await shoot(t, 'choice-bottom');
  });

  testWidgets('playing bottom', (t) async {
    await openScreen(t, pos: const Duration(minutes: 40));
    await toBottom(t);
    await shoot(t, 'playing-bottom');
  });
}
