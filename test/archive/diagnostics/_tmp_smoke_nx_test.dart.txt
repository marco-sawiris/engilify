import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/home.dart';
import 'package:engilify/newui/settings_screen.dart';
import 'package:engilify/newui/bible_books.dart';
import 'package:engilify/newui/statistics.dart';
import 'package:engilify/newui/about.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/search_screen.dart';

Widget wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w ?? const SizedBox()),
      home: child,
    );

Future<void> boot() async {
  SharedPreferences.setMockInitialValues({});
  await AppState.init();
  await Bible.load();
}

Future<void> tapText(WidgetTester t, String label) async {
  final f = find.text(label);
  expect(f, findsWidgets, reason: 'missing: $label');
  await t.tap(f.first, warnIfMissed: false);
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('home: shortcuts + nav + cta all navigate', (t) async {
    await boot();
    AppState.lastBook = 'يوحنا';
    AppState.lastChapter = 5;
    await t.pumpWidget(wrap(const NxHomeScreen(bgAsset: 'assets/bg/section_agpeya.jpg')));
    await t.pump();

    // 4 shortcuts
    for (final e in {
      'الكتاب المقدس': NxBibleBooksScreen,
      'الأجبية': AgpeyaScreen,
      'المنجلية': MangaliaScreen,
      'المحفوظات': BookmarksScreen,
    }.entries) {
      await tapText(t, e.key);
      final found = find.byType(e.value);
      expect(found, findsWidgets, reason: '${e.key} did not open ${e.value}');
      // back
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pump();
      await t.pump();
    }

    // bottom nav
    await tapText(t, 'الكتاب');
    expect(find.byType(NxBibleBooksScreen), findsWidgets);
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pump();
    await tapText(t, 'الأجبية');
    expect(find.byType(AgpeyaScreen), findsWidgets);
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pump();
    await tapText(t, 'المزيد');
    expect(find.byType(SettingsNxScreen), findsWidgets);
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pump();

  });

  testWidgets('settings: every row opens something', (t) async {
    await boot();
    await t.pumpWidget(wrap(const SettingsNxScreen()));
    await t.pump();
    for (final e in {
      'العلامات': BookmarksScreen,
      'تقدّمي': NxStatisticsScreen,
      'عن التطبيق': NxAboutScreen,
    }.entries) {
      await tapText(t, e.key);
      expect(find.byType(e.value), findsWidgets, reason: '${e.key} failed');
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
    }
    // layout toggle actually flips the stored value
    final before = AppState.booksLayout.value;
    await tapText(t, 'عرض الأسفار');
    expect(AppState.booksLayout.value, isNot(before));
  });
}
