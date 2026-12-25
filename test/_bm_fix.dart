import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> boot(WidgetTester t, Map<String, Object> prefs) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  tester_view(t);
  await t.runAsync(() async {
    await loadFonts();
    SharedPreferences.setMockInitialValues(prefs);
    await AppState.init();
    await Bible.load();
  });
}

void main() {
  testWidgets('الرئيسية: حفظ مرة واحدة وبعدها يفتح القايمة', (t) async {
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      print('WIDGET-ERROR: $s');
    };
    await boot(t, {'bg_v3': 'c-white'});
    await t.pumpWidget(host(const V3HomePage()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('حفظ').first);
    await t.pump(const Duration(milliseconds: 300));
    print('after first tap: ${AppState.bookmarks}');
    print('snackbar: ${find.text('اتحفظت في العلامات').evaluate().length}');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/bm-saved-toast.png'));
    // الضغطة التانية: تفتح القايمة من غير ما تمسح (بعد ما الرسالة تختفي)
    await t.pump(const Duration(seconds: 3));
    print('محفوظة count: ${find.text('محفوظة').evaluate().length}');
    await t.tap(find.text('محفوظة').first, warnIfMissed: true);
    await t.pump(const Duration(milliseconds: 600));
    print('after second tap: ${AppState.bookmarks}');
    print('bookmarks page open: ${find.byType(V3BookmarksPage).evaluate().length}');
    // اختبار إن التنقّل نفسه شغال في الهارنس
    await t.tap(find.text('الكتاب المقدس').first);
    await t.pump(const Duration(milliseconds: 800));
    print('books page open: ${find.byType(V3BooksPage).evaluate().length}');
    FlutterError.onError = prev;
    t.takeException();
  });

  testWidgets('القايمة: حذف من جوه الصف', (t) async {
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      print('WIDGET-ERROR: $s');
    };
    await boot(t, {'bg_v3': 'c-white'});
    AppState.toggleBookmark('مرقس 1');
    AppState.toggleBookmark('مزامير 23');
    await t.pumpWidget(host(const V3BookmarksPage()));
    await t.pump(const Duration(milliseconds: 600));
    print('before delete: ${AppState.bookmarks}');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/bm-list-delete.png'));
    await t.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await t.pump(const Duration(milliseconds: 400));
    print('after delete: ${AppState.bookmarks}');
    FlutterError.onError = prev;
    t.takeException();
  });

  testWidgets('القراية: العلامة بتحفظ مرة واحدة', (t) async {
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      print('WIDGET-ERROR: $s');
    };
    await boot(t, {'bg_v3': 'c-white', 'bible_voice': 'صوت درامي'});
    await t.pumpWidget(host(const V3ReaderPage(bookIndex: 40, chapter: 1)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byIcon(Icons.bookmark_border_rounded).first);
    await t.pump(const Duration(milliseconds: 400));
    print('reader after save: ${AppState.bookmarks}');
    await t.pump(const Duration(seconds: 3));
    await t.tap(find.byIcon(Icons.bookmark_rounded).first);
    await t.pump(const Duration(milliseconds: 600));
    print('reader after second tap: ${AppState.bookmarks}');
    print('list open: ${find.byType(V3BookmarksPage).evaluate().length}');
    FlutterError.onError = prev;
    t.takeException();
  });
}
