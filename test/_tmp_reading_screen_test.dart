import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/screens/psalmody_reading_screen.dart';

import 'player_test.dart' show loadCairo;

void main() {
  setUpAll(() async {
    await loadCairo();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, home: w));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('psalmody reading screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2000);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final raw = jsonDecode(File('test/fixtures/psalmody_ma3rab_fixture.json').readAsStringSync())
        as Map<String, dynamic>;
    final secs = (raw['sections'] as List).cast<Map<String, dynamic>>();

    for (var i = 0; i < secs.length; i++) {
      final s = secs[i];
      final lines = (s['lines'] as List).map((l) {
        final m = l as Map<String, dynamic>;
        return PsalmodyLine(m['ar'] as String, ma3rab: m['ma'] as String?);
      }).toList();
      await shot(tester, PsalmodyReadingScreen(title: s['title'] as String, lines: lines), 'reading-${i + 1}');
    }

    // معرّب only: the same partial section with the Arabic toggle off.
    final s2 = secs[1];
    final l2 = (s2['lines'] as List).map((l) {
      final m = l as Map<String, dynamic>;
      return PsalmodyLine(m['ar'] as String, ma3rab: m['ma'] as String?);
    }).toList();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: PsalmodyReadingScreen(title: s2['title'] as String, lines: l2),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('عربي'));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/reading-4.png'));
  });
}
