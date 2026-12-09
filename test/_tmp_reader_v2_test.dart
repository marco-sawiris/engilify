import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/reader_v2_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    for (final f in ['Amiri-Regular.ttf', 'Amiri-Bold.ttf']) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('Amiri')..addFont(Future.value(d))).load();
    }
    await AppState.init();
    await Bible.load();
  });

  Future<void> shoot(WidgetTester t, String name, Widget w) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await t.pump(const Duration(milliseconds: 300));
    final err = t.takeException();
    if (err != null) debugPrint('EXC $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('readerv2/$name.png'));
  }

  List<String> verses() {
    final i = Bible.indexOfBook('يوحنا');
    final ch = Bible.books[i].chapters[2]; // الإصحاح الثالث
    return ch.take(14).toList();
  }

  testWidgets('normal', (t) => shoot(t, 'r1-normal',
      ReaderV2Screen(bookName: 'إنجيل يوحنا', chapter: 3, verses: verses())));
  testWidgets('selection', (t) => shoot(t, 'r2-selection',
      ReaderV2Screen(bookName: 'إنجيل يوحنا', chapter: 3, verses: verses(), selectionMode: true)));
  testWidgets('playing + font', (t) => shoot(t, 'r3-playing-font',
      ReaderV2Screen(bookName: 'إنجيل يوحنا', chapter: 3, verses: verses(), playerOn: true, fontSheet: true)));
}
