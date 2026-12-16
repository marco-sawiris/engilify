import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/commentary.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('commentary sheet john 4:1', (tester) async {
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
      final items = await Commentary.chapter(42, 4);
      debugPrint('COMM items=${items.length} authors=${items.map((e) => e.a).toSet()}');
      for (final a in ['m', 'f']) {
        final r = commentarySegments(items, a);
        final sel = {1};
        final shown = r.tied
            ? r.segs.where((x) => x.from != null && sel.any((v) => v >= x.from! && v <= x.to!)).toList()
            : r.segs;
        debugPrint('COMM author=$a tied=${r.tied} segs=${r.segs.length} shownForV1=${shown.length}');
      }
      await tester.pumpWidget(host(Builder(builder: (ctx) => Scaffold(
        body: Center(child: TextButton(
          onPressed: () => showCommentarySheet(ctx, bookIndex: 42, chapter: 4, verses: [1]),
          child: const Text('open'),
        )),
      ))));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('حسب القمص أنطونيوس فكري'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').where((s) => s.isNotEmpty).toList();
    for (final s in texts) {
      debugPrint('TXT ${s.length > 80 ? s.substring(0, 80) : s}');
    }
  });
}
