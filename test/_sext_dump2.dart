import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/screens/module_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('dump sext 2', (tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    final mod = ContentRegistry.byId('agpeya');
    final e = mod.entries.firstWhere((x) => x.id == 'agpeya-sext');
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      final secs = await AgpeyaContent.sections('agpeya-sext');
      for (final i in [6, 7]) {
        debugPrint('=== DATA sec $i ${secs![i].title} paras=${secs[i].paragraphs.length}');
        for (final p in secs[i].paragraphs) {
          debugPrint('  PARA TAIL: ${p.length > 120 ? p.substring(p.length - 120) : p}');
        }
      }
      await tester.pumpWidget(host(EntryScreen(entry: e)));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('(2) المزمور السادس والخمسون').first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').where((s) => s.isNotEmpty).toList();
    debugPrint('N TEXTS ${texts.length}');
    for (var i = 0; i < texts.length; i++) {
      final s = texts[i];
      debugPrint('[$i] ${s.length > 90 ? s.substring(0, 90) : s}');
    }
  });
}
