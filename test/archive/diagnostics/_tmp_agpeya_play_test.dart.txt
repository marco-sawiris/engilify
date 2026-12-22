import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  const link = 'https://engilify-agpeya.pages.dev/barsoum/03.opus';
  const total = Duration(minutes: 46, seconds: 6, milliseconds: 700);

  Future<void> openScreen(WidgetTester tester, {Duration? pos}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final sext = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-sext');
    final p = AgpeyaPlayer.instance;
    if (pos == null) {
      p.url.value = null;
      p.entryId.value = '';
      p.playing.value = false;
      p.position.value = Duration.zero;
      p.duration.value = Duration.zero;
      p.localLinks.value = {};
    } else {
      p.links = {'agpeya-sext': link};
      p.readerName = 'برسوم القمص إسحق';
      p.url.value = link;
      p.entryId.value = 'agpeya-sext';
      p.title.value = sext.title;
      p.playing.value = true;
      p.position.value = pos;
      p.duration.value = total;
      p.localLinks.value = {link};
    }
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: sext)));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// العنوان اللي شريط التشغيل بيقول إنه شغال دلوقتي.
  String nowTitle(WidgetTester tester) {
    for (final w in tester.widgetList<Text>(find.byType(Text))) {
      final d = w.data ?? '';
      if (d.startsWith('دلوقتي: ')) return d.substring('دلوقتي: '.length).trim();
    }
    return '';
  }

  /// ينزل للجزء المتلوّن (تمرير يدوي، زي اللي المستخدم بيعمله).
  Future<void> showHighlighted(WidgetTester tester) async {
    final title = nowTitle(tester);
    debugPrint('HIGHLIGHT at ${AgpeyaPlayer.instance.position.value}: "$title"');
    if (title.isEmpty) return;
    final row = find.descendant(of: find.byType(ListView).first, matching: find.text(title));
    if (row.evaluate().isEmpty) {
      await tester.scrollUntilVisible(row, 220,
          scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    } else {
      await tester.ensureVisible(row);
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agplay/$name.png'));
  }

  // 4 لحظات من تسجيل الساعة السادسة
  const moments = <String, Duration>{
    'm1-1m00': Duration(minutes: 1),
    'm2-8m00': Duration(minutes: 8),
    'm3-18m00': Duration(minutes: 18),
    'm4-35m00': Duration(minutes: 35),
  };

  for (final e in moments.entries) {
    testWidgets('moment ${e.key}', (t) async {
      await openScreen(t, pos: e.value);
      await showHighlighted(t);
      await shoot(t, e.key);
    });
  }

  // مفيش تشغيل
  testWidgets('idle', (t) async {
    await openScreen(t);
    await shoot(t, 'idle');
  });

  // رسالة «الصلاة تبدأ من المزمور الأول» قبل التشغيل
  testWidgets('psalm notice', (t) async {
    await openScreen(t);
    await t.tap(find.text('اسمع من غير تحميل'));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    await shoot(t, 'psalm-notice');
  });

  // الصفحة مش بتتحرك لوحدها لما الصوت يتقدم
  testWidgets('no auto scroll', (t) async {
    await openScreen(t, pos: const Duration(minutes: 6));
    final before = t.getTopLeft(find.text('مقدمة كل ساعة'));
    AgpeyaPlayer.instance.position.value = const Duration(minutes: 40);
    await t.pump(const Duration(milliseconds: 400));
    final after = t.getTopLeft(find.text('مقدمة كل ساعة'));
    debugPrint('AUTOSCROLL before=$before after=$after same=${before == after}');
    expect(before, after);
  });
}
