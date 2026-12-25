import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

void main() {
  testWidgets('reader bookmark', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    tester_view(t);
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      print('WIDGET-ERROR: $s');
    };
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({'bg_v3': 'c-white', 'bible_voice': 'صوت درامي'});
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(host(const V3ReaderPage(bookIndex: 40, chapter: 1)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
    await t.pump(const Duration(milliseconds: 300));
    print('translation: ${Bible.translation}');
    print('bookmarks before: ${AppState.bookmarks}');
    final icons = find.byIcon(Icons.bookmark_border_rounded);
    print('bookmark icons: ${icons.evaluate().length}');
    if (icons.evaluate().isNotEmpty) {
      await t.tap(icons.first);
      await t.pump(const Duration(milliseconds: 400));
    }
    print('bookmarks after tap: ${AppState.bookmarks}');
    final prefs = await SharedPreferences.getInstance();
    print('stored: ${prefs.getStringList('bookmarks')}');
    FlutterError.onError = prev;
    t.takeException();
  });
}
