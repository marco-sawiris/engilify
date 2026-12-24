import 'package:engilify/newui/v3/home_glass.dart' show HomeTokens;
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/glass_button.dart' show GlassButton;
import 'package:engilify/glass_core/glass_core.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final n in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      m.setMockMethodCallHandler(MethodChannel(n), (_) async => null);
    }
  });

  test('tokens: النص أكبر من الأيقونة', () {
    expect(HomeTokens.buttonIcon, lessThan(HomeTokens.buttonText));
    expect(HomeTokens.sectionIcon, lessThan(HomeTokens.titleText));
  });

  testWidgets('زر الرئيسية يستخدم حركة الضغط الموحدة', (t) async {
    await t.pumpWidget(_host(
      HomeGlass.button(
        label: 'استمع',
        icon: Icons.play_arrow_rounded,
        onTap: () {},
      ),
    ));
    final button = t.widget<GlassButton>(
      find.descendant(
        of: find.byType(HomeGlass),
        matching: find.byType(GlassButton),
      ),
    );
    expect(button.pressTiltDeg, GlassTokens.pressTiltDeg);
    expect(button.pressScale, GlassTokens.pressScale);
  });

  testWidgets('كارت الرئيسية الكبير يحتفظ بميله الحالي', (t) async {
    await t.pumpWidget(_host(
      HomeGlass(
        onTap: () {},
        child: const SizedBox(width: 160, height: 100),
      ),
    ));
    final button = t.widget<GlassButton>(
      find.descendant(
        of: find.byType(HomeGlass),
        matching: find.byType(GlassButton),
      ),
    );
    expect(button.pressTiltDeg, GlassTokens.homeHeroTiltDeg);
    expect(button.pressScale, GlassTokens.homeHeroPressScale);
  });

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('زر الجلاس: البلور والضغط والـcallback على شاشة $width', (
      t,
    ) async {
      t.view.physicalSize = Size(width, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      var taps = 0;
      await t.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: HomeGlass.button(
              label: 'استمع',
              icon: Icons.play_arrow_rounded,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      final button = find.byType(HomeGlass);
      expect(t.getSize(button).height, HomeTokens.compact);
      expect(find.byType(BackdropFilter), findsOneWidget);

      final transforms =
          find.descendant(of: button, matching: find.byType(Transform));
      Matrix4 pressScaleMatrix() =>
          t.widget<Transform>(transforms.at(0)).transform.clone();
      Matrix4 pressTiltMatrix() =>
          t.widget<Transform>(transforms.at(2)).transform.clone();

      final restScale = pressScaleMatrix().entry(1, 1);
      final restTilt = pressTiltMatrix().entry(1, 1);
      final g = await t.startGesture(t.getCenter(button));
      await t.pump(const Duration(milliseconds: 150));
      await t.pump(const Duration(milliseconds: 250));
      expect(
        pressScaleMatrix().entry(1, 1),
        closeTo(restScale * GlassTokens.pressScale, 0.01),
      );
      expect(
        pressTiltMatrix().entry(1, 1),
        closeTo(math.cos(GlassTokens.pressTiltDeg * math.pi / 180), 0.002),
      );
      await g.up();
      await t.pumpAndSettle();
      expect(pressScaleMatrix().entry(1, 1), closeTo(restScale, 0.001));
      expect(pressTiltMatrix().entry(1, 1), closeTo(restTilt, 0.001));
      expect(taps, 1);
    });

    testWidgets('V3Pressable يدخل ويخرج من حالة الضغط على شاشة $width', (
      t,
    ) async {
      t.view.physicalSize = Size(width, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      var pressed = false;
      var taps = 0;
      await t.pumpWidget(
        _host(
          SizedBox(
            width: 160,
            child: V3Pressable(
              glass: false,
              onTap: () => taps++,
              builder: (isPressed) {
                pressed = isPressed;
                return const SizedBox(
                  height: 44,
                  child: Center(child: Text('اختبار الضغط')),
                );
              },
            ),
          ),
        ),
      );

      final target = find.text('اختبار الضغط');
      final gesture = await t.startGesture(t.getCenter(target));
      await t.pump(const Duration(milliseconds: 20));
      expect(pressed, isTrue);
      await gesture.up();
      await t.pumpAndSettle();
      expect(pressed, isFalse);
      expect(taps, 1);
    });
  }

  for (final width in [320.0, 360.0, 430.0]) {
    testWidgets('الرئيسية $width: صف الآية، نص كامل، والأفعال', (t) async {
      t.view.physicalSize = Size(width, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final calls = <String>[];
      const long = 'إنجيل يوحنا الإنجيلي البشير — الأصحاح الحادي والعشرون';
      await t.pumpWidget(
        MaterialApp(
          home: V3Home(
            continueTitle: long,
            onSearch: () => calls.add('search'),
            onListenVerse: () => calls.add('listen'),
            onShareVerse: () => calls.add('share'),
            onSaveVerse: () => calls.add('save'),
            onSection: (i) => calls.add('s$i'),
            onContinue: () => calls.add('continue'),
          ),
        ),
      );
      await t.pumpAndSettle(const Duration(seconds: 1));
      expect(t.takeException(), isNull);

      final y = [
        for (final l in ['استمع', 'شارك الآية', 'حفظ'])
          t.getCenter(find.text(l)).dy,
      ];
      expect(y.toSet().length, 1);
      // عنوان «تابع» لازم يبان كامل. عناوين الكروت بسطر واحد بـellipsis
      // بالقصد (تصميم)، فمش بنختبرها هنا.
      final w = t.widget<Text>(find.text(long).first);
      expect(w.overflow, isNot(TextOverflow.ellipsis));

      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.byIcon(Icons.search_rounded));
      for (final l in ['استمع', 'شارك الآية', 'حفظ', 'الأجبية', long]) {
        // «الأجبية» موجودة في الكارت وفي البار السفلي، فبناخد الأول.
        await tap(find.text(l).first);
      }
      expect(calls, ['search', 'listen', 'share', 'save', 's1', 'continue']);
    });
  }
}
