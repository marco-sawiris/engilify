import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/newui/widgets.dart' show NxPressable;
import 'package:engilify/screens/module_screen.dart';

import '_agp_test.dart' show loadFonts, host;

/// باج ماركو (١٣ ديسمبر): الدوس على بلوك في آخر الساعة كان بيرجّع الصفحة لأول
/// الساعة. السيناريو: يفتح جزء طويل (مزمور)، ينزل جواه، يدوس على بلوك —
/// لازم البلوك يتظلل بس والصفحة تفضل مكانها.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  const audioEvents = MethodChannel('xyz.luan/audioplayers/events');
  const audioGlobal = MethodChannel('xyz.luan/audioplayers.global');

  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
    m.setMockMethodCallHandler(audioEvents, (c) async => null);
    m.setMockMethodCallHandler(audioGlobal, (c) async => null);
    SharedPreferences.setMockInitialValues({'lastBook': 'متى', 'lastChapter': 1});
    await loadFonts();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('الدوس على بلوك مابيحركش الصفحة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final t = d.exceptionAsString().split('\n').first;
      if (t.contains('MissingPluginException') ||
          t.contains('UnimplementedError') ||
          t.contains('Unable to load asset') ||
          t.contains('Timer is still pending')) return;
      debugPrint('FLERR scroll: $t');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    final m = ContentRegistry.byId('agpeya');
    final e = m.entries.firstWhere((x) => x.id == 'agpeya-terce');
    await tester.pumpWidget(host(EntryScreen(entry: e)));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 1));

    final pos = tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    // الجزء التاني (مزمور) — بنفتحه بالضغط على عنوانه
    final headers = find.byWidgetPredicate((w) => w is NxPressable && w.key != null);
    expect(headers.evaluate().length, greaterThan(2), reason: 'الأجزاء لازم تكون مبنية');
    await tester.tap(headers.at(1), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final sectionTop = pos.pixels;
    debugPrint('sectionTop=$sectionTop extent=${pos.maxScrollExtent}');

    // ننزل جوه الجزء نفسه
    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final before = pos.pixels;
    debugPrint('before=$before');
    expect(before, greaterThan(sectionTop + 100),
        reason: 'لازم نكون نزلنا جوه الجزء فعلًا');

    // بلوك ظاهر على الشاشة دلوقتي
    final blocks = find.byWidgetPredicate(
        (w) => w is NxPressable && w.key == null && w.onTap != null);
    final h = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    Finder? visible;
    for (var i = blocks.evaluate().length - 1; i >= 0; i--) {
      final f = blocks.at(i);
      final r = tester.getRect(f);
      if (r.top >= 0 && r.bottom <= h) {
        visible = f;
        break;
      }
    }
    expect(visible, isNotNull, reason: 'لازم يكون فيه بلوك ظاهر');
    await tester.tap(visible!, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    debugPrint('after=${pos.pixels} (before=$before)');
    expect((pos.pixels - before).abs(), lessThan(1.0),
        reason: 'الدوس على بلوك مابيحركش السكرول');
  });
}
