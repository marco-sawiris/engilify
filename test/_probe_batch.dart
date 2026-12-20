import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/agpeya_v3.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/verse_sheets_v3.dart';
import 'final_test.dart' show host;
import '_shots.dart' show loadFonts;

class _Host extends StatefulWidget {
  final void Function(BuildContext) open;
  const _Host(this.open);
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 600))
          .then((_) => widget.open(context));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Colors.transparent,
        body: SizedBox.expand(),
      );
}

void main() {
  Future<void> shot(WidgetTester t, String name, Widget screen,
      {Future<void> Function()? seed,
      String? tapText,
      double preScroll = 0,
      String? typeText,
      int settle = 1200,
      bool insets = false}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    if (insets) {
      // شريط حالة 24dp وشريط تنقل 48dp (بالـpx على dpr 3).
      t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
      t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    }
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      if (seed != null) await seed();
      await t.pumpWidget(host(screen));
      await Future<void>.delayed(Duration(milliseconds: settle));
    });
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    if (typeText != null) {
      await t.enterText(find.byType(TextField).first, typeText);
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
      await t.pump(const Duration(milliseconds: 300));
    }
    if (preScroll > 0) {
      await t.drag(find.byType(Scrollable).first, Offset(0, -preScroll));
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
      await t.pump(const Duration(milliseconds: 300));
    }
    if (tapText != null && find.text(tapText).evaluate().isNotEmpty) {
      await t.tap(find.text(tapText).first, warnIfMissed: false);
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1500)));
      await t.pump(const Duration(milliseconds: 400));
    }
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
  }

  testWidgets('g7 home 065', (t) async {
    await shot(t, '70-home-065', const V3HomePage(), settle: 2200);
  });

  testWidgets('g8 home insets', (t) async {
    await shot(t, '71-home-insets', const V3HomePage(), settle: 2200,
        insets: true);
  });

  testWidgets('g11 home with continue', (t) async {
    await shot(t, '74-home-continue', const V3HomePage(), settle: 2200,
        insets: true, seed: () async {
      AppState.savePosition('المزامير', 23);
    });
  });

  testWidgets('i1 books insets', (t) async {
    await shot(t, '90-books-insets', const V3BooksPage(), settle: 1800,
        insets: true);
  });

  testWidgets('i2 readings insets', (t) async {
    await shot(t, '91-readings-insets', const V3ReadingsPage(), settle: 1800,
        insets: true);
  });

  testWidgets('i3 agpeya insets', (t) async {
    await shot(t, '92-agpeya-insets', const V3AgpeyaPage(), settle: 1800,
        insets: true);
  });

  testWidgets('i4 more insets', (t) async {
    await shot(t, '93-more-insets', const V3MorePage(), settle: 1800,
        insets: true);
  });

  testWidgets('i5 stats insets', (t) async {
    await shot(t, '94-stats-insets', const V3StatsPage(), settle: 1800,
        insets: true);
  });

  testWidgets('i6 settings insets', (t) async {
    await shot(t, '95-settings-insets', const V3SettingsPage(), settle: 1800,
        insets: true);
  });

  testWidgets('g9 home bottom', (t) async {
    await shot(t, '72-home-bottom', const V3HomePage(), settle: 2200,
        insets: true, preScroll: 900);
  });

  testWidgets('g10 listen tap', (t) async {
    await shot(t, '73-listen-tap', const V3HomePage(), settle: 2200,
        insets: true, tapText: 'استمع للآية بصوت مسموع');
  });

  testWidgets('b1 search filter', (t) async {
    await shot(t, '40-search-filter', const V3SearchPage(initialQuery: 'الله'),
        tapText: 'العهد الجديد', settle: 1600);
  });

  testWidgets('b2 agpeya search', (t) async {
    await shot(t, '41-agpeya-search', const V3AgpeyaSearchPage(),
        typeText: 'المسيح', settle: 1800);
  });

  testWidgets('b3 settings light', (t) async {
    await shot(t, '42-settings-light', const V3SettingsPage(), preScroll: 520,
        seed: () async {
      AppState.bgId.value = 'c-white';
    });
  });

  testWidgets('b4 commentary', (t) async {
    await shot(t, '43-commentary-names',
        _Host((c) => showV3CommentarySheet(c, bookIndex: 39, chapter: 1, verse: 1)),
        settle: 2000);
  });

  testWidgets('b5 vespers extras', (t) async {
    await shot(t, '44-vespers-extras',
        const V3AgpeyaReadPage(entryId: 'agpeya-vespers', title: 'صلاة الغروب'),
        settle: 1800, seed: () async {
      AgpeyaPlayer.instance.readerName = 'عادل ماهر';
    });
  });

  testWidgets('b7 dark agpeya extras', (t) async {
    await shot(t, '46-agpeya-extras-dark', const V3AgpeyaPage(), settle: 1600,
        seed: () async {
      AgpeyaPlayer.instance.readerName = 'عادل ماهر';
    });
  });

  testWidgets('b6 light chips', (t) async {
    await shot(t, '45-light-chips', const V3AgpeyaPage(), settle: 1600,
        seed: () async {
      AppState.bgId.value = 'c-white';
      AgpeyaPlayer.instance.readerName = 'عادل ماهر';
    });
  });
}
