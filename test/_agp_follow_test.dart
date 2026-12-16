import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    final d = await File('test/design/NotoNaskhArabic-Regular.ttf').readAsBytes();
    await (FontLoader('Naskh')..addFont(Future.value(ByteData.view(d.buffer)))).load();
    for (final e in {
      'Amiri': ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'],
      'Almarai': ['Almarai-Regular.ttf', 'Almarai-Bold.ttf'],
      'Alexandria': ['Alexandria-300.ttf', 'Alexandria-400.ttf'],
      'ReadexPro': ['ReadexPro-200.ttf', 'ReadexPro-400.ttf'],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final f in e.value) {
        loader.addFont(rootBundle.load('assets/fonts/$f'));
      }
      await loader.load();
    }
    await AppState.init();
    await Bible.load();
    await AgpeyaTimings.load();
  });

  testWidgets('agpeya auto-follow', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset')) return;
      debugPrint('FLERR agp: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    final mod = ContentRegistry.byId('agpeya');
    final entry = mod.entries.firstWhere((e) => e.id == 'agpeya-prime');

    AppState.bgId.value = 'c-navy';
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: entry)));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));

    final p = AgpeyaPlayer.instance;
    p.url.value = 'https://example.test/agpeya-prime.mp3';
    p.entryId.value = 'agpeya-prime';
    p.duration.value = const Duration(minutes: 40);
    p.playing.value = true;
    p.position.value = Duration.zero;
    await tester.pump(const Duration(milliseconds: 200));

    final st = tester.state<SectionAccordionState>(find.byType(SectionAccordion).first);
    final openAtStart = st.open;

    final offAtStart = tester.getTopLeft(find.byType(SectionAccordion).first).dy;
    final scrolls = find.byType(Scrollable);
    debugPrint('SCROLLABLES: ${tester.widgetList<Scrollable>(scrolls).map((s) => s.axisDirection).toList()}');

    // الصوت بيدخل النص: المفروض الشاشة تفتح الجزء اللي الصوت فيه وتنزل عليه.
    final vstates = <ScrollableState>[];
    for (var i = 0; i < tester.widgetList<Scrollable>(scrolls).length; i++) {
      vstates.add(tester.state<ScrollableState>(scrolls.at(i)));
    }
    final secs0 = tester.widget<SectionAccordion>(find.byType(SectionAccordion).first).sections;
    final targetTitle = secs0[20].title;
    Rect? rectBefore;
    try { rectBefore = tester.getRect(find.text(targetTitle).first); } catch (_) { rectBefore = null; }
    debugPrint('BEFORE: scroll=${vstates.map((s) => s.position.pixels.round()).toList()} rect=${rectBefore?.top.round()}');

    p.position.value = const Duration(minutes: 22);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
      tester.takeException();
    }
    final openAfter = st.open;
    final rectAfter = tester.getRect(find.text(targetTitle).first);
    debugPrint('AFTER: open=$openAfter scroll=${vstates.map((s) => s.position.pixels.round()).toList()} rectTop=${rectAfter.top.round()} rectBottom=${rectAfter.bottom.round()} viewport=891');

    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/agp-follow.png'));

    // آخر جزء: مفيش بعده، فالفتح بيفضل عليه والتشغيل بيقف.
    p.position.value = const Duration(minutes: 39, seconds: 50);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    debugPrint('LAST: open = ${st.open} (sections: ${st.widget.sections.length})');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/agp-last.png'));
  });
}
