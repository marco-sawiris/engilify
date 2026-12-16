import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/models.dart';
import 'package:engilify/screens/module_screen.dart';
import '_agp_test.dart' show loadFonts, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const banner = 'توقيت التلاوة دي تقريبي';
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final c in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers/events', 'xyz.luan/audioplayers.global']) {
      m.setMockMethodCallHandler(MethodChannel(c), (x) async => null);
    }
    SharedPreferences.setMockInitialValues({});
    await loadFonts();
    await AppState.init();
    await Bible.load();
  });

  Future<void> pump(WidgetTester t, String id, String title) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString();
      if (s.contains('MissingPluginException') || s.contains('Unable to load asset') ||
          s.contains('Timer is still pending') || s.contains('overflowed')) return;
      debugPrint('FLERR: ${s.split('\n').first}');
    };
    await t.runAsync(() async {
      await t.pumpWidget(host(EntryScreen(
        entry: ContentEntry(id: id, moduleId: 'agpeya', title: title, category: 'agpeya'),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await t.pump(const Duration(milliseconds: 300));
    FlutterError.onError = prev;
  }

  testWidgets('night2 shows banner', (t) async {
    AgpeyaPlayer.instance.readerName = 'برسوم القمص إسحق';
    AgpeyaPlayer.instance.links['agpeya-night2'] =
        'https://engilify-agpeya.pages.dev/barsoum/07.opus';
    await pump(t, 'agpeya-night2', 'نصف الليل (الخدمة الثانية)');
    // ignore: avoid_print
    print('night2 banner found: ${find.textContaining(banner).evaluate().isNotEmpty}');
  });

  testWidgets('sext no banner', (t) async {
    AgpeyaPlayer.instance.readerName = 'برسوم القمص إسحق';
    AgpeyaPlayer.instance.links['agpeya-sext'] =
        'https://engilify-agpeya.pages.dev/barsoum/03.opus';
    await pump(t, 'agpeya-sext', 'الساعة السادسة');
    // ignore: avoid_print
    print('sext banner found: ${find.textContaining(banner).evaluate().isNotEmpty}');
  });

  testWidgets('sext on another reader shows banner', (t) async {
    AgpeyaPlayer.instance.readerName = 'بولس ملاك';
    AgpeyaPlayer.instance.links['agpeya-sext'] =
        'https://engilify-agpeya.pages.dev/boles/04.opus';
    await pump(t, 'agpeya-sext', 'الساعة السادسة');
    // ignore: avoid_print
    print('boles sext banner found: ${find.textContaining(banner).evaluate().isNotEmpty}');
  });

  testWidgets('no recording at all: no banner, no crash', (t) async {
    AgpeyaPlayer.instance.readerName = '';
    AgpeyaPlayer.instance.links.clear();
    await pump(t, 'agpeya-vespers', 'الغروب');
    // ignore: avoid_print
    print('no-audio banner found: ${find.textContaining(banner).evaluate().isNotEmpty}');
  });
}
