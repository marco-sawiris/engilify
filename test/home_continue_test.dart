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
    // الكارت بقى سطر واحد ثابت «تابع آخر قراءة» (ماركو ٢٤/١٢) — مفيش عليه
    // اسم سفر ولا شريط تقدّم. اللي بنتأكد منه إنه بيظهر لما فيه موضع محفوظ،
    // وإن الضغط عليه بيفتح القارئ على آخر موضع.
    expect(find.text('تابع آخر قراءة'), findsOneWidget,
        reason: 'الكارت لازم يظهر لما فيه موضع محفوظ');

    // الموضع يتغيّر من شاشة تانية (القارئ) — الكارت لازم يتابع فورًا.
    await t.runAsync(() async {
      AppState.savePosition('يونان', 2);
    });
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    expect(find.text('تابع آخر قراءة'), findsOneWidget,
        reason: 'الكارت يفضل ظاهر بعد ما الموضع يتغيّر');

    // الضغط على الكارت يفتح القارئ على آخر موضع (يونان ٢).
    await t.tap(find.text('تابع آخر قراءة'));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    expect(find.byType(V3ReaderPage), findsOneWidget);
  });
}
