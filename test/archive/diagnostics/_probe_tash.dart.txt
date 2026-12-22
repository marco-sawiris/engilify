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
  testWidgets('probe', (tester) async {
    tester.view.physicalSize = const Size(1080, 1800);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    late List<String> vs;
    await tester.runAsync(() async {
      await load('Amiri', 'Amiri-Regular.ttf');
      await load('Amiri', 'Amiri-Bold.ttf');
      await load('AmiriR', 'Amiri-Regular.ttf');
      await Bible.load();
      vs = Bible.books[42].chapters[3].take(4).toList();
    });
    final w = Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: const Color(0xFF14120F),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final v in vs) ...[
                Text(v, style: const TextStyle(fontFamily: 'Amiri', fontSize: 21, height: 2.0, color: Color(0xFFE9E2D6))),
                Text(v, style: const TextStyle(fontFamily: 'AmiriR', fontSize: 21, height: 1.8, color: Color(0xFFE9E2D6))),
                Text(v, style: const TextStyle(fontFamily: 'AmiriR', fontSize: 21, height: 1.8, color: Color(0xFFE9E2D6),
                    fontFeatures: [ui.FontFeature.enable('mark'), ui.FontFeature.enable('mkmk'), ui.FontFeature.enable('curs')])),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(w);
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(Material), matchesGoldenFile('look/probe-tash.png'));
  });
}
