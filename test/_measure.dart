import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
}

void tester_view(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('measure-home-cards', (t) async {
    tester_view(t);
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({'bg_v3': 'c-white', 'lastBook': 'يوحنا', 'lastChapter': 8});
      await AppState.init();
      AppState.setDisplayMode(0);
      await Bible.load();
    });
    await t.pumpWidget(host(const V3HomePage()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2400)));
    await t.pump(const Duration(milliseconds: 300));
    final out = StringBuffer();
    final cards = find.byWidgetPredicate((w) => w.runtimeType.toString() == 'HomeGlass');
    out.writeln('homeglass=${cards.evaluate().length}');
    for (final label in ['الكتاب المقدس', 'الأجبية', 'المنجلية', 'تابع من آخر قراءة', 'الإحصائيات']) {
      final anc = find.ancestor(of: find.text(label), matching: cards);
      if (anc.evaluate().isEmpty) { out.writeln('$label: NOT FOUND'); continue; }
      final ro = anc.evaluate().first.renderObject as RenderBox;
      final pos = ro.localToGlobal(Offset.zero);
      out.writeln('$label: ${ro.size.width.toStringAsFixed(1)}x${ro.size.height.toStringAsFixed(1)} at (${pos.dx.toStringAsFixed(0)},${pos.dy.toStringAsFixed(0)})');
    }
    for (final e in find.byType(Text).evaluate()) {
      final t2 = (e.widget as Text).data ?? '';
      if (t2.contains('يوحنا') || t2.contains('تابع من')) {
        final ro = e.renderObject as RenderBox;
        out.writeln('TEXT ${ro.size.width.toStringAsFixed(1)}x${ro.size.height.toStringAsFixed(1)} "$t2"');
      }
    }
    File('/tmp/cards.txt').writeAsStringSync(out.toString());
  });
}
