import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/home_dir_e.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/offline.dart';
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

  testWidgets('state notes screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('statenotes/$n.png'));
    }

    await shot(const HomeDirE(), 'home');
    await shot(const AgpeyaScreen(), 'agpeya');
    await shot(const KatamerosScreen(), 'katameros');
    await shot(const KhulagyScreen(), 'khulagy');

    final emptyMod = ContentRegistry.modules.firstWhere((m) => m.entries.isEmpty,
        orElse: () => ContentRegistry.modules.first);
    await shot(ModuleScreen(module: emptyMod), 'module-${emptyMod.id}');

    final withEntries = ContentRegistry.modules.firstWhere((m) => m.entries.isNotEmpty,
        orElse: () => ContentRegistry.modules.first);
    await shot(EntryScreen(entry: withEntries.entries.first), 'entry-${withEntries.id}');

    // شاشة صلاة الأجبية بشريط الاستماع (نفس الصوت الحقيقي للساعة الثالثة، برسوم)
    const link = 'https://engilify-agpeya.pages.dev/barsoum/02.opus';
    final agp = ContentRegistry.byId('agpeya');
    final terce = agp.entries.firstWhere((e) => e.id == 'agpeya-terce');
    AgpeyaPlayer.instance.links = {'agpeya-terce': link};
    AgpeyaPlayer.instance.readerName = 'برسوم القمص إسحق';
    AgpeyaPlayer.instance.url.value = link;
    AgpeyaPlayer.instance.entryId.value = 'agpeya-terce';
    AgpeyaPlayer.instance.title.value = terce.title;
    AgpeyaPlayer.instance.playing.value = true;
    AgpeyaPlayer.instance.position.value = const Duration(seconds: 754);
    AgpeyaPlayer.instance.duration.value = const Duration(seconds: 3040);
    await shot(EntryScreen(entry: terce), 'agpeya-terce-audio');
    await shot(const ChaptersScreen(bookIndex: 40), 'chapters-latin');

    // قايمة القرّاء من جوه شاشة الصلاة
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: terce)));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 300));
    final mic = find.byIcon(Icons.record_voice_over_outlined);
    // ignore: avoid_print
    print('READERBTN=${mic.evaluate().length}');
    if (mic.evaluate().isNotEmpty) {
      await tester.tap(mic.first, warnIfMissed: false);
      for (var k = 0; k < 6; k++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('statenotes/agpeya-readers.png'));

    // نفس الشاشة ولوحة عِش الأجواء مفتوحة (الخط / الأصوات المحيطة / الصور / المشاهد)
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(EntryScreen(entry: terce)));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 300));
    final spa = find.byIcon(Icons.spa_outlined);
    // ignore: avoid_print
    print('SPA count=${spa.evaluate().length}');
    if (spa.evaluate().isNotEmpty) {
      await tester.tap(spa.first, warnIfMissed: false);
      for (var k = 0; k < 6; k++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
    // ignore: avoid_print
    print('SHEETS=${find.byType(BottomSheet).evaluate().length} EXC=${tester.takeException()}');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('statenotes/agpeya-terce-options.png'));

    // حالة الاختيار: ساعة جديدة لسه ماتنزّلتش ومفيش تشغيل
    AgpeyaPlayer.instance.url.value = null;
    AgpeyaPlayer.instance.entryId.value = '';
    AgpeyaPlayer.instance.playing.value = false;
    AgpeyaPlayer.instance.streamingLink.value = null;
    AgpeyaPlayer.instance.localLinks.value = <String>{};
    AgpeyaPlayer.instance.position.value = Duration.zero;
    AgpeyaPlayer.instance.duration.value = Duration.zero;
    OfflineStore.totalOf(link).value = 13270009;
    await shot(EntryScreen(entry: terce), 'agpeya-choose');

    // حالة التنزيل الجاري (٤٢٪)
    AgpeyaPlayer.instance.downloading.value = 0.42;
    await shot(EntryScreen(entry: terce), 'agpeya-downloading');

    // خلص: جاهز أوفلاين
    AgpeyaPlayer.instance.downloading.value = null;
    AgpeyaPlayer.instance.localLinks.value = <String>{link};
    AgpeyaPlayer.instance.playing.value = true;
    AgpeyaPlayer.instance.position.value = const Duration(seconds: 754);
    AgpeyaPlayer.instance.duration.value = const Duration(seconds: 3040);
    await shot(EntryScreen(entry: terce), 'agpeya-offline-ready');

    // بث مباشر: شغال من غير تحميل
    AgpeyaPlayer.instance.localLinks.value = <String>{};
    AgpeyaPlayer.instance.url.value = link;
    AgpeyaPlayer.instance.entryId.value = 'agpeya-terce';
    AgpeyaPlayer.instance.title.value = terce.title;
    AgpeyaPlayer.instance.streamingLink.value = link;
    AgpeyaPlayer.instance.position.value = Duration.zero;
    AgpeyaPlayer.instance.duration.value = Duration.zero;
    await shot(EntryScreen(entry: terce), 'agpeya-streaming');

    // حالة فشل التنزيل: رسالة + «جرّب تاني»
    AgpeyaPlayer.instance.streamingLink.value = null;
    AgpeyaPlayer.instance.playing.value = false;
    AgpeyaPlayer.instance.downloadError.value = link;
    await shot(EntryScreen(entry: terce), 'agpeya-download-failed');
    AgpeyaPlayer.instance.downloadError.value = null;

    // قارئ مالوش تسجيل للساعة
    AgpeyaPlayer.instance.url.value = null;
    AgpeyaPlayer.instance.entryId.value = '';
    AgpeyaPlayer.instance.playing.value = false;
    AgpeyaPlayer.instance.links = {};
    await shot(EntryScreen(entry: terce), 'agpeya-no-audio');
    AgpeyaPlayer.instance.links = {'agpeya-terce': link};
  });
}
