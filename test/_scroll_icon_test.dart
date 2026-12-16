import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/tokens.dart';
import 'package:engilify/newui/scroll_icon.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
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
  });

  // نسخة كبيرة أسود على أبيض — للمقارنة مع الصورة المرجعية.
  testWidgets('scroll big', (tester) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: NxScrollIcon(size: 300, color: Colors.black),
      ),
    )));
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('full/scroll-big.png'));
  });

  // الحجم الحقيقي + مكبّر على خلفية الكارت.
  testWidgets('scroll sizes', (tester) async {
    tester.view.physicalSize = const Size(1800, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    Widget big(double scale) => SizedBox(
          width: 16 * scale,
          height: 16 * scale,
          child: FittedBox(
            fit: BoxFit.contain,
            child: NxScrollIcon(size: 16 * scale, color: Nx.cyan),
          ),
        );

    await tester.pumpWidget(host(Scaffold(
      backgroundColor: Nx.navyDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الحجم الحقيقي 16px جنب أيقونة الكتاب', style: Nx.uiSmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  const NxScrollIcon(size: 16, color: Nx.cyan),
                  const SizedBox(width: 16),
                  const Icon(Icons.menu_book_rounded, size: 16, color: Nx.cyan),
                  const SizedBox(width: 30),
                  const NxScrollIcon(size: 16, color: Nx.ink70),
                  const SizedBox(width: 16),
                  Icon(Icons.menu_book_rounded, size: 16, color: Nx.ink70),
                ],
              ),
              const SizedBox(height: 26),
              Text('مكبّرة ×10', style: Nx.uiSmall),
              const SizedBox(height: 10),
              big(10),
              const SizedBox(height: 26),
              Text('مكبّرة ×16', style: Nx.uiSmall),
              const SizedBox(height: 10),
              big(16),
            ],
          ),
        ),
      ),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('full/scroll-sizes.png'));
  });
}
