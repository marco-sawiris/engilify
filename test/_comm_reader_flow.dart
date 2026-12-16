import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('reader -> commentary sheet john 4', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(ReaderScreen(bookIndex: 42, chapter: 4, previewDetached: true)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 300));
    // اطبع الآيات المعروضة الأول
    final verses = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').where((s) => s.contains('كان') || s.contains('يسوع')).take(3).toList();
    for (final v in verses) {
      debugPrint('VERSE ${v.length > 60 ? v.substring(0, 60) : v}');
    }
    final tap = find.text('تفسير');
    debugPrint('BTN تفسير = ${tap.evaluate().length}');
    if (tap.evaluate().isNotEmpty) {
      await tester.tap(tap.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 500));
      final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').where((s) => s.isNotEmpty).toList();
      debugPrint('N=${texts.length}');
      for (final s in texts.take(14)) {
        debugPrint('TXT ${s.length > 70 ? s.substring(0, 70) : s}');
      }
    }
  });
}
