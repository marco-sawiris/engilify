// كارت «تابع» في الرئيسية لازم يعرض نفس السفر/الإصحاح اللي بيتفتح فعلاً.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';

import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('كارت تابع بيتحدّث مع آخر موضع قراءة', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      AppState.saveReading('مرقس', 1, 1);
    });
    await t.pumpWidget(host(const V3HomePage()));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    expect(find.textContaining('مرقس — الأصحاح 1'), findsOneWidget,
        reason: 'الكارت لازم يبدأ من الموضع المحفوظ');

    // الموضع يتغيّر من شاشة تانية (القارئ) — الكارت لازم يتابع فورًا.
    await t.runAsync(() async {
      AppState.savePosition('يونان', 2);
    });
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    expect(find.textContaining('يونان — الأصحاح 2'), findsOneWidget);
    expect(find.textContaining('مرقس — الأصحاح'), findsNothing);
  });
}
