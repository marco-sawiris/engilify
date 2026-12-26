import 'package:engilify/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/newui/v3/home_glass.dart';
import 'package:engilify/newui/v3/v3.dart' hide HomeGlass;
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
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    AppState.prefs = await SharedPreferences.getInstance();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final n in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      m.setMockMethodCallHandler(MethodChannel(n), (_) async => null);
    }
  });

  test('tokens: النص أكبر من الأيقونة', () {
    expect(HomeTokens.buttonIcon, lessThan(HomeTokens.buttonText));
    expect(HomeTokens.sectionIcon, lessThan(HomeTokens.titleText));
  });

  testWidgets('زر: ٤٨ ارتفاع، بلور، ضغط بيغيّر الشكل، والـcallback شغال', (
    t,
  ) async {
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

    Matrix4 matrix() => t
        .widget<Transform>(
          // الأول scale الهوفر، والتاني ميل الضغط.
          find.descendant(of: button, matching: find.byType(Transform)).at(1),
        )
        .transform
        .clone();
    final rest = matrix();
    final g = await t.startGesture(t.getCenter(button));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 250));
    expect(matrix(), isNot(rest));
    await g.up();
    await t.pumpAndSettle();
    expect(taps, 1);
  });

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
      // كارت «تابع» بقى سطر واحد ثابت «تابع آخر قراءة» (ماركو ٢٤/١٢:
      // «سطر واحد… من غير من»)، وسطر اسم السفر والإصحاح اتشال خالص.
      // فمفيش عنوان طويل بيتعرض على الرئيسية أصلاً — بنتأكد من السطر
      // الثابت بس، وإنه سطر واحد.
      expect(find.text(long), findsNothing);
      final w = t.widget<Text>(find.text('تابع آخر قراءة'));
      expect(w.maxLines, 1);

      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.byIcon(Icons.search_rounded));
      for (final l in [
        'استمع',
        'شارك الآية',
        'حفظ',
        'الأجبية',
        'تابع آخر قراءة',
      ]) {
        // «الأجبية» موجودة في الكارت وفي البار السفلي، فبناخد الأول.
        await tap(find.text(l).first);
      }
      expect(calls, ['search', 'listen', 'share', 'save', 's1', 'continue']);
    });
  }
}
