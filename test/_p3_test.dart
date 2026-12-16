import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/setup_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/search_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/newui/statistics.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    final d = await File('test/design/NotoNaskhArabic-Regular.ttf').readAsBytes();
    await (FontLoader('Naskh')..addFont(Future.value(ByteData.view(d.buffer)))).load();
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
    // 'Van Dyck' مش متسجّل في pubspec ولا موجود في assets/fonts — على الجهاز
    // بيقع على خط النظام. في الرندر بنسجّله بـAmiri عشان النص يبان.
    final vd = FontLoader('Van Dyck')..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
    await vd.load();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('p3', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError')) return;
      debugPrint('FLERR p3: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(Widget w, String n) async {
      final ids = AppState.backgrounds.map((b) => b.id).toList();
      debugPrint('BGS: $ids');
      AppState.bgId.value = ids.contains('ph-sanctuary') ? 'ph-sanctuary' : (ids.isEmpty ? 'ph-sanctuary' : ids.first);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$n.png'));
    }

    await shot(const SetupScreen(), 'p3-setup');
    await shot(const MangaliaScreen(), 'p3-mangalia');
    final m = ContentRegistry.byId('khulagy');
    debugPrint('MODULE: ${m?.id} ${m?.title}');
    if (m != null) await shot(ModuleScreen(module: m), 'p3-module');
    await shot(const SearchScreen(), 'p3-search');
    await tester.enterText(find.byType(TextField), 'المحبة');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async => Future<void>.delayed(const Duration(milliseconds: 600)));
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/p3-search-hits.png'));
    await shot(const PlanScreen(), 'p3-plan');
    await shot(const NxStatisticsScreen(), 'p3-stats');
  });
}
