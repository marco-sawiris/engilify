import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/home_cards_screen.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'player_test.dart' show loadCairo, host;

/// Phone-layout renders from current code, with a still background so no
/// video plugin is involved. Local reference only; not committed.
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('home phone', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const HomeScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/home-phone.png'));
  });

  testWidgets('agpeya hours list phone', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const AgpeyaScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/agpeya-list.png'));
  });

  testWidgets('agpeya hour parts phone', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    final entry = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.title == 'صلاة باكر');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: entry)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/agpeya-prime-parts.png'));
  });

  testWidgets('home cards phone', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const HomeCardsScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/home-cards.png'));
  });

  for (final lay in ['list', 'grid']) {
    testWidgets('books $lay phone', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      AppState.booksLayout.value = lay;
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(const BookListScreen(ot: false)));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/books-$lay.png'));
    });
  }

  for (final mode in ['fab', 'chips', 'fab-open', 'fab-jumped']) {
    testWidgets('agpeya nav $mode', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      AppState.partNav.value = mode == 'chips' ? 'chips' : 'fab';
      final entry = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.title == 'صلاة باكر');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(EntryScreen(entry: entry)));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
      if (mode == 'fab-open' || mode == 'fab-jumped') {
        await tester.tap(find.byType(FloatingActionButton), warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
      if (mode == 'fab-jumped') {
        await tester.tap(find.text('(5) المزمور الخامس').last, warnIfMissed: false);
        for (var k = 0; k < 8; k++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
      }
      if (mode == 'chips') {
        await tester.tap(find.text('الصلاة الربانية').first);
        for (var k = 0; k < 8; k++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        await tester.pump(const Duration(milliseconds: 600));
      }
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/agpeya-nav-$mode.png'));
    });
  }

  for (final m in ['khulagy', 'psalmody']) {
    testWidgets('$m list phone', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(ModuleScreen(module: ContentRegistry.byId(m))));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$m-list.png'));
    });

    testWidgets('$m entry phone', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      AppState.partNav.value = 'chips';
      final entry = ContentRegistry.byId(m).entries.first;
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(EntryScreen(entry: entry)));
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$m-entry.png'));
    });
  }

  for (final mode in ['pager', 'sheet-current']) {
    testWidgets('agpeya $mode', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      AppState.partNav.value = 'fab';
      final entry = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.title == 'صلاة باكر');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(EntryScreen(entry: entry)));
        await Future<void>.delayed(const Duration(milliseconds: 1000));
      });
      await tester.pump(const Duration(milliseconds: 400));
      if (mode == 'pager') {
        await tester.tap(find.textContaining('التالي:').first, warnIfMissed: false);
        for (var k = 0; k < 8; k++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
      } else {
        await tester.tap(find.byType(FloatingActionButton), warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/agpeya-$mode.png'));
    });
  }

  testWidgets('bible reader chapter end', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await Bible.load();
      await tester.pumpWidget(host(const ReaderScreen(bookIndex: 41, chapter: 3)));
      await Future<void>.delayed(const Duration(milliseconds: 1000));
    });
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/bible-chapter-end.png'));
  });

  testWidgets('bible reader english toggle', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await Bible.load();
      AppState.prefs.setBool('bible_lang_en', true);
      await tester.pumpWidget(host(const ReaderScreen(bookIndex: 41, chapter: 3)));
      await Future<void>.delayed(const Duration(milliseconds: 1000));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/bible-english.png'));
    await tester.runAsync(() async {
      AppState.prefs.setBool('bible_lang_en', false);
    });
  });

  testWidgets('agpeya kyrie counter', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    final entry = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.title == 'صلاة باكر');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: entry)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    final t = find.text('كيريي إيليسون (يا رب ارحم) ٤١ مرة');
    await tester.scrollUntilVisible(t, 300, scrollable: find.byType(Scrollable).first, maxScrolls: 80);
    await tester.ensureVisible(t);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(t);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.byType(RepeatCounter));
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 5; i++) { await tester.tap(find.textContaining('اضغط بعد كل سطر')); await tester.pump(); }
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/kyrie-counter-mid.png'));
    for (var i = 0; i < 8; i++) { await tester.tap(find.byType(RepeatCounter), warnIfMissed: false); await tester.pump(); }
    final c = find.byType(RepeatCounter);
    for (var i = 0; i < 9; i++) { if (find.textContaining('اضغط بعد كل سطر').evaluate().isNotEmpty) { await tester.tap(find.textContaining('اضغط بعد كل سطر')); await tester.pump(); } }
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/kyrie-counter-end.png'));
  });
}
