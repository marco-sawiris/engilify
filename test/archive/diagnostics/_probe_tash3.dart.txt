import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';

Future<void> load(String fam, String file) async {
  final d = await rootBundle.load('assets/fonts/$file');
  await (FontLoader(fam)..addFont(Future.value(d))).load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('probe3', (tester) async {
    tester.view.physicalSize = const Size(1080, 1700);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    late String v;
    await tester.runAsync(() async {
      await load('Amiri', 'Amiri-Regular.ttf');
      await load('Cairo', 'Cairo-400.ttf');
      await Bible.load();
      v = Bible.books[42].chapters[3][0];
    });
    Widget row(String label, TextStyle s) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Color(0xFF7A7266))),
            Text(v, style: s),
            const SizedBox(height: 14),
          ],
        );
    final w = Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: const Color(0xFF14120F),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row('Amiri plain', const TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 1.8, color: Color(0xFFE9E2D6))),
              row('Amiri no-mark', const TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 1.8, color: Color(0xFFE9E2D6),
                  fontFeatures: [ui.FontFeature.disable('mark')])),
              row('Amiri no-mark no-curs', const TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 1.8, color: Color(0xFFE9E2D6),
                  fontFeatures: [ui.FontFeature.disable('mark'), ui.FontFeature.disable('curs')])),
              row('Cairo 400 21', const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w400, fontSize: 21, height: 1.9, color: Color(0xFFE9E2D6))),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(w);
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(Material), matchesGoldenFile('look/probe-tash3.png'));
  });
}
