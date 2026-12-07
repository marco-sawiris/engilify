import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/book_names.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'player_test.dart' show loadCairo;

/// Contact sheet لأسماء الأسفار على كروت الهيدر. رندر بس، مش متسجل.
void main() {
  setUpAll(() async {
    await loadCairo();
  });

  testWidgets('rename sheet', (tester) async {
    final names = kBookNameLines.keys.toList();
    const rows = 19; // 73 كارت ÷ 4 في السطر
    tester.view.physicalSize = const Size(1480, rows * 198 + (rows - 1) * 12 + 56);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Material(
          color: const Color(0xFF05010F),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final n in names) _card(n),
              ],
            ),
          ),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 200));
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('render_phone/headers-rename-preview.png'));
  });
}

Widget _card(String name) {
  final hdr = bookHeaderAsset(name);
  final ls = bookNameLines(name);
  return SizedBox(
    width: 352,
    height: 198,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hdr != null)
            Image.asset(hdr,
                fit: BoxFit.cover, alignment: const Alignment(-0.7, -0.3)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2A1B5E).withValues(alpha: 0.10),
                  const Color(0xFF05010F).withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 16,
            left: 14,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Text(
                ls.join('\n'),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: const Color(0xFFF3EAD3),
                  fontSize: bookNameFontSize(ls),
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
