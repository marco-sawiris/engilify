import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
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

  testWidgets('fonts list', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    const verse = 'وَكَانَ يُوحَنَّا يَعْمَدُ فِي ٱلْبَرِّيَّةِ وَيَكْرِزُ بِمَعْمُودِيَّةِ ٱلتَّوْبَةِ';
    final fonts = AppState.scriptureFonts;
    debugPrint('FONTS ${fonts.map((f) => '${f.id}/${f.family}').join(', ')}');
    debugPrint('DEFAULT ${AppState.fontFamily.value}');
    await tester.pumpWidget(host(Scaffold(
      backgroundColor: Nx0.navyDeep,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('قائمة الخطوط (${fonts.length}) — الافتراضي: ${AppState.fontFamily.value}',
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (var i = 0; i < fonts.length; i++) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: fonts[i].id == AppState.fontFamily.value
                        ? const Color(0xFF20C7E8)
                        : Colors.white24,
                    width: fonts[i].id == AppState.fontFamily.value ? 1.6 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'النمط ${i + 1} — ${fonts[i].family} (${fonts[i].id})',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        color: fonts[i].id == AppState.fontFamily.value
                            ? const Color(0xFF20C7E8)
                            : Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      verse,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: fonts[i].family,
                        fontSize: 19,
                        height: 1.9,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/fonts-list.png'));
  });
}

class Nx0 {
  static const navyDeep = Color(0xFF04122A);
}
