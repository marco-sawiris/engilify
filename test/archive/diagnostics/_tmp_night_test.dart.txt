import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/agpeya_player.dart';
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

  testWidgets('night wiring', (tester) async {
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
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('night/$n.png'));
    }

    await shot(const AgpeyaScreen(), 'agpeya-list');

    final night1 = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-night1');
    AgpeyaPlayer.instance.links = {
      'agpeya-night1': 'https://engilify-agpeya.pages.dev/barsoum/07.opus',
      'agpeya-night2': 'https://engilify-agpeya.pages.dev/barsoum/07.opus',
      'agpeya-night3': 'https://engilify-agpeya.pages.dev/barsoum/07.opus',
    };
    AgpeyaPlayer.instance.readerName = 'برسوم القمص إسحق';
    await shot(EntryScreen(entry: night1), 'night1-audio');

    final link = 'https://engilify-agpeya.pages.dev/barsoum/07.opus';
    AgpeyaPlayer.instance.url.value = link;
    AgpeyaPlayer.instance.entryId.value = 'agpeya-night1';
    AgpeyaPlayer.instance.title.value = night1.title;
    AgpeyaPlayer.instance.playing.value = true;
    AgpeyaPlayer.instance.position.value = const Duration(minutes: 30);
    AgpeyaPlayer.instance.duration.value = const Duration(seconds: 4450);
    AgpeyaPlayer.instance.localLinks.value.add(link);
    await shot(EntryScreen(entry: night1), 'night1-playing');
  });
}
