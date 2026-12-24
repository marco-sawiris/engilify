import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';

import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/coptic_v3.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart'
    show
        V3AgpeyaPage,
        V3BooksPage,
        V3MangaliaPage,
        V3NavRoute,
        V3ReadingsPage,
        V3MorePage;

Widget _routeHost() => MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: const Center(child: Text('ROOT')),
          bottomNavigationBar: V3Nav(
            active: 0,
            showMini: false,
            onPick: (index) => V3NavRoute.open(context, index),
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
  });

  group('V3 bottom navigation callbacks', () {
    testWidgets('V3Nav reports the selected tab index', (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: V3Nav(
              active: 4,
              showMini: false,
              onPick: (index) => selected = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('الكتاب المقدس'));
      expect(selected, 1);
    });

    testWidgets('synaxarium forwards bottom navigation selection',
        (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: V3Synaxarium(
              navActive: 4,
              onNav: (index) => selected = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('الأجبية'));
      expect(selected, 2);
    });

    testWidgets('document list forwards bottom navigation selection',
        (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: V3DocListPage(
            title: 'اختبار',
            sub: 'اختبار التنقل',
            load: () async => [],
            navActive: 4,
            onNav: (index) => selected = index,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('القراءات'));
      expect(selected, 3);
    });
  });

  group('V3 navigation destinations', () {
    testWidgets('tab 1 opens the Bible books page', (tester) async {
      await tester.pumpWidget(_routeHost());
      await tester.tap(find.text('الكتاب المقدس'));
      await tester.pumpAndSettle();
      expect(find.byType(V3BooksPage), findsOneWidget);
    });

    testWidgets('tab 2 opens the Agpeya page', (tester) async {
      await tester.pumpWidget(_routeHost());
      await tester.tap(find.text('الأجبية'));
      await tester.pumpAndSettle();
      expect(find.byType(V3AgpeyaPage), findsOneWidget);
    });

    testWidgets('tab 3 opens the readings page', (tester) async {
      await tester.pumpWidget(_routeHost());
      await tester.tap(find.text('القراءات'));
      await tester.pumpAndSettle();
      expect(find.byType(V3ReadingsPage), findsOneWidget);
    });

    testWidgets('tab 4 opens the Mangalia page', (tester) async {
      await tester.pumpWidget(_routeHost());
      await tester.tap(find.text('المنجلية'));
      await tester.pumpAndSettle();
      expect(find.byType(V3MangaliaPage), findsOneWidget);
    });

    testWidgets('tab 5 opens the More page', (tester) async {
      await tester.pumpWidget(_routeHost());
      await tester.tap(find.text('المزيد'));
      await tester.pumpAndSettle();
      expect(find.byType(V3MorePage), findsOneWidget);
    });

    testWidgets('switching tabs replaces the route; home returns to root',
        (tester) async {
      await tester.pumpWidget(_routeHost());

      await tester.tap(find.text('الكتاب المقدس'));
      await tester.pumpAndSettle();
      expect(find.byType(V3BooksPage), findsOneWidget);

      await tester.tap(find.text('المنجلية'));
      await tester.pumpAndSettle();
      expect(find.byType(V3MangaliaPage), findsOneWidget);
      expect(find.byType(V3BooksPage), findsNothing);

      await tester.tap(find.text('الرئيسية'));
      await tester.pumpAndSettle();
      expect(find.text('ROOT'), findsOneWidget);
      expect(find.byType(V3MangaliaPage), findsNothing);
    });
  });
}
