import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/agpeya_v3.dart';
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
      int settle = 1200}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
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

  testWidgets('f1 search filter', (t) async {
    await shot(t, '32-search-filter', const V3SearchPage(initialQuery: 'الله'),
        tapText: 'العهد الجديد', settle: 1600);
  });

  testWidgets('f2 agpeya search', (t) async {
    await shot(t, '33-agpeya-search', const V3AgpeyaSearchPage(), settle: 1800);
    await t.enterText(find.byType(TextField).first, 'المسيح');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 800)));
    await t.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/33-agpeya-search.png'));
  });

  testWidgets('f3 settings theme', (t) async {
    await shot(t, '34-settings-theme', const V3SettingsPage(), preScroll: 520);
  });

  testWidgets('f4 commentary names', (t) async {
    await shot(t, '35-commentary-names',
        _Host((c) => showV3CommentarySheet(c, bookIndex: 39, chapter: 1, verse: 1)),
        settle: 2000);
  });

  testWidgets('f5 agpeya extras', (t) async {
    await shot(t, '36-agpeya-extras', const V3AgpeyaPage(),
        seed: () async {
      AgpeyaPlayer.instance.readerName = 'عادل ماهر';
    });
  });
}
