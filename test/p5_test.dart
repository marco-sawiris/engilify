import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'p4_test.dart' show open, snap;
import 'player_test.dart' show loadCairo;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('ot list', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await open(tester, const BookListScreen(ot: true));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
    await tester.pump(const Duration(milliseconds: 600));
    await snap(tester, '95-deutero-list');
  });
  testWidgets('book', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final i = Bible.books.indexWhere((b) => b.name == 'يشوع بن سيراخ');
    await open(tester, ReaderPageScreen(bookIndex: i));
    await snap(tester, '96-sirach-page');
  });
  testWidgets('reader', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final i = Bible.books.indexWhere((b) => b.name == 'طوبيا');
    await open(tester, ReaderScreen(bookIndex: i, chapter: 1));
    await snap(tester, '97-tobit-1');
  });
}
