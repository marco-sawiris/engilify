import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/settings_screen.dart';
import 'package:engilify/newui/sheets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> boot(WidgetTester tester) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({'fontScale': 1.4, 'bg_v3': 'c-navy'});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadCairo();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(const SettingsNxScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('font sheet preview visible', (tester) async {
    await boot(tester);
    debugPrint('AUDIT bgId=${AppState.bgId.value} baseBg=${AppState.baseBg().id} scale=${AppState.fontScale.value}');
    await tester.tap(find.text('حجم الخط').first);
    await tester.pump(const Duration(milliseconds: 500));
    final prev = find.textContaining('طُوبَى');
    debugPrint('AUDIT preview found=${prev.evaluate().length}');
    if (prev.evaluate().isNotEmpty) {
      final t = tester.widget<Text>(prev.first);
      debugPrint('AUDIT preview style fontSize=${t.style?.fontSize} color=${t.style?.color} family=${t.style?.fontFamily} weight=${t.style?.fontWeight}');
      final box = tester.getSize(prev.first);
      debugPrint('AUDIT preview size=$box');
    }
    // سحب سلايدر الحجم لأقصى الشمال (RTL = أكبر)
    final sliders = find.byType(Slider);
    debugPrint('AUDIT sliders=${sliders.evaluate().length}');
    if (sliders.evaluate().isNotEmpty) {
      await tester.drag(sliders.first, const Offset(300, 0));
      await tester.pump(const Duration(milliseconds: 300));
      debugPrint('AUDIT after drag scale=${AppState.fontScale.value} pref=${AppState.prefs.getDouble('fontScale')}');
      final t2 = tester.widget<Text>(find.textContaining('طُوبَى').first);
      debugPrint('AUDIT after drag preview fontSize=${t2.style?.fontSize}');
    }
    // سحب سلايدر الوزن
    if (sliders.evaluate().length > 1) {
      await tester.drag(sliders.at(1), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 300));
      debugPrint('AUDIT after weight drag step=${AppState.fontWeightStep.value} pref=${AppState.prefs.getInt('font_weight_grade')}');
    }
  });

  testWidgets('background pick applies and closes', (tester) async {
    await boot(tester);
    await tester.tap(find.text('الخلفية').first);
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('AUDIT sheets open=${find.byType(NxBackgroundSheet).evaluate().length}');
    debugPrint('AUDIT ids=${AppState.backgrounds.map((b) => b.id).take(12).toList()}');
    final white = find.text('أسود سادة');
    debugPrint('AUDIT white tile=${white.evaluate().length}');
    if (white.evaluate().isNotEmpty) {
      debugPrint('AUDIT hitTestable=${white.hitTestable().evaluate().length} rect=${tester.getRect(white.first)}');
    debugPrint('AUDIT sheetRect=${tester.getRect(find.byType(NxGlassSheet).first)} gridRect=${tester.getRect(find.byType(GridView).first)}');
      await tester.tap(white.first, warnIfMissed: true);
      await tester.pump(const Duration(milliseconds: 600));
      debugPrint('AUDIT after pick bgId=${AppState.bgId.value} pref=${AppState.prefs.getString('bg_v3')}');
      debugPrint('AUDIT sheets still open=${find.byType(NxBackgroundSheet).evaluate().length}');
      debugPrint('AUDIT baseBg=${AppState.baseBg().id} light=${AppState.baseBg().light}');
    }
  });

  testWidgets('no sheet stacking', (tester) async {
    await boot(tester);
    await tester.tap(find.text('حجم الخط').first);
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('AUDIT font sheet open=${find.byType(NxFontSheet).evaluate().length}');
    final ctx = tester.element(find.text('الخلفية').first);
    nxShowSettingsSheet(ctx, (_) => const NxBackgroundSheet());
    await tester.pump(const Duration(milliseconds: 600));
    debugPrint('AUDIT after second: font=${find.byType(NxFontSheet).evaluate().length} bg=${find.byType(NxBackgroundSheet).evaluate().length}');
  });
}
