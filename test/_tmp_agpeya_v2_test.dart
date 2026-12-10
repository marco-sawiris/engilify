import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/widgets.dart' show VideoBackdrop;
import 'package:engilify/bible.dart';
import 'package:engilify/screens/agpeya_v2_screen.dart';
import 'package:engilify/screens/_agpeya_before_tmp.dart' show AgpeyaBeforeScreen;
import 'package:engilify/newui/sheets.dart';
import 'package:engilify/newui/tools.dart';
import 'package:engilify/newui/reader.dart';
import 'package:engilify/newui/audio_player_old_tmp.dart';
import 'package:engilify/newui/audio_player.dart';
import 'package:engilify/newui/selection.dart';
import 'package:engilify/newui/tokens.dart';
import 'package:engilify/newui/widgets.dart';
import 'package:engilify/newui/empty.dart';
import 'package:engilify/newui/statistics.dart';
import 'package:engilify/newui/bookmarks.dart';
import 'package:engilify/newui/about.dart';
import 'package:engilify/newui/agpeya.dart';
import 'package:engilify/newui/setup.dart';
import 'package:engilify/newui/mangalia_screen.dart';
import 'package:engilify/newui/module_screen.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/widgets.dart' show SectionBackdrop;
import 'package:engilify/newui/glass_demo.dart';
import 'package:engilify/newui/button_board.dart';
import 'package:engilify/newui/glass_button.dart';
import 'package:engilify/newui/bible_screen.dart';
import 'package:engilify/newui/bible_books.dart';
import 'package:engilify/newui/agpeya_blocks.dart';
import 'package:engilify/newui/home.dart';
import 'package:engilify/newui/settings_screen.dart';
import 'package:engilify/newui/statistics.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/setup_screen.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/library_screen.dart';
import 'package:engilify/screens/settings_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/tracks.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  late List<(String, String)> secs;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    SectionBackdrop.cacheFactor = 0.45;
    installAudioVideoMocks();
    await loadCairo();
    for (final f in ['Almarai-Regular.ttf', 'Almarai-Bold.ttf']) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('Almarai')..addFont(Future.value(d))).load();
    }
    for (final f in ['Amiri-Regular.ttf', 'Amiri-Bold.ttf']) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('Amiri')..addFont(Future.value(d))).load();
    }
    for (final f in [
      'Alexandria-300.ttf',
      'Alexandria-400.ttf',
      'Alexandria-500.ttf',
      'Alexandria-800.ttf',
    ]) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('Alexandria')..addFont(Future.value(d))).load();
    }
    for (final f in [
      'ReadexPro-200.ttf',
      'ReadexPro-400.ttf',
      'ReadexPro-500.ttf',
      'ReadexPro-700.ttf',
    ]) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('ReadexPro')..addFont(Future.value(d))).load();
    }
    await AppState.init();
    final raw = await rootBundle.loadString('assets/local_content/agpeya_hours.json');
    final hours = (jsonDecode(raw) as Map)['hours'] as Map;
    final list = (hours['sext']['sections'] as List);
    secs = [
      for (var i = 0; i < list.length; i++)
        (
          (list[i]['t'] as String).isEmpty ? 'مقدمة الساعة' : list[i]['t'] as String,
          ((list[i]['p'] as List?) ?? const []).join('\n\n'),
        )
    ];
    debugPrint('SECTIONS ${secs.length}');
  });

  Future<void> shoot(WidgetTester t, String name, Widget w,
      {Future<void> Function(WidgetTester)? before}) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await t.pump(const Duration(milliseconds: 300));
    if (before != null) await before(t);
    final err = t.takeException();
    if (err != null) debugPrint('EXC $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agpeyav2/$name.png'));
  }

  testWidgets('hub', (t) => shoot(t, 'ag1-hub', AgpeyaV2Screen(sections: secs)));
  testWidgets('parts', (t) => shoot(t, 'ag2-parts', AgpeyaV2Screen(mode: AgpeyaV2Mode.parts, sections: secs)));
  testWidgets('reading choice', (t) => shoot(t, 'ag3-reading-choice',
      AgpeyaV2Screen(mode: AgpeyaV2Mode.reading, audio: AgpeyaV2Audio.choice, sections: secs)));
  testWidgets('reading playing', (t) => shoot(t, 'ag4-reading-playing',
      AgpeyaV2Screen(mode: AgpeyaV2Mode.reading, audio: AgpeyaV2Audio.playing, sections: secs)));
  testWidgets('reading playing before', (t) => shoot(t, 'ag6-playing-before',
      AgpeyaBeforeScreen(mode: AgpeyaV2Mode.reading, audio: AgpeyaV2Audio.playing, sections: secs)));
  Widget overReader(Widget sheet) => Stack(children: [
        AgpeyaV2Screen(
            mode: AgpeyaV2Mode.reading,
            audio: AgpeyaV2Audio.playing,
            sections: secs,
            bg: AppState.bgById('photo-mist-mountains')),
        Positioned.fill(child: Container(color: const Color(0x59000000))),
        sheet,
      ]);
  testWidgets('selection toolbar', (t) => shoot(t, 'ag10-selection', Stack(children: [
        AgpeyaV2Screen(
            mode: AgpeyaV2Mode.reading,
            audio: AgpeyaV2Audio.none,
            sections: secs,
            bg: AppState.bgById('photo-mist-mountains')),
        Positioned(
          left: 22,
          right: 22,
          top: 700,
          child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            const NxSelectionToolbar(bookmarked: true),
            const SizedBox(height: 20),
            NxSelectionOverlay(
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                  child: Text('طُوبَى لِلأَبْرَارِ الَّذِينَ هُمْ فِي وَصَايَاهُ سَالِكُونَ.',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.justify,
                      style: Nx.scripture(size: 20, height: 1.9)),
                ),
              ),
            ),
          ]),
        ),
      ])));
  testWidgets('tools capsule', (t) => shoot(t, 'ag11-tools-capsule', Stack(children: [
        AgpeyaV2Screen(
            mode: AgpeyaV2Mode.reading,
            audio: AgpeyaV2Audio.none,
            sections: secs,
            bg: AppState.bgById('photo-mist-mountains')),
        const Positioned(
            left: 60, right: 60, bottom: 150, child: Center(child: NxToolsCapsule(bookmarked: true))),
      ])));
  testWidgets('tools sheet', (t) => shoot(t, 'ag12-tools-sheet', Stack(children: [
        AgpeyaV2Screen(
            mode: AgpeyaV2Mode.reading,
            audio: AgpeyaV2Audio.none,
            sections: secs,
            bg: AppState.bgById('photo-mist-mountains')),
        Positioned.fill(child: Container(color: const Color(0x59000000))),
        const NxToolsSheet(),
      ])));
  testWidgets('reader layout', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag13-reader-layout',
        NxReaderScreen(
          bookName: book.name,
          chapter: 1,
          verses: book.chapters[0],
          bg: AppState.bgById('photo-mist-mountains'),
          bookmarked: true,
          tashkeel: true,
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 2,
        ));
  });
  for (final (nm, asset) in [
    ('ag14-glass-new-mist', 'assets/bg/photo-mist-mountains.jpg'),
    ('ag15-glass-new-sea', 'assets/bg/ph-sea.jpg')
  ]) {
    testWidgets(nm, (t) => shoot(t, nm, Stack(children: [
          Positioned.fill(child: Image.asset(asset, fit: BoxFit.cover)),
          Positioned(
              left: 0,
              right: 0,
              bottom: 60,
              child: Material(
                type: MaterialType.transparency,
                child: const NxAudioPlayer(
                    title: 'المزمور الحادي والعشرون',
                    position: '01:20',
                    duration: '04:41',
                    progress: 0.29,
                    playing: true),
              )),
        ])));
  }
  for (final (nm, asset) in [
    ('ag16-glass-old-mist', 'assets/bg/photo-mist-mountains.jpg'),
    ('ag17-glass-old-sea', 'assets/bg/ph-sea.jpg')
  ]) {
    testWidgets(nm, (t) => shoot(t, nm, Stack(children: [
          Positioned.fill(child: Image.asset(asset, fit: BoxFit.cover)),
          Positioned(
              left: 0,
              right: 0,
              bottom: 60,
              child: Material(
                type: MaterialType.transparency,
                child: const NxAudioPlayerOld(
                    title: 'المزمور الحادي والعشرون',
                    position: '01:20',
                    duration: '04:41',
                    progress: 0.29,
                    playing: true),
              )),
        ])));
  }
  testWidgets('bg sheet', (t) => shoot(t, 'ag8-bg-sheet',
      overReader(const NxBackgroundSheet(activeId: 'photo-mist-mountains', family: 'amiri'))));
  testWidgets('ambient sheet', (t) => shoot(t, 'ag9-ambient-sheet',
      overReader(const NxAmbientSheet(activeId: 'rain'))));
  testWidgets('font sheet', (t) => shoot(t, 'ag7-font-sheet', Stack(children: [
        AgpeyaV2Screen(
            mode: AgpeyaV2Mode.reading,
            audio: AgpeyaV2Audio.playing,
            sections: secs,
            bg: AppState.bgById('photo-mist-mountains')),
        Positioned.fill(child: Container(color: const Color(0x59000000))),
        const NxFontSheet(),
      ])));
  testWidgets('reading playing glass bg', (t) => shoot(t, 'ag5-playing-glass',
      AgpeyaV2Screen(mode: AgpeyaV2Mode.reading, audio: AgpeyaV2Audio.playing, sections: secs, bg: AppState.bgById('photo-mist-mountains'))));

  testWidgets('empty states', (t) => shoot(t, 'ag18-empty-states', Stack(children: [
        Positioned.fill(child: Image.asset('assets/bg/photo-mist-mountains.jpg', fit: BoxFit.cover)),
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(Nx.gutter),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NxEmptyState(
                      icon: Icons.search,
                      title: 'ابحث في الآيات',
                      message: 'اكتب كلمة أو جزء من آية وهتلاقيها هنا.'),
                  const SizedBox(height: 14),
                  NxEmptyState(
                      icon: Icons.bookmark_border,
                      title: 'مفيش علامات لسه',
                      message: 'علّم أي آية من داخل الإصحاح وهتظهر هنا.',
                      actionLabel: 'افتح الإصحاح'),
                  const SizedBox(height: 14),
                  NxEmptyState(
                      icon: Icons.brush_outlined,
                      title: 'لسه مفيش آيات ملونة',
                      message: 'لوّن الآية من شريط التحديد وهتلاقيها كلها هنا.'),
                ],
              ),
            ),
          ),
        ),
      ])));

  testWidgets('reader legibility', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag19-reader-legibility',
        NxReaderScreen(
          bookName: book.name,
          chapter: 1,
          verses: book.chapters[0],
          bg: AppState.bgById('photo-mist-mountains'),
          bookmarked: true,
          tashkeel: true,
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 2,
        ));
  });

  testWidgets('bookmarks empty', (t) => shoot(t, 'ag20-bookmarks-empty',
      const NxBookmarksScreen(items: [])));
  testWidgets('bookmarks full', (t) => shoot(t, 'ag21-bookmarks-full',
      const NxBookmarksScreen(items: [
        'مزامير:23',
        'يوحنا:3',
        'إشعياء:53',
        'أمثال:3',
        'رومية:8',
      ])));

  testWidgets('bookmarks dark', (t) => shoot(t, 'ag42-bookmarks-dark',
      const NxBookmarksScreen(items: [
        'مزامير:23',
        'يوحنا:3',
        'إشعياء:53',
        'أمثال:3',
        'رومية:8',
      ], dark: true)));
  testWidgets('label current', (t) => shoot(t, 'ag43-label-current',
      const NxCompareLabel(label: 'الحالية', hex: '#0A2450 - #04122A')));
  testWidgets('label dark', (t) => shoot(t, 'ag44-label-dark',
      const NxCompareLabel(label: 'أغمق بدرجتين', hex: '#061634 - #01081A')));

  testWidgets('about video', (t) => shoot(t, 'ag45-about-video',
      const NxAboutScreen(ambient: false, background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg'))));
  testWidgets('bookmarks video', (t) => shoot(t, 'ag46-bookmarks-video',
      const NxBookmarksScreen(items: [
        'مزامير:23',
        'يوحنا:3',
        'إشعياء:53',
        'أمثال:3',
        'رومية:8',
      ], background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg'))));

  testWidgets('about video z16', (t) => shoot(t, 'ag47-about-video-z16',
      const NxAboutScreen(ambient: false, background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg', zoom: 1.6))));
  testWidgets('about video z20', (t) => shoot(t, 'ag48-about-video-z20',
      const NxAboutScreen(ambient: false, background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg', zoom: 2.0))));
  testWidgets('bookmarks video z16', (t) => shoot(t, 'ag49-bookmarks-video-z16',
      const NxBookmarksScreen(items: ['مزامير:23','يوحنا:3','إشعياء:53','أمثال:3','رومية:8'],
          background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg', zoom: 1.6))));
  testWidgets('bookmarks video z20', (t) => shoot(t, 'ag50-bookmarks-video-z20',
      const NxBookmarksScreen(items: ['مزامير:23','يوحنا:3','إشعياء:53','أمثال:3','رومية:8'],
          background: NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg', zoom: 2.0))));

  testWidgets('label zoom1', (t) => shoot(t, 'ag51-label-zoom1',
      const NxCompareLabel(label: 'الحالية', hex: 'zoom 1.0')));
  testWidgets('label zoom2', (t) => shoot(t, 'ag52-label-zoom2',
      const NxCompareLabel(label: 'مكبّر 2×', hex: 'zoom 2.0')));

  testWidgets('new agpeya', (t) async {
    late Map<String, dynamic> hours;
    await t.runAsync(() async {
      final raw = await rootBundle.loadString('assets/local_content/agpeya_hours.json');
      hours = (jsonDecode(raw) as Map)['hours'] as Map<String, dynamic>;
    });
    await shoot(
        t,
        'ag55-agpeya',
        NxAgpeyaScreen(
          prayers: nxAgpeyaPrayers(hours),
          currentId: nxAgpeyaCurrentId(13),
          bgBlur: 4,
          bgAsset: 'assets/bg/section_agpeya_render.jpg',
        ));
  });

  testWidgets('agpeya voice sheet', (t) async {
    late Map<String, dynamic> hours;
    await t.runAsync(() async {
      final raw = await rootBundle.loadString('assets/local_content/agpeya_hours.json');
      hours = (jsonDecode(raw) as Map)['hours'] as Map<String, dynamic>;
    });
    final ps = nxAgpeyaPrayers(hours);
    for (final p in ps) {
      debugPrint('READERS ${p.id}: ${nxAgpeyaReadersFor(p.id).map((r) => r.name).join(' | ')}');
    }
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    await t.pumpWidget(host(NxAgpeyaScreen(
      prayers: ps,
      currentId: nxAgpeyaCurrentId(13),
      bgBlur: 4,
      onPlay: (p, r, u) {},
      bgAsset: 'assets/bg/section_agpeya_render.jpg',
    )));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
    await t.pump();
    await t.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    await t.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('agpeyav2/ag61-agpeya-voice.png'));
  });

  testWidgets('new agpeya small screen', (t) async {
    late Map<String, dynamic> hours;
    await t.runAsync(() async {
      final raw = await rootBundle.loadString('assets/local_content/agpeya_hours.json');
      hours = (jsonDecode(raw) as Map)['hours'] as Map<String, dynamic>;
    });
    t.view.physicalSize = const Size(720, 1600);
    t.view.devicePixelRatio = 2.0;
    await t.pumpWidget(host(NxAgpeyaScreen(
      prayers: nxAgpeyaPrayers(hours),
      currentId: nxAgpeyaCurrentId(13),
      bgBlur: 4,
      bgAsset: 'assets/bg/section_agpeya_render.jpg',
    )));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
    await t.pump();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('agpeyav2/ag60-agpeya-720.png'));
  });

  testWidgets('about screen', (t) => shoot(t, 'ag22-about', const NxAboutScreen()));

  testWidgets('module agpeya', (t) => shoot(t, 'ag70-module-agpeya',
      NxModuleScreen(
        module: ContentRegistry.byId('agpeya'),
        lastEntryId: 'agpeya-sext',
        bookmarked: {'agpeya-veil'},
        progress: {'agpeya-none': 0.45},
      )));
  testWidgets('module agpeya bottom', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(NxModuleScreen(
        module: ContentRegistry.byId('agpeya'),
        lastEntryId: 'agpeya-sext',
        bookmarked: {'agpeya-veil'},
        progress: {'agpeya-none': 0.45},
      )));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await t.pump(const Duration(milliseconds: 300));
    await t.drag(find.byType(ListView).last, const Offset(0, -620));
    await t.pump(const Duration(milliseconds: 500));
    final err = t.takeException();
    if (err != null) debugPrint('EXC modbottom: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agpeyav2/ag73-module-bottom.png'));
  });

  testWidgets('module khulagy', (t) => shoot(t, 'ag71-module-khulagy',
      NxModuleScreen(module: ContentRegistry.byId('khulagy'), lastEntryId: 'kh-basil')));
  testWidgets('module empty', (t) => shoot(t, 'ag72-module-empty',
      NxModuleScreen(module: ContentRegistry.byId('calendar'))));

  testWidgets('mangalia new design', (t) => shoot(t, 'ag67-mangalia', const NxMangaliaScreen()));
  testWidgets('mangalia bottom', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(const NxMangaliaScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await t.pump(const Duration(milliseconds: 300));
    await t.drag(find.byType(ListView), const Offset(0, -560));
    await t.pump(const Duration(milliseconds: 500));
    final err = t.takeException();
    if (err != null) debugPrint('EXC bottom: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agpeyav2/ag69-mangalia-bottom.png'));
  });

  testWidgets('mangalia small screen', (t) async {
    t.view.physicalSize = const Size(720, 1600);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(const NxMangaliaScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await t.pump(const Duration(milliseconds: 300));
    final err = t.takeException();
    if (err != null) debugPrint('EXC small: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agpeyav2/ag68-mangalia-small.png'));
  });

  for (final st in [0, 1, 2]) {
    testWidgets('setup step $st', (t) async {
      await shoot(
          t,
          'ag6${4 + st}-setup-${st + 1}',
          NxSetupScreen(
            trackTitle: 'مزمور 23 — بصوت بولس ملاك',
            readerName: 'بولس ملاك',
            bookName: 'المزامير',
            chapter: 23,
            backgrounds: AppState.backgrounds,
            ambients: AppState.ambients,
            bgId: AppState.backgrounds.length > 1
                ? AppState.backgrounds[1].id
                : AppState.backgrounds.first.id,
            ambientId: AppState.ambients.isNotEmpty ? AppState.ambients.first.id : 'none',
            initialStep: st,
            onBack: () {},
            onBg: (_) {},
            onAmbient: (_) {},
            onStart: () {},
          ));
    });
  }

  testWidgets('reader new design', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag62-reader-new',
        NxReaderScreen(
          bookName: book.name,
          chapter: 23,
          chapterCount: book.chapters.length,
          verses: book.chapters[22],
          chapterRead: true,
          bookmarked: true,
          activeVerse: 2,
          wordVerse: 2,
          wordIndex: 4,
          audio: const NxReaderAudio(
            readerName: 'بولس ملاك',
            position: '12:34 / 45:00',
            playing: true,
            progress: 0.28,
            speed: '1.25×',
            sleep: true,
          ),
          onBack: () {},
          onBookmark: () {},
          onSearch: () {},
          onTools: () {},
          onFont: () {},
          onSettings: () {},
          onPrevChapter: () {},
          onNextChapter: () {},
          onPlayPause: () {},
          onSeek: (_) {},
          onSpeed: () {},
          onSleep: () {},
          onPrevVerse: () {},
          onNextVerse: () {},
          onAmbient: () {},
        ));
  });

  Widget playerReader() {
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    return NxReaderScreen(
      bookName: book.name,
      chapter: 23,
      chapterCount: book.chapters.length,
      verses: book.chapters[22],
      chapterRead: true,
      activeVerse: 1,
      audio: const NxReaderAudio(
        readerName: 'بولس ملاك',
        position: '12:34 / 45:00',
        playing: true,
        progress: 0.28,
        speed: '1.25×',
      ),
      onBack: () {},
      onBookmark: () {},
      onSearch: () {},
      onTools: () {},
      onFont: () {},
      onSettings: () {},
      onPrevChapter: () {},
      onNextChapter: () {},
      onPlayPause: () {},
      onSeek: (_) {},
      onSpeed: () {},
      onSleep: () {},
      onPrevVerse: () {},
      onNextVerse: () {},
      onAmbient: () {},
    );
  }

  testWidgets('reader player collapsed', (t) async {
    await t.runAsync(() => Bible.load());
    await shoot(t, 'ag78-player-collapsed', playerReader());
  });

  testWidgets('reader player open', (t) async {
    await t.runAsync(() => Bible.load());
    await shoot(t, 'ag79-player-open', playerReader(), before: (t) async {
      await t.tap(find.byIcon(Icons.expand_less_rounded).last);
      await t.pump(const Duration(milliseconds: 250));
    });
  });

  testWidgets('app font reader cairo', (t) async {
    await t.runAsync(() => Bible.load());
    AppState.setFontFamily('cairo');
    AppState.setFontWeightStep(2);
    await shoot(t, 'ag80-appfont-reader-cairo', playerReader());
    AppState.setFontFamily('amiri');
    AppState.setFontWeightStep(1);
  });

  testWidgets('app font mangalia cairo', (t) async {
    AppState.setFontFamily('cairo');
    await shoot(t, 'ag81-appfont-mangalia-cairo', const NxMangaliaScreen());
    AppState.setFontFamily('amiri');
  });

  testWidgets('button board', (t) async {
    await shoot(t, 'ag83-button-board', const NxButtonBoard());
  });

  testWidgets('font sheet five chips', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag84-font-sheet-five',
        Stack(children: [
          Positioned.fill(
            child: NxReaderScreen(
              bookName: book.name,
              chapter: 23,
              chapterCount: book.chapters.length,
              verses: book.chapters[22],
              onBack: () {},
              onBookmark: () {},
              onSearch: () {},
              onTools: () {},
              onFont: () {},
              onSettings: () {},
              onPrevChapter: () {},
              onNextChapter: () {},
            ),
          ),
          Positioned.fill(child: Container(color: const Color(0x59000000))),
          const Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: NxFontSheet(family: 'alexandria', weightStep: 0),
            ),
          ),
        ]));
  });

  for (final fam in ['Alexandria', 'ReadexPro']) {
    testWidgets('reader $fam', (t) async {
      await t.runAsync(() => Bible.load());
      final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
      final book = Bible.books[bi];
      await shoot(
          t,
          'ag85-reader-${fam.toLowerCase()}',
          NxReaderScreen(
            bookName: book.name,
            chapter: 23,
            chapterCount: book.chapters.length,
            verses: book.chapters[22],
            fontFamily: fam,
            onBack: () {},
            onBookmark: () {},
            onSearch: () {},
            onTools: () {},
            onFont: () {},
            onSettings: () {},
            onPrevChapter: () {},
            onNextChapter: () {},
          ));
    });
  }

  testWidgets('buttons board', (t) async {
    await shoot(t, 'ag86-buttons-board', const NxButtonsBoard());
  });

  testWidgets('buttons over photo', (t) async {
    await shoot(t, 'ag87-buttons-photo', const NxButtonsOverPhoto());
  });

  testWidgets('glass button board', (t) async {
    await shoot(t, 'ag88-glass-button', const NxGlassButtonBoard());
  });

  testWidgets('glass button navy only', (t) async {
    await shoot(t, 'ag89-glass-navy', const NxGlassButtonBoard());
  });

  testWidgets('glass navy vs blue', (t) async {
    await shoot(t, 'ag90-glass-navy-vs-blue', const NxGlassCompareBoard());
  });

  testWidgets('ag98 reader glass button', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag98-reader-glassbtn',
        NxReaderScreen(
          bookName: book.name,
          chapter: 1,
          verses: book.chapters[0],
          bg: AppState.bgById('ph-sea'),
          bookmarked: true,
          tashkeel: true,
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 2,
        ));
  });

  testWidgets('ag105 setup rimless', (t) async {
    await shoot(
        t,
        'ag108-setup-inset',
        NxSetupScreen(
          trackTitle: 'مزمور 23 — بصوت بولس ملاك',
          readerName: 'بولس ملاك',
          bookName: 'المزامير',
          chapter: 23,
          backgrounds: AppState.backgrounds,
          ambients: AppState.ambients,
          bgId: AppState.backgrounds.length > 1
              ? AppState.backgrounds[1].id
              : AppState.backgrounds.first.id,
          ambientId: AppState.ambients.isNotEmpty ? AppState.ambients.first.id : 'none',
          initialStep: 2,
          onBack: () {},
          onBg: (_) {},
          onAmbient: (_) {},
          onStart: () {},
        ));
  });

  testWidgets('ag106 bible rimless', (t) async {
    await shoot(t, 'ag109-bible-inset', const BibleNxScreen());
  });

  testWidgets('ag107 no rim board',
      (t) => shoot(t, 'ag107-no-rim', const NxGlassNoRimBoard()));

  testWidgets('ag110 inset states',
      (t) => shoot(t, 'ag110-inset-states', const NxInsetEdgeStatesBoard()));

  testWidgets('ag113 shipping setup port', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      await Bible.load();
    });
    await shoot(t, 'ag113-ship-setup', SetupScreen(track: tracks.first));
  });

  testWidgets('ag114 shipping reader chapter nav', (t) async {
    VideoBackdrop.showDiagnostics = false;
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    late int pi;
    await t.runAsync(() async {
      await Bible.load();
      pi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
      await t.pumpWidget(host(ReaderScreen(bookIndex: pi, chapter: 117)));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('agpeyav2/ag114-ship-reader.png'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('ag119 settings one page', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      await Bible.load();
    });
    await shoot(
        t,
        'ag119-settings-page',
        SetupScreen(
            track: tracks.firstWhere((x) => x.bookName != null,
                orElse: () => tracks.first)));
  });

  testWidgets('ag120 about copy', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await shoot(t, 'ag120-about', const AboutScreen());
  });

  testWidgets('ag123 about list scrolled', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await shoot(t, 'ag123-about-list', const AboutScreen(), before: (t) async {
      await t.drag(find.byType(ListView).first, const Offset(0, -560));
      await t.pump(const Duration(milliseconds: 300));
    });
  });

  testWidgets('ag126 statistics', (t) async {
    VideoBackdrop.showDiagnostics = false;
    final now = DateTime.now();
    String dayKey(int back) {
      final d = now.subtract(Duration(days: back));
      return 'listen_${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    final mins = [12, 25, 15, 40, 0, 10, 30];
    final nowMin = now.millisecondsSinceEpoch ~/ 60000;
    SharedPreferences.setMockInitialValues({
      'readChapters': <String>[
        '18:1', '18:2', '18:3', '18:4', '18:5',
        '42:1', '42:2', '42:3', '42:4', '42:5', '42:6', '42:7',
        '0:1', '0:2', '0:3',
      ],
      'recentReads': <String>[
        '18|5|${nowMin - 20}',
        '42|7|${nowMin - 300}',
        '0|3|${nowMin - 1500}',
        '18|2|${nowMin - 3200}',
        '42|1|${nowMin - 5000}',
      ],
      'listen_total': 36000.0,
      for (var i = 0; i < 7; i++) dayKey(i): mins[i] * 60.0,
    });
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    await shoot(t, 'ag126-statistics', const NxStatisticsScreen());
  });

  testWidgets('ag127 statistics scrolled', (t) async {
    VideoBackdrop.showDiagnostics = false;
    final now = DateTime.now();
    String dayKey(int back) {
      final d = now.subtract(Duration(days: back));
      return 'listen_${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    final mins = [12, 25, 15, 40, 0, 10, 30];
    final nowMin = now.millisecondsSinceEpoch ~/ 60000;
    SharedPreferences.setMockInitialValues({
      'readChapters': <String>[
        '18:1', '18:2', '18:3', '18:4', '18:5',
        '42:1', '42:2', '42:3', '42:4', '42:5', '42:6', '42:7',
        '0:1', '0:2', '0:3',
      ],
      'recentReads': <String>[
        '18|5|${nowMin - 20}',
        '42|7|${nowMin - 300}',
        '0|3|${nowMin - 1500}',
        '18|2|${nowMin - 3200}',
        '42|1|${nowMin - 5000}',
      ],
      'listen_total': 36000.0,
      for (var i = 0; i < 7; i++) dayKey(i): mins[i] * 60.0,
    });
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    await shoot(t, 'ag127-statistics-2', const NxStatisticsScreen(),
        before: (t) async {
      await t.drag(find.byType(ListView).first, const Offset(0, -640));
      await t.pump(const Duration(milliseconds: 300));
    });
  });

  testWidgets('ag128 library stats tab', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    await shoot(t, 'ag128-library-stats', const LibraryScreen(initialTab: 1));
  });

  testWidgets('ag129 settings list', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    await shoot(t, 'ag129-settings-list', const SettingsScreen());
  });

  testWidgets('ag136 settings inline font', (t) async {
    VideoBackdrop.showDiagnostics = false;
    final oldBase = AppState.baseBgId;
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
      // خلفية التطبيق الحقيقية: الفيديو مابيشتغلش في التست، فبنستخدم صورة
      // من نفس نظام الخلفيات عشان الزجاج يتشاف فوق خلفية حقيقية.
      AppState.baseBgId = 'ph-sea';
    });
    addTearDown(() => AppState.baseBgId = oldBase);
    await shoot(t, 'ag136-settings-inline-font', const SettingsScreen(),
        before: (t) async {
      await t.tap(find.text('الخط'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 300));
    });
  });

  testWidgets('ag137 settings inline font default bg', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    await shoot(t, 'ag137-settings-inline-font-default',
        const SettingsScreen(), before: (t) async {
      await t.tap(find.text('الخط'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 300));
    });
  });

  testWidgets('ag138 settings inline bg', (t) async {
    VideoBackdrop.showDiagnostics = false;
    final oldBase = AppState.baseBgId;
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
      AppState.baseBgId = 'ph-sea';
    });
    addTearDown(() => AppState.baseBgId = oldBase);
    await shoot(t, 'ag138-settings-inline-bg', const SettingsScreen(),
        before: (t) async {
      await t.tap(find.text('الفيديو والخلفية'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 300));
    });
  });

  Future<void> seedRecent(WidgetTester t) async {
    final nowMin = DateTime.now().millisecondsSinceEpoch ~/ 60000;
    SharedPreferences.setMockInitialValues({
      'recentReads': <String>[
        '46|5|${nowMin - 40}',
        '18|3|${nowMin - 600}',
        '42|2|${nowMin - 1500}',
      ],
      'readChapters': <String>['46:1', '46:2', '46:3', '46:4', '46:5'],
    });
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
  }

  /// صور الأسفار بتتحمّل async؛ من غير ده الجولدن بيتصور قبل ما تترسم.
  Future<void> settleImages(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      if (imageCache.pendingImageCount == 0 && imageCache.currentSize > 0) break;
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await t.pump(const Duration(milliseconds: 30));
    }
  }

  testWidgets('ag141 bible books', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag141-bible-books', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag142 bible books scrolled', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag142-bible-books-2', const NxBibleBooksScreen(),
        before: (t) async {
      await settleImages(t);
      await t.drag(find.byType(ListView).first, const Offset(0, -700));
      await t.pump(const Duration(milliseconds: 400));
      await settleImages(t);
    });
  });

  testWidgets('ag143 bible books nt', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag143-bible-books-nt', const NxBibleBooksScreen(ot: false),
        before: settleImages);
  });

  testWidgets('ag144 bible books list short', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'list';
    AppState.bookNameStyle.value = 'short';
    addTearDown(() {
      AppState.booksLayout.value = 'grid';
      AppState.bookNameStyle.value = 'full';
    });
    await shoot(t, 'ag144-bible-books-list', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag150 home', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    await shoot(t, 'ag150-home', const NxHomeScreen(), before: settleImages);
  });

  testWidgets('ag160 home sanctuary', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    await shoot(
        t,
        'ag160-home-sanctuary',
        const NxHomeScreen(bgAsset: 'assets/bg/section_agpeya.jpg'),
        before: settleImages);
  });

  testWidgets('ag161 home brown', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    await shoot(
        t,
        'ag161-home-brown',
        const NxHomeScreen(bgAsset: 'assets/bg/section_bible.jpg'),
        before: settleImages);
  });

  testWidgets('ag162 home brown wooden', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    await shoot(
        t,
        'ag162-home-brown-wood',
        const NxHomeScreen(bgAsset: 'assets/bg/ph-sanctuary.jpg'),
        before: settleImages);
  });

  testWidgets('ag163 home nav wiring', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (c, w) => Directionality(
          textDirection: TextDirection.rtl, child: w ?? const SizedBox()),
      home: const NxHomeScreen(bgAsset: 'assets/bg/section_agpeya.jpg'),
    ));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));

    Future<void> tapAndCheck(String label, Type screen) async {
      await t.tap(find.text(label).first, warnIfMissed: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byType(screen), findsWidgets, reason: '$label -> $screen');
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    }

    await tapAndCheck('الكتاب المقدس', NxBibleBooksScreen);
    await tapAndCheck('المحفوظات', BookmarksScreen);
    await tapAndCheck('المزيد', SettingsNxScreen);
    await tapAndCheck('الكتاب', NxBibleBooksScreen);
    // الإعدادات: صفوف بتفتح
    await t.tap(find.text('المزيد').first, warnIfMissed: false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await tapAndCheck('تقدّمي', NxStatisticsScreen);
  });

  testWidgets('ag170 bible grid multiply on', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag170-bible-grid-multiply',
        const NxBibleBooksScreen(), before: settleImages);
  });

  testWidgets('ag171 bible list multiply on', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'list';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag171-bible-list-multiply',
        const NxBibleBooksScreen(), before: settleImages);
  });

  testWidgets('ag172 bible grid seg fixed', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag172-bible-grid', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag173 bible list seg fixed', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'list';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag173-bible-list', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag174 bible grid final', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag174-bible-grid', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag175 bible list final', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'list';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag175-bible-list', const NxBibleBooksScreen(),
        before: settleImages);
  });

  testWidgets('ag180 agpeya sixth hour blocks', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.baseBgId = 'photo-mist-mountains';
    await shoot(t, 'ag180-agpeya-sext-blocks',
        const NxAgpeyaBlocksScreen(entryId: 'agpeya-sext', title: 'الساعة السادسة'),
        before: settleImages);
  });

  testWidgets('ag181 agpeya sext block highlight preview', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.baseBgId = 'photo-mist-mountains';
    await shoot(
        t,
        'ag181-agpeya-sext-block-highlight',
        const NxAgpeyaBlocksScreen(
            entryId: 'agpeya-sext', title: 'الساعة السادسة', previewActive: 6),
        before: settleImages);
  });

  testWidgets('ag182 agpeya sext sentence blocks', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.baseBgId = 'photo-mist-mountains';
    await shoot(
        t,
        'ag182-agpeya-sext-sentences',
        const NxAgpeyaBlocksScreen(
            entryId: 'agpeya-sext',
            title: 'الساعة السادسة',
            previewActive: 11),
        before: settleImages);
  });

  testWidgets('ag151 settings rim', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.baseBgId = 'photo-mist-mountains';
    await shoot(t, 'ag151-settings-rim', const SettingsNxScreen());
  });

  testWidgets('ag155 bible books grid multiply', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'grid';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag155-bible-grid-multiply',
        const NxBibleBooksScreen(artMultiply: true), before: settleImages);
  });

  testWidgets('ag156 bible books list multiply', (t) async {
    VideoBackdrop.showDiagnostics = false;
    await seedRecent(t);
    AppState.booksLayout.value = 'list';
    AppState.bookNameStyle.value = 'full';
    await shoot(t, 'ag156-bible-list-multiply',
        const NxBibleBooksScreen(artMultiply: true), before: settleImages);
  });

  testWidgets('ag112 four panels',
      (t) => shoot(t, 'ag112-four-panels', const NxFourPanelBoard()));

  testWidgets('ag111 inset strength',
      (t) => shoot(t, 'ag111-inset-strength', const NxInsetEdgeBoard()));

  testWidgets('ag104 reader chapter end', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    final short = book.chapters[116];
    await shoot(
        t,
        'ag104-reader-chapterend',
        NxReaderScreen(
          bookName: book.name,
          chapter: 117,
          verses: short,
          bg: AppState.bgById('ph-sea'),
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 0,
          onPrevChapter: () {},
          onNextChapter: () {},
        ));
  });

  testWidgets('ag99 agpeya glass button', (t) async {
    late Map<String, dynamic> hours;
    await t.runAsync(() async {
      final raw = await rootBundle.loadString('assets/local_content/agpeya_hours.json');
      hours = (jsonDecode(raw) as Map)['hours'] as Map<String, dynamic>;
    });
    await shoot(
        t,
        'ag99-agpeya-glassbtn',
        NxAgpeyaScreen(
          prayers: nxAgpeyaPrayers(hours),
          currentId: nxAgpeyaCurrentId(13),
          bgBlur: 4,
          bgAsset: 'assets/bg/ph-sea.jpg',
        ));
  });

  testWidgets('ag100 module glass button', (t) => shoot(t, 'ag100-module-glassbtn',
      NxModuleScreen(
        module: ContentRegistry.byId('agpeya'),
        lastEntryId: 'agpeya-sext',
        bookmarked: {'agpeya-veil'},
        progress: {'agpeya-none': 0.45},
      )));

  testWidgets('ag101 mangalia glass button',
      (t) => shoot(t, 'ag101-mangalia-glassbtn', const NxMangaliaScreen()));

  testWidgets('ag102 setup glass button', (t) async {
    await shoot(
        t,
        'ag102-setup-glassbtn',
        NxSetupScreen(
          trackTitle: 'مزمور 23 — بصوت بولس ملاك',
          readerName: 'بولس ملاك',
          bookName: 'المزامير',
          chapter: 23,
          backgrounds: AppState.backgrounds,
          ambients: AppState.ambients,
          bgId: AppState.backgrounds.length > 1
              ? AppState.backgrounds[1].id
              : AppState.backgrounds.first.id,
          ambientId: AppState.ambients.isNotEmpty ? AppState.ambients.first.id : 'none',
          initialStep: 2,
          onBack: () {},
          onBg: (_) {},
          onAmbient: (_) {},
          onStart: () {},
        ));
  });

  testWidgets('ag103 bible glass button',
      (t) => shoot(t, 'ag103-bible-glassbtn', const BibleNxScreen()));

  testWidgets('glass gloss board', (t) async {
    await shoot(t, 'ag97-glass-gloss', const NxGlassGlossBoard());
  });

  testWidgets('glass multiply board', (t) async {
    await shoot(t, 'ag96-glass-multiply', const NxGlassMultiplyBoard());
  });

  testWidgets('glass bare board', (t) async {
    await shoot(t, 'ag95-glass-bare', const NxGlassBareBoard());
  });

  testWidgets('glass both board', (t) async {
    await shoot(t, 'ag94-glass-both', const NxGlassBothBoard());
  });

  testWidgets('glass button port', (t) async {
    await shoot(t, 'ag92-glass-button-port', const NxGlassButtonPortBoard());
  });

  testWidgets('glass button zoom', (t) async {
    await shoot(t, 'ag93-glass-button-zoom', const NxGlassButtonZoomBoard());
  });

  testWidgets('circle glass board', (t) async {
    await shoot(t, 'ag91-circle-glass', const NxCircleGlassBoard());
  });

  for (final v in [('A', 0.45), ('B', 0.80)]) {
    testWidgets('font sheet darker ${v.$1}', (t) async {
      await t.runAsync(() => Bible.load());
      final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
      final book = Bible.books[bi];
      await shoot(
          t,
          'ag77-font-sheet-dark${v.$1}',
          Stack(children: [
            Positioned.fill(
              child: NxReaderScreen(
                bookName: book.name,
                chapter: 23,
                chapterCount: book.chapters.length,
                verses: book.chapters[22],
                onBack: () {},
                onBookmark: () {},
                onSearch: () {},
                onTools: () {},
                onFont: () {},
                onSettings: () {},
                onPrevChapter: () {},
                onNextChapter: () {},
              ),
            ),
            Positioned.fill(child: Container(color: const Color(0x59000000))),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: NxFontSheet(family: 'amiri', fillTint: v.$2),
              ),
            ),
          ]));
    });
  }

  for (final fam in ['Amiri', 'Cairo', 'Almarai']) {
    testWidgets('font sheet $fam', (t) async {
      await t.runAsync(() => Bible.load());
      final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
      final book = Bible.books[bi];
      await shoot(
          t,
          'ag74-font-sheet-$fam',
          Stack(children: [
            Positioned.fill(
              child: NxReaderScreen(
                bookName: book.name,
                chapter: 23,
                chapterCount: book.chapters.length,
                verses: book.chapters[22],
                fontFamily: fam,
                onBack: () {},
                onBookmark: () {},
                onSearch: () {},
                onTools: () {},
                onFont: () {},
                onSettings: () {},
                onPrevChapter: () {},
                onNextChapter: () {},
              ),
            ),
            Positioned.fill(child: Container(color: const Color(0x59000000))),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: NxFontSheet(family: fam.toLowerCase()),
              ),
            ),
          ]));
    });
  }

  testWidgets('reader font family follows the pick', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    for (final fam in ['Amiri', 'Cairo', 'Almarai']) {
      await shoot(
          t,
          'ag75-reader-${fam.toLowerCase()}',
          NxReaderScreen(
            bookName: book.name,
            chapter: 23,
            chapterCount: book.chapters.length,
            verses: book.chapters[22],
            fontFamily: fam,
            onBack: () {},
            onBookmark: () {},
            onSearch: () {},
            onTools: () {},
            onFont: () {},
            onSettings: () {},
            onPrevChapter: () {},
            onNextChapter: () {},
          ));
    }
  });

  testWidgets('reader selection', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag63-reader-selection',
        NxReaderScreen(
          bookName: book.name,
          chapter: 23,
          chapterCount: book.chapters.length,
          verses: book.chapters[22],
          selected: const {0, 1},
          activeVerse: 2,
          audio: const NxReaderAudio(
            readerName: 'بولس ملاك',
            position: '12:34 / 45:00',
            playing: false,
            progress: 0.28,
          ),
          onBack: () {},
          onBookmark: () {},
          onSearch: () {},
          onTools: () {},
          onFont: () {},
          onSettings: () {},
          onPrevChapter: () {},
          onNextChapter: () {},
          onPlayPause: () {},
          onSeek: (_) {},
          onSpeed: () {},
          onSleep: () {},
          onCopy: () {},
          onShare: () {},
          onHighlight: () {},
          onClearSelection: () {},
        ));
  });

  testWidgets('reader auto ink', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag24-reader-autoink',
        NxReaderScreen(lightBackground: true, 
          bookName: book.name,
          chapter: 1,
          verses: book.chapters[0],
          bg: AppState.bgById('photo-mist-mountains'),
          bookmarked: true,
          tashkeel: true,
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 2,
        ));
  });
  testWidgets('reader strong scrim', (t) async {
    await t.runAsync(() => Bible.load());
    final bi = Bible.books.indexWhere((b) => b.name.contains('مزامير'));
    final book = Bible.books[bi];
    await shoot(
        t,
        'ag25-reader-strongscrim',
        NxReaderScreen(strongScrim: true, 
          bookName: book.name,
          chapter: 1,
          verses: book.chapters[0],
          bg: AppState.bgById('photo-mist-mountains'),
          bookmarked: true,
          tashkeel: true,
          activeVerse: 1,
          wordVerse: 1,
          wordIndex: 2,
        ));
  });


  for (final (nm, lvl) in [('ag26-dim-light', 0.25), ('ag27-dim-medium', 0.40), ('ag28-dim-strong', 0.55)]) {
    testWidgets('reader dim $nm', (t) => shoot(t, nm, Stack(children: [
          Positioned.fill(child: Image.asset('assets/bg/photo-mist-mountains.jpg', fit: BoxFit.cover)),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: NxReaderScreen(
                bookName: 'المزامير',
                chapter: 1,
                verses: const [
                  'طُوبَى لِلرَّجُلِ الَّذِي لَمْ يَسْلُكْ فِي مَشُورَةِ الْأَشْرَارِ، وَفِي طَرِيقِ الْخُطَاةِ لَمْ يَقِفْ، وَفِي مَجْلِسِ الْمُسْتَهْزِئِينَ لَمْ يَجْلِسْ.',
                  'لَكِنْ فِي نَامُوسِ الرَّبِّ مَسَرَّتُهُ، وَفِي نَامُوسِهِ يَلْهَجُ نَهَارًا وَلَيْلًا.',
                  'فَيَكُونُ كَشَجَرَةٍ مَغْرُوسَةٍ عِنْدَ مَجَارِي الْمِيَاهِ، الَّتِي تُعْطِي ثَمَرَهَا فِي أَوَانِهِ، وَوَرَقُهَا لَا يَذْبُلُ. وَكُلُّ مَا يَصْنَعُهُ يَنْجَحُ.',
                  'لَيْسَ كَذَلِكَ الْأَشْرَارُ، لَكِنَّهُمْ كَالْعُصَافَةِ الَّتِي تُذَرِّيهَا الرِّيحُ.',
                ],
                activeVerse: 1,
                wordVerse: 1,
                wordIndex: 2,
                bg: AppState.bgById('photo-mist-mountains'),
                bgDim: lvl,
              ),
            ),
          ),
        ])));
  }




  testWidgets('about before', (t) => shoot(t, 'ag32-about-before', const NxAboutScreen(ambient: false)));
  testWidgets('about ambient', (t) => shoot(t, 'ag33-about-ambient', const NxAboutScreen(ambient: true)));

  testWidgets('about compare', (t) => shoot(t, 'ag34-about-compare', const NxAboutCompare()));

  testWidgets('glass recipe', (t) => shoot(t, 'ag38-glass-recipe', const NxGlassRecipe()));
  testWidgets('about recipe', (t) => shoot(t, 'ag39-about-recipe', const NxAboutScreen()));
  testWidgets('about recipe ambient', (t) => shoot(t, 'ag40-about-recipe-ambient', const NxAboutScreen(ambient: true)));
  testWidgets('glass alpha', (t) => shoot(t, 'ag35-glass-alpha', const NxGlassAlphaTriptych()));
}
